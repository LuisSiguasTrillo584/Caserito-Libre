import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../inventario/presentation/widgets/presentation_picker.dart';
import '../domain/encargo.dart';
import '../domain/leer_pedido.dart';
import '../domain/mensajes_pedido.dart';
import 'encargos_controller.dart';
import 'widgets/pedido_widgets.dart';

enum _Step { message, review, reply }

/// Un renglón mientras la seño decide.
class _Row {
  _Row(this.line)
    : pick = line?.doubt == OrderDoubt.none ? line!.pick : null,
      decided = line?.doubt == OrderDoubt.none;
  _Row.added(OrderPick this.pick) : line = null, decided = true;

  final OrderLine? line;
  OrderPick? pick;
  bool decided;

  /// Avisarle a la clienta que no hay (falso: no era un producto o se sacó).
  bool tellMissing = true;

  String get asked => line?.asked ?? pick!.name;
}

/// Un pedido que llegó por WhatsApp: se pega el mensaje, Caserito mete en la
/// bolsa lo que entendió, la seño decide las dudas y sale la respuesta con
/// el precio. El mensaje de la clienta no se guarda.
class PedidoPage extends ConsumerStatefulWidget {
  const PedidoPage({super.key});

  @override
  ConsumerState<PedidoPage> createState() => _PedidoPageState();
}

class _PedidoPageState extends ConsumerState<PedidoPage> {
  final _message = TextEditingController();
  final _name = TextEditingController();
  final _reply = TextEditingController();
  _Step _step = _Step.message;
  List<_Row> _rows = [];
  String? _hint;

  String? _customerId;
  String? _customerPhone;
  bool _consent = false;
  bool _editingReply = false;
  bool _replyEdited = false;
  bool _sending = false;
  int _when = 0;
  List<String> _errors = const [];

  @override
  void initState() {
    super.initState();
    _paste(auto: true);
  }

  @override
  void dispose() {
    _message.dispose();
    _name.dispose();
    _reply.dispose();
    super.dispose();
  }

