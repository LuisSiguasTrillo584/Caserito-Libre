import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/lista_web.dart';
import 'lista_web_controller.dart';
import 'widgets/pedido_widgets.dart';

/// Botón oficial de Cloudflare: copia la página de este proyecto a la cuenta
/// de quien lo toca, crea su base y la publica.
const installPageUrl =
    'https://deploy.workers.cloudflare.com/?url='
    'https://github.com/LuisSiguasTrillo584/Caserito-Libre/tree/main/lista_web';

/// Guía para tener la lista en la cuenta gratuita de cada dueña.
class MiEnlacePage extends ConsumerStatefulWidget {
  const MiEnlacePage({super.key});

  @override
  ConsumerState<MiEnlacePage> createState() => _MiEnlacePageState();
}

class _MiEnlacePageState extends ConsumerState<MiEnlacePage> {
  late final _address = TextEditingController(
    text: ref.read(listaWebProvider)?.server,
  );
  late final Future<String> _code;
  String? _error;

  @override
  void initState() {
    super.initState();
    _code = Future(() {
      ref.read(listaWebProvider.notifier).ensureKey();
      return listaWebId(ref.read(listaWebProvider)!);
    });
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go('/encargos/lista-hoy');

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _install() async {
    final ok = await ref.read(openInBrowserProvider)(Uri.parse(installPageUrl));
    if (!ok && mounted) _say('No se pudo abrir el navegador.');
  }

  void _save() {
    final address = serverAddress(_address.text);
    setState(
      () => _error = address == null
          ? 'Pega la dirección completa. Casi siempre termina en workers.dev.'
          : null,
    );
    if (address == null) return;
    ref.read(listaWebProvider.notifier).setServer(address);
    _say('Listo. Ahora toca “Actualizar mi lista”.');
    _back();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final own = ref.watch(listaWebProvider)?.server ?? '';
    final hasDefault = ref.watch(defaultServerProvider).isNotEmpty;

    return PedidoScaffold(
      title: 'Tu propia página',
      onBack: _back,
      bottom: PrimaryButton(
        label: 'Usar esta dirección',
        icon: Icons.check_rounded,
        expand: true,
        onPressed: _save,
      ),
      children: [
        Text(
          'Tu lista puede vivir en tu propia cuenta gratuita de Cloudflare. '
          'Se hace una sola vez y es más cómodo en una computadora. Si '
          'necesitas, pide ayuda a alguien de confianza.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: CaseritoSpacing.lg),
        const _Step(
          number: 1,
          title: 'Crea tus cuentas',
          text:
              'Necesitas una en Cloudflare y otra en GitHub, las dos gratis. '
              'En GitHub se guarda tu copia de la página.',
        ),
        _Step(
          number: 2,
          title: 'Copia el código de tu bodega',
          text: 'Con él, tu página solo acepta tu lista.',
          child: FutureBuilder(
            future: _code,
            builder: (context, code) => Wrap(
              spacing: CaseritoSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SelectableText(
                  code.data ?? '',
                  style: theme.textTheme.titleLarge,
                ),
                PlainOption(
                  label: 'Copiar',
                  icon: Icons.copy_rounded,
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: code.data ?? ''),
                    );
                    if (mounted) _say('Código copiado.');
                  },
                ),
              ],
            ),
          ),
        ),
        _Step(
          number: 3,
          title: 'Instala tu página',
          text:
              'Se abre Cloudflare. Entra con tu cuenta, deja los nombres como '
              'están y pega tu código donde dice BODEGAS. Luego confirma para '
              'crearla.',
          child: SecondaryButton(
            label: 'Instalar mi página',
            icon: Icons.open_in_new_rounded,
            expand: true,
            onPressed: _install,
          ),
        ),
        _Step(
          number: 4,
          title: 'Pega aquí tu dirección',
          text: 'Cloudflare te la muestra al terminar.',
          child: TextField(
            controller: _address,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'Dirección de tu página',
              errorText: _error,
              errorMaxLines: 3,
            ),
          ),
        ),
        const _Step(
          number: 5,
          title: 'Actualiza y avisa',
          text:
              'Toca “Actualizar mi lista”. Si ya tenías otro enlace, aparecerá '
              '“Avisar mi cambio”: quien abra el anterior verá el nuevo.',
        ),
        Text(
          'El plan gratis permite 100 000 consultas al día y se renueva cada '
          'día. Si se acaban, la lista descansa hasta el día siguiente; no te '
          'cobran.',
          style: muted,
        ),
        if (own.isNotEmpty) ...[
          const SizedBox(height: CaseritoSpacing.md),
          PlainOption(
            label: hasDefault
                ? 'Volver a la página de Caserito'
                : 'Dejar de usar mi página',
            icon: Icons.undo_rounded,
            onTap: () {
              ref
                  .read(listaWebProvider.notifier)
                  .setServer(ref.read(defaultServerProvider));
              _back();
            },
          ),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.text,
    this.child,
  });

  final int number;
  final String title;
  final String text;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.md),
      child: NeuSurface(
        radius: CaseritoRadii.lg,
        padding: const EdgeInsets.all(CaseritoSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                '$number. $title',
                style: CaseritoTypography.serif(
                  22,
                  weight: 700,
                ).copyWith(color: theme.colorScheme.onSurface),
              ),
            ),
            const SizedBox(height: CaseritoSpacing.xxs),
            Text(text, style: theme.textTheme.bodyLarge),
            if (child != null) ...[
              const SizedBox(height: CaseritoSpacing.sm),
              child!,
            ],
          ],
        ),
      ),
    );
  }
}
