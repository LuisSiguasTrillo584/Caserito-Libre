import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/formatting/fechas.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/datos_cargados.dart';
import '../../../data/persistencia.dart';
import '../../../data/tiendas.dart';
import '../data/respaldos_service.dart';
import '../domain/formato_respaldo.dart';

final backupServiceProvider = Provider<BackupService?>((ref) {
  // Los respaldos son solo de la tienda real, nunca de la práctica.
  if (ref.watch(isPracticeProvider)) return null;
  final db = ref.watch(databaseProvider);
  return db == null ? null : BackupService(db);
});

/// Se puso en verdadero tras restaurar: hay que cerrar y abrir la app.
class RestoredController extends Notifier<bool> {
  @override
  bool build() => false;
  void set() => state = true;
}

final restoredProvider = NotifierProvider<RestoredController, bool>(
  RestoredController.new,
);

String _when(DateTime d) {
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '${fechaLarga(d)} · $h:$m';
}

/// Respaldos: guardar una copia cifrada fuera del equipo y restaurarla.
class RespaldosPage extends ConsumerStatefulWidget {
  const RespaldosPage({super.key});

  @override
  ConsumerState<RespaldosPage> createState() => _RespaldosPageState();
}

class _RespaldosPageState extends ConsumerState<RespaldosPage> {
  DateTime? _last;
  List<AutoBackup> _autos = const [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final s = ref.read(backupServiceProvider);
    if (s == null) return;
    // Asegura la copia del día antes de listar (no duplica si ya existe).
    await s.autoBackupIfDue();
    final last = await s.lastBackup();
    final autos = await s.listAutoBackups();
    if (!mounted) return;
    setState(() {
      _last = last;
      _autos = autos;
    });
  }