  /// Lee lo copiado: solo al abrir esta pantalla o al tocar "Pegar".
  Future<void> _paste({bool auto = false}) async {
    String? text;
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    } catch (_) {}
    if (!mounted) return;
    if (text == null || text.trim().isEmpty) {
      if (!auto) setState(() => _hint = 'No hay nada copiado todavía.');
      return;
    }
    // Un mensaje normal es corto: no se lee un libro entero.
    _message.text = text.length > 3000 ? text.substring(0, 3000) : text;
    setState(() => _hint = null);
    if (auto) _read();
  }

  void _read() {
    final lines = readOrder(_message.text, ref.read(inventoryProvider));
    final useful = lines.any((l) => l.doubt != OrderDoubt.unknown);
    if (!useful) {
      setState(
        () => _hint =
            'No encontré productos de tu inventario en este mensaje. '
            'Revísalo o escribe el pedido aquí.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _hint = null;
      _rows = [for (final l in lines) _Row(l)];
      _step = _Step.review;
    });
  }

  void _back() {
    if (_step == _Step.reply) {
      setState(() {
        _step = _Step.review;
        _editingReply = false;
        _replyEdited = false;
      });
    } else {
      context.canPop() ? context.pop() : context.go('/encargos');
    }
  }

  void _choose(_Row r, OrderPick p) => setState(() {
    r
      ..pick = p
      ..decided = true
      ..tellMissing = true;
  });

  void _leaveOut(_Row r, {bool tell = true}) => setState(() {
    r
      ..pick = null
      ..decided = true
      ..tellMissing = tell;
  });

  Future<OrderPick?> _search({double quantity = 1}) async {
    final found = await showPresentationPicker(context, title: '¿Qué le das?');
    if (found == null) return null;
    return OrderPick(found.$1, found.$2, quantity);
  }

  Future<void> _edit(_Row r) async {
    final result = await showModalBottomSheet<_Edit>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      builder: (_) => _EditSheet(pick: r.pick!),
    );
    if (result == null || !mounted) return;
    switch (result) {
      case _NewQuantity(:final quantity):
        _choose(r, r.pick!.withQuantity(quantity));
      case _OtherProduct():
        final p = await _search(quantity: r.pick!.quantity);
        if (p != null && mounted) _choose(r, p);
      case _TakeOut():
        if (r.line == null) {
          setState(() => _rows.remove(r));
        } else {
          _leaveOut(r, tell: false);
        }
    }
  }

  Future<void> _add() async {
    final p = await _search();
    if (p != null && mounted) setState(() => _rows.add(_Row.added(p)));
  }

  /// Lo que ya va de esa presentación supera lo que hay.
  bool _tooMuch(OrderPick p) {
    final total = _rows
        .where((r) => r.pick?.presentation.id == p.presentation.id)
        .fold(0.0, (s, r) => s + r.pick!.quantity);
    return total > p.presentation.stock;
  }

  List<ReplyLine> get _replyLines => [
    for (final r in _rows)
      ReplyLine(
        asked: r.asked,
        pick: r.pick,
        isProduct: r.tellMissing,
        replaces:
            r.pick != null &&
                (r.line?.doubt == OrderDoubt.out ||
                    r.line?.doubt == OrderDoubt.short) &&
                r.line!.pick!.presentation.id != r.pick!.presentation.id
            ? r.line!.pick
            : null,
        notEnough: r.line?.doubt == OrderDoubt.short,
      ),
  ];

  String get _replyText =>
      _replyEdited ? _reply.text : replyMessage(_name.text, _replyLines);

  static const _whenLabels = [
    'Cuando venga',
    'En media hora',
    'En 2 horas',
    'Mañana',
  ];

  DateTime? _due(DateTime now) => switch (_when) {
    1 => now.add(const Duration(minutes: 30)),
    2 => now.add(const Duration(hours: 2)),
    3 => DateTime(now.year, now.month, now.day + 1, 9),
    _ => null,
  };

  Future<void> _send() async {
    if (_sending) return;
    final now = ref.read(clockProvider)();
    final lines = _replyLines;
    final given = [for (final l in lines) ?l.pick];
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final encargos = ref.read(encargosProvider.notifier);
    final text = _replyText;

    if (given.isEmpty) {
      // Nada que guardar: solo se le avisa.
      _sending = true;
      final copied = await shareText(text);
      if (copied) _copiedNote(messenger);
      if (mounted) router.go('/encargos');
      return;
    }
    final changes = [
      for (final l in lines)
        if (l.replaces != null) l.pick!.name,
    ];
    final e = Encargo(
      id: EncargosController.newId(),
      customerName: _name.text.trim(),
      customerId: _customerId,
      phone: _customerPhone,
      createdAt: now,
      due: _due(now),
      note: changes.isEmpty
          ? null
          : 'Falta que confirme: ${changes.join(', ')}',
      consentAt: _consent ? now : null,
      items: [
        for (final p in given)
          EncargoItem(
            name: p.type.saleNameFor(p.presentation),
            quantity: p.quantity,
            unitShort: p.presentation.unit.short,
            presentationId: p.presentation.id,
            typeId: p.type.id,
          ),
      ],
    );
    final errors = [
      ...validateEncargo(e),
      if (!_consent) 'Marca la casilla de permiso para guardar sus datos.',
    ];
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      HapticFeedback.heavyImpact();
      return;
    }
    // Primero se guarda: si WhatsApp tapa la app, el pedido no se pierde.
    _sending = true;
    encargos.upsert(e);
    final copied = await shareText(text);
    if (mounted) router.go('/encargos/${e.id}');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 6),
          content: Text(
            copied
                ? 'Respuesta copiada y pedido guardado. Pégala en su chat.'
                : 'Pedido guardado en Encargos',
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () {
              encargos.delete(e.id);
              router.go('/encargos');
            },
          ),
        ),
      );
  }

  void _copiedNote(ScaffoldMessengerState m) => m.showSnackBar(
    const SnackBar(content: Text('Respuesta copiada. Pégala en su chat.')),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step != _Step.reply,
    onPopInvokedWithResult: (did, _) {
      if (!did) _back();
    },
    child: switch (_step) {
      _Step.message => _buildMessage(context),
      _Step.review => _buildReview(context),
      _Step.reply => _buildReply(context),
    },
  );

  // ------------------------------------------------------------- 1. mensaje

  Widget _buildMessage(BuildContext context) {
    final theme = Theme.of(context);
    return PedidoScaffold(
      scrollKey: const ValueKey('mensaje'),
      title: 'Pegar un pedido',
      onBack: _back,
      bottom: PrimaryButton(
        label: 'Leer el pedido',
        icon: Icons.shopping_bag_outlined,
        expand: true,
        onPressed: _read,
      ),
      children: [
        Text(
          'En WhatsApp, deja presionado el mensaje de tu clienta y toca '
          'Copiar. Luego vuelve aquí.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: CaseritoSpacing.md),
        SecondaryButton(
          label: 'Pegar lo copiado',
          icon: Icons.content_paste_rounded,
          expand: true,
          onPressed: _paste,
        ),
        const SizedBox(height: CaseritoSpacing.md),
        TextField(
          controller: _message,
          minLines: 4,
          maxLines: 10,
          maxLength: 3000,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Mensaje',
            hintText: '2 kilos de arroz, 6 huevos y 1 aceite',
            alignLabelWithHint: true,
            counterText: '',
          ),
        ),
        if (_hint != null)
          Padding(
            padding: const EdgeInsets.only(top: CaseritoSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _hint!,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: context.statusColors.low.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        const SizedBox(height: CaseritoSpacing.sm),
        Text(
          'Se lee aquí mismo, sin internet, y el mensaje no se guarda.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------- 2. bolsa

  Widget _buildReview(BuildContext context) {
    final theme = Theme.of(context);
    final pending = _rows.where((r) => !r.decided).toList();
    final inBag = _rows.where((r) => r.pick != null).toList();
    final out = _rows.where((r) => r.decided && r.pick == null).toList();
    final total = inBag.fold(0, (s, r) => s + r.pick!.totalCents);
    final n = pending.length;
    final onBag = theme.colorScheme.onSurface;

    return PedidoScaffold(
      scrollKey: const ValueKey('bolsa'),
      title: 'Pedido nuevo',
      onBack: _back,
      bottom: TotalBar(
        label: n == 0
            ? 'Total del pedido'
            : 'Va sumando · ${n == 1 ? 'falta 1' : 'faltan $n'}',
        cents: total,
        button: PrimaryButton(
          label: n == 0
              ? 'Preparar la respuesta'
              : n == 1
              ? 'Decide lo que falta'
              : 'Decide los $n que faltan',
          expand: true,
          onPressed: n == 0 ? () => setState(() => _step = _Step.reply) : null,
        ),
      ),
      children: [
        ClientMessage(
          text: _message.text,
          marks: [for (final r in pending) (r.line!.start, r.line!.end)],
          onEdit: () => setState(() => _step = _Step.message),
        ),
        const SizedBox(height: CaseritoSpacing.md),
        // Al decidir, la duda se recoge y el producto pasa a la bolsa.
        SmoothSize(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final r in pending)
                Padding(
                  key: ObjectKey(r),
                  padding: const EdgeInsets.only(bottom: CaseritoSpacing.md),
                  child: _DoubtCard(
                    line: r.line!,
                    onPick: (p) => _choose(r, p),
                    onSearch: () async {
                      final p = await _search();
                      if (p != null && mounted) _choose(r, p);
                    },
                    onLeaveOut: () => _leaveOut(r),
                    onNotProduct: () => _leaveOut(r, tell: false),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: CaseritoSpacing.xs),
        PaperBag(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  inBag.isEmpty ? 'La bolsa está vacía' : 'Ya en la bolsa',
                  style: CaseritoTypography.serif(
                    22,
                    weight: 700,
                  ).copyWith(color: onBag),
                ),
              ),
              for (final (i, r) in inBag.indexed)
                _BagLine(
                  pick: r.pick!,
                  first: i == 0,
                  tooMuch: _tooMuch(r.pick!),
                  onTap: () => _edit(r),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _add,
                  style: TextButton.styleFrom(foregroundColor: onBag),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Agregar otro producto'),
                ),
              ),
            ],
          ),
        ),
        if (out.isNotEmpty) ...[
          const SizedBox(height: CaseritoSpacing.lg),
          Text('No van esta vez', style: theme.textTheme.titleMedium),
          for (final r in out)
            Row(
              children: [
                Expanded(
                  child: Text(r.asked, style: theme.textTheme.bodyLarge),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    final back = _Row(r.line);
                    _rows[_rows.indexOf(r)] = back;
                  }),
                  child: const Text('Deshacer'),
                ),
              ],
            ),
        ],
      ],
    );
  }

  // ----------------------------------------------------------- 3. respuesta

  Widget _buildReply(BuildContext context) {
    final theme = Theme.of(context);
    final given = _replyLines.where((l) => l.pick != null).length;
    final customers = [for (final a in ref.watch(accountsProvider)) a.customer];
    Widget title(String t) => Padding(
      padding: const EdgeInsets.only(
        top: CaseritoSpacing.lg,
        bottom: CaseritoSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(t, style: theme.textTheme.titleLarge),
      ),
    );

    return PedidoScaffold(
      scrollKey: const ValueKey('respuesta'),
      title: 'Tu respuesta',
      onBack: _back,
      // Los avisos van junto al botón: siempre se ven al tocarlo.
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errors.isNotEmpty)
            Semantics(
              liveRegion: true,
              child: Text(
                _errors.join('\n'),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          TotalBar(
            label: given == 1 ? '1 producto' : '$given productos',
            cents: replyTotalCents(_replyLines),
            button: PrimaryButton(
              label: given == 0 ? 'Enviar la respuesta' : 'Enviar y guardar',
              icon: Icons.send_rounded,
              expand: true,
              onPressed: _send,
            ),
          ),
        ],
      ),
      children: [
        if (given > 0) ...[
          if (customers.isNotEmpty)
            Wrap(
              spacing: CaseritoSpacing.xs,
              runSpacing: CaseritoSpacing.xs,
              children: [
                for (final c in customers.take(6))
                  ChoiceChip(
                    label: Text(c.displayName),
                    selected: _customerId == c.id,
                    showCheckmark: false,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (_) => setState(() {
                      _customerId = c.id;
                      _customerPhone = c.phone;
                      _name.text = c.name;
                    }),
                  ),
              ],
            ),
          const SizedBox(height: CaseritoSpacing.sm),
          TextField(
            controller: _name,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: '¿De quién es el pedido?',
              prefixIcon: Icon(Icons.person_outline_rounded),
              counterText: '',
            ),
            onChanged: (_) => setState(() {
              _customerId = null;
              _customerPhone = null;
            }),
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          ConsentCheckbox(
            value: _consent,
            showError: _errors.isNotEmpty && !_consent,
            onChanged: (v) => setState(() => _consent = v),
          ),
        ],
        title('Mensaje para enviar'),
        if (_editingReply)
          TextField(
            controller: _reply,
            minLines: 5,
            maxLines: null,
            autofocus: true,
            onChanged: (_) => _replyEdited = true,
            decoration: const InputDecoration(
              labelText: 'Escribe como quieras',
              alignLabelWithHint: true,
            ),
          )
        else
          Container(
            padding: const EdgeInsets.fromLTRB(
              CaseritoSpacing.md,
              CaseritoSpacing.md,
              CaseritoSpacing.xs,
              CaseritoSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: context.shelf.paper,
              borderRadius: BorderRadius.circular(CaseritoRadii.lg),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(_bold(_replyText), style: theme.textTheme.bodyLarge),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(() {
                      _reply.text = _replyText;
                      _editingReply = true;
                    }),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: const Text('Cambiar'),
                  ),
                ),
              ],
            ),
          ),
        if (given > 0) ...[
          title('¿Para cuándo?'),
          Wrap(
            spacing: CaseritoSpacing.xs,
            runSpacing: CaseritoSpacing.xs,
            children: [
              for (final (i, l) in _whenLabels.indexed)
                ChoiceChip(
                  label: Text(l),
                  selected: _when == i,
                  showCheckmark: false,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _when = i),
                ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Text(
            'El pedido queda guardado en Encargos.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Muestra *esto* en negrita, como se verá en WhatsApp.
TextSpan _bold(String text) => TextSpan(
  children: [
    for (final (i, part)
        in text
            .replaceAll('S/ ', 'S/\u00a0') // que el monto no se parta
            .split('*')
            .indexed)
      TextSpan(
        text: part,
        style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
  ],
);

/// Una duda: lo que pidió, la pregunta y lo que se le puede dar.
class _DoubtCard extends StatelessWidget {
  const _DoubtCard({
    required this.line,
    required this.onPick,
    required this.onSearch,
    required this.onLeaveOut,
    required this.onNotProduct,
  });

  final OrderLine line;
  final ValueChanged<OrderPick> onPick;
  final VoidCallback onSearch;
  final VoidCallback onLeaveOut;
  final VoidCallback onNotProduct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = line.pick;
    final some = line.options.isNotEmpty;
    final question = switch (line.doubt) {
      OrderDoubt.which when line.options.length == 1 => '¿Es esto lo que pide?',
      OrderDoubt.which => '¿Cuál le das?',
      OrderDoubt.out => 'No hay ${p!.name}.${some ? ' ¿Le ofreces otro?' : ''}',
      OrderDoubt.short =>
        'Quedan ${formatQuantity(p!.presentation.stock)} '
            '${p.presentation.unit.short} de ${p.name}. ¿Qué le das?',
      _ => 'No lo encontré en tu inventario.',
    };
    return NeuSurface(
      radius: CaseritoRadii.xl,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CaseritoSpacing.xs,
            runSpacing: CaseritoSpacing.xxs,
            children: [
              Text.rich(
                TextSpan(
                  text: 'Pidió: ',
                  children: [
                    TextSpan(
                      text: line.asked,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              switch (line.doubt) {
                OrderDoubt.out => const StatusChip(status: StockStatus.out),
                OrderDoubt.short => const StatusChip(
                  status: StockStatus.low,
                  label: 'No alcanza',
                ),
                OrderDoubt.which => const StatusChip(
                  status: StockStatus.low,
                  label: 'Por elegir',
                  icon: Icons.help_outline_rounded,
                ),
                _ => const StatusChip(
                  status: StockStatus.normal,
                  label: 'No lo conozco',
                  icon: Icons.search_off_rounded,
                ),
              },
            ],
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          Text(
            question,
            style: CaseritoTypography.serif(
              21,
              weight: 700,
            ).copyWith(color: theme.colorScheme.onSurface),
          ),
          for (final o in line.options)
            Padding(
              padding: const EdgeInsets.only(top: CaseritoSpacing.xs),
              child: PickOption(pick: o, onTap: () => onPick(o)),
            ),
          const SizedBox(height: CaseritoSpacing.xs),
          Wrap(
            spacing: CaseritoSpacing.xs,
            children: [
              PlainOption(
                label: 'Buscar otro',
                icon: Icons.search_rounded,
                onTap: onSearch,
              ),
              PlainOption(
                label: 'No va esta vez',
                icon: Icons.remove_shopping_cart_outlined,
                onTap: onLeaveOut,
              ),
              if (line.doubt == OrderDoubt.unknown)
                PlainOption(
                  label: 'No es un producto',
                  icon: Icons.chat_bubble_outline_rounded,
                  onTap: onNotProduct,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Un producto dentro de la bolsa. Se toca para cambiarlo.
class _BagLine extends StatelessWidget {
  const _BagLine({
    required this.pick,
    required this.first,
    required this.tooMuch,
    required this.onTap,
  });

  final OrderPick pick;
  final bool first;
  final bool tooMuch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurface;
    final p = pick.presentation;
    return Semantics(
      button: true,
      hint: 'Toca para cambiar',
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(vertical: CaseritoSpacing.xs),
          decoration: BoxDecoration(
            border: first
                ? null
                : Border(
                    top: BorderSide(
                      color: context.shelf.outline.withValues(alpha: 0.35),
                    ),
                  ),
          ),
          child: Row(
            children: [
              Icon(Icons.check_rounded, size: 22, color: color),
              const SizedBox(width: CaseritoSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: '${pick.quantityText} ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        children: [
                          TextSpan(
                            text: plainProductName(pick.type, p),
                            style: const TextStyle(fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      style: theme.textTheme.bodyLarge?.copyWith(color: color),
                    ),
                    if (tooMuch)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: StatusChip(
                          status: StockStatus.low,
                          label:
                              'Quedan ${formatQuantity(math.max(0, p.stock))} '
                              '${p.unit.short}',
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: CaseritoSpacing.xs),
              Text(
                formatCents(pick.totalCents),
                style: CaseritoTypography.money(
                  context,
                  17,
                ).copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

sealed class _Edit {}

class _NewQuantity extends _Edit {
  _NewQuantity(this.quantity);
  final double quantity;
}

class _OtherProduct extends _Edit {}

class _TakeOut extends _Edit {}

/// Cambiar la cantidad, el producto o sacarlo de la bolsa.
class _EditSheet extends StatefulWidget {
  const _EditSheet({required this.pick});

  final OrderPick pick;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late double? _q = widget.pick.quantity;

  @override
  Widget build(BuildContext context) {
    final p = widget.pick.presentation;
    final ok = (_q ?? 0) > 0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        0,
        CaseritoSpacing.lg,
        CaseritoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            plainProductName(widget.pick.type, p),
            style: CaseritoTypography.serif(24, weight: 700),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          DecimalField(
            label: 'Cantidad',
            initialValue: widget.pick.quantity,
            unit: p.unit.short,
            decimals: p.unit.decimals ? 3 : 0,
            step: p.unit.decimals ? 0.25 : 1,
            helper: 'Hay ${formatQuantity(p.stock)} ${p.unit.short}',
            onChanged: (v) => setState(() => _q = v),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          PrimaryButton(
            label: 'Listo',
            icon: Icons.check_rounded,
            expand: true,
            onPressed: ok
                ? () => Navigator.of(context).pop(_NewQuantity(_q!))
                : null,
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          PlainOption(
            label: 'Cambiar por otro producto',
            icon: Icons.search_rounded,
            onTap: () => Navigator.of(context).pop(_OtherProduct()),
          ),
          PlainOption(
            label: 'Sacar de la bolsa',
            icon: Icons.remove_shopping_cart_outlined,
            onTap: () => Navigator.of(context).pop(_TakeOut()),
          ),
        ],
      ),
    );
  }
}