  void _toast(String text, {bool success = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              if (success) ...[
                const SuccessCheck(size: 26),
                const SizedBox(width: CaseritoSpacing.sm),
              ],
              Expanded(child: Text(text)),
            ],
          ),
        ),
      );
  }

  Future<void> _create() async {
    final service = ref.read(backupServiceProvider);
    if (service == null) return;
    final password = await _askPassword(context, creating: true);
    if (password == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(persistenceProvider)?.flush();
      final backup = await service.createEncrypted(password);
      if (Platform.isAndroid || Platform.isIOS) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}${Platform.pathSeparator}${backup.name}');
        await file.writeAsBytes(backup.bytes, flush: true);
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile(
                file.path,
                mimeType: 'application/octet-stream',
                name: backup.name,
              ),
            ],
            subject: 'Respaldo de Caserito',
          ),
        );
      } else {
        final loc = await getSaveLocation(
          suggestedName: backup.name,
          acceptedTypeGroups: const [
            XTypeGroup(label: 'Respaldo de Caserito', extensions: ['caserito']),
          ],
        );
        if (loc == null) return;
        var path = loc.path;
        if (!path.toLowerCase().endsWith('.caserito')) path = '$path.caserito';
        await File(path).writeAsBytes(backup.bytes, flush: true);
        if (mounted) _toast('Respaldo guardado: $path', success: true);
      }
    } catch (e) {
      if (mounted) _toast('No se pudo crear el respaldo. ($e)');
    } finally {
      if (mounted) setState(() => _busy = false);
      await _refresh();
    }
  }

  Future<void> _restoreFromFile() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Respaldo de Caserito', extensions: ['caserito']),
      ],
    );
    if (file == null || !mounted) return;
    final data = await file.readAsBytes();
    if (data.length > 200 * 1024 * 1024) {
      _toast(
        'El archivo es demasiado grande para ser un respaldo de Caserito.',
      );
      return;
    }
    if (!mounted) return;
    final password = await _askPassword(context, creating: false);
    if (password == null || !mounted) return;
    setState(() => _busy = true);
    Uint8List plain;
    try {
      plain = await decryptBackup(data, password);
    } on BackupError catch (e) {
      setState(() => _busy = false);
      _toast(e.message);
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _confirmAndRestore(plain, file.name);
  }

  Future<void> _restoreAuto(AutoBackup b) async {
    await _confirmAndRestore(await b.file.readAsBytes(), _when(b.date));
  }

  Future<void> _confirmAndRestore(Uint8List plain, String label) async {
    final service = ref.read(backupServiceProvider);
    if (service == null) return;
    final ok = await showConfirmDialog(
      context,
      title: '¿Restaurar este respaldo?',
      message:
          'Todos los datos actuales se reemplazan por los de "$label". '
          'Antes se guarda una copia de los datos actuales por si acaso. '
          'Después tendrás que volver a abrir Caserito.',
      confirmLabel: 'Restaurar',
      destructive: true,
      icon: Icons.settings_backup_restore_rounded,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(persistenceProvider)?.flush();
      await service.restore(plain);
      ref.read(restoredProvider.notifier).set();
    } on BackupError catch (e) {
      if (mounted) _toast(e.message);
    } catch (e) {
      if (mounted) _toast('No se pudo restaurar. Tus datos no cambiaron. ($e)');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final last = _last;
    final days = last == null ? null : DateTime.now().difference(last).inDays;
    final stale = days == null || days >= 7;
    final available = ref.watch(backupServiceProvider) != null;

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Volver',
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/mas'),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Respaldos'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(CaseritoSpacing.lg),
                children: [
                  if (!available)
                    const EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Sin base de datos',
                      message: 'Los respaldos necesitan la base de datos.',
                    )
                  else ...[
                    NeuSurface(
                      level: 2,
                      radius: CaseritoRadii.lg,
                      padding: const EdgeInsets.all(CaseritoSpacing.lg),
                      child: Row(
                        children: [
                          Icon(
                            stale
                                ? Icons.warning_amber_rounded
                                : Icons.verified_outlined,
                            size: 36,
                            color: stale
                                ? context.statusColors.low.foreground
                                : context.brand.positive,
                          ),
                          const SizedBox(width: CaseritoSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  last == null
                                      ? 'Aún no hay respaldos'
                                      : 'Último respaldo: ${_when(last)}',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  stale
                                      ? 'Haz uno por semana y guárdalo fuera '
                                            'del equipo (USB, Drive o WhatsApp). '
                                            'Si pierdes el celular, es lo único '
                                            'que salva tus datos.'
                                      : 'Bien. Recuerda guardarlo fuera de '
                                            'este equipo.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CaseritoSpacing.lg),
                    // Azul, no verde: el verde se reserva para cobrar.
                    PrimaryButton(
                      label: 'Crear respaldo',
                      icon: Icons.backup_outlined,
                      expand: true,
                      loading: _busy,
                      onPressed: _create,
                    ),
                    const SizedBox(height: CaseritoSpacing.sm),
                    SecondaryButton(
                      label: 'Restaurar desde un archivo',
                      icon: Icons.settings_backup_restore_rounded,
                      expand: true,
                      onPressed: _busy ? null : _restoreFromFile,
                    ),
                    const SizedBox(height: CaseritoSpacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        'Copias automáticas en este equipo',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    Text(
                      'Caserito guarda una copia por día (las $_keepAuto más '
                      'recientes). Sirven si algo se daña, pero no si pierdes '
                      'el equipo.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: CaseritoSpacing.sm),
                    if (_autos.isEmpty)
                      Text(
                        'Todavía no hay copias. Se crean solas al abrir Caserito.',
                        style: theme.textTheme.bodyLarge,
                      )
                    else
                      for (final b in _autos)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: CaseritoSpacing.sm,
                          ),
                          child: NeuSurface(
                            level: 1,
                            radius: CaseritoRadii.md,
                            padding: const EdgeInsets.symmetric(
                              horizontal: CaseritoSpacing.md,
                              vertical: CaseritoSpacing.xs,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: CaseritoSpacing.sm),
                                Expanded(
                                  child: Text(
                                    _when(b.date),
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () => _restoreAuto(b),
                                  child: const Text('Restaurar'),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _keepAuto = BackupService.keepAuto;

/// Pide la clave del respaldo (dos veces al crear).
Future<String?> _askPassword(BuildContext context, {required bool creating}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      builder: (_) => _PasswordSheet(creating: creating),
    );

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet({required this.creating});
  final bool creating;

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  String? _error;
  bool _show = false;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  void _ok() {
    final a = _a.text;
    if (widget.creating) {
      final problem = backupPasswordProblem(a);
      if (problem != null) {
        setState(() => _error = problem);
        return;
      }
      if (a != _b.text) {
        setState(() => _error = 'Las claves no coinciden.');
        return;
      }
    } else if (a.isEmpty) {
      setState(() => _error = 'Escribe la clave del respaldo.');
      return;
    }
    Navigator.of(context).pop(a);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: _show ? 'Ocultar clave' : 'Mostrar clave',
        onPressed: () => setState(() => _show = !_show),
        icon: Icon(
          _show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
      ),
    );
    return Padding(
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
            widget.creating ? 'Clave del respaldo' : 'Clave del respaldo',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          Text(
            widget.creating
                ? 'El respaldo se guarda cifrado: sin esta clave nadie puede '
                      'leer tus ventas ni tus fiados. Anótala en un lugar '
                      'seguro: si la olvidas, el respaldo no se puede abrir.'
                : 'Escribe la clave que pusiste al crear el respaldo.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: CaseritoSpacing.md),
          TextField(
            controller: _a,
            autofocus: true,
            obscureText: !_show,
            enableSuggestions: false,
            autocorrect: false,
            inputFormatters: [LengthLimitingTextInputFormatter(64)],
            decoration: deco('Clave'),
            onSubmitted: (_) => widget.creating ? null : _ok(),
          ),
          if (widget.creating) ...[
            const SizedBox(height: CaseritoSpacing.sm),
            TextField(
              controller: _b,
              obscureText: !_show,
              enableSuggestions: false,
              autocorrect: false,
              inputFormatters: [LengthLimitingTextInputFormatter(64)],
              decoration: deco('Repite la clave'),
              onSubmitted: (_) => _ok(),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: CaseritoSpacing.sm),
            Text(
              _error!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: CaseritoSpacing.lg),
          PrimaryButton(
            label: widget.creating ? 'Crear respaldo' : 'Continuar',
            icon: Icons.lock_outline_rounded,
            expand: true,
            onPressed: _ok,
          ),
        ],
      ),
    );
  }
}

/// Pantalla final tras restaurar: hay que volver a abrir la app.
class RestoredScreen extends StatelessWidget {
  const RestoredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(CaseritoSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SuccessCheck(size: 72),
                const SizedBox(height: CaseritoSpacing.lg),
                Text(
                  'Respaldo restaurado',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: CaseritoSpacing.sm),
                Text(
                  'Cierra Caserito y vuelve a abrirlo para ver los datos '
                  'restaurados. Pedirá el PIN que tenía ese respaldo.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: CaseritoSpacing.xl),
                PrimaryButton(
                  label: 'Cerrar Caserito',
                  icon: Icons.power_settings_new_rounded,
                  onPressed: () {
                    if (Platform.isAndroid) {
                      SystemNavigator.pop();
                    } else {
                      exit(0);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
