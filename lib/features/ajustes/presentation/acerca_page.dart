import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/illustrations/tiendita.dart';
import '../data/autoria.dart';
import '../data/contacto.dart';

/// Datos del creador.
const creatorName = 'Luis Enrique Siguas Trillo';
const creatorTitle = 'Ingeniería Mecatrónica';
const creatorEmail = 'luis.e.siguas.trillo@gmail.com';

/// Página oficial de descarga (mientras no esté en Google Play). Las
/// versiones se publican ahí con su huella SHA-256 para comprobarlas.
const officialDownloadUrl =
    'https://github.com/LuisSiguasTrillo584/Caserito-Libre/releases';

/// La misma dirección, corta para mostrarla.
const officialDownloadLabel = 'github.com/LuisSiguasTrillo584/Caserito-Libre';

// Paleta del ícono (crema, marrón y coral), solo para esta pantalla.
const _cream = Color(0xFFF5EEE2);
const _brown = Color(0xFF4A3A2E);
const _brownMuted = Color(0xFF6B5A4C);
const _coral = Color(0xFFE8A08A);

/// Acerca de Caserito: ícono, nombre, versión y datos del creador.
/// Funciona sin internet; solo abrir el correo usa otra app.
class AcercaPage extends StatelessWidget {
  const AcercaPage({super.key});

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: creatorEmail));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Correo copiado')));
    }
  }

  void _showFingerprint(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Huella de autoría: $fingerprintCode')),
    );
  }

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: officialDownloadUrl));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Dirección copiada')));
    }
  }

  Future<void> _openDownloads(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(officialDownloadUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    // Sin navegador: se copia la dirección.
    if (!opened && context.mounted) await _copyLink(context);
  }

  Future<void> _writeEmail(BuildContext context) async {
    final opened = await emailDeveloper(ContactTopic.consulta);
    // Sin app de correo: se copia la dirección.
    if (!opened && context.mounted) await _copyEmail(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _brown,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Volver',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/mas'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        // Si no entra, se achica en vez de correrse de su sitio.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Acerca de Caserito',
            style: text.titleLarge?.copyWith(color: _brown),
          ),
        ),
        // Equilibra la flecha de volver: el título queda al centro.
        actions: const [SizedBox(width: kToolbarHeight)],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: CaseritoSpacing.xl,
              vertical: CaseritoSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  // Ícono, nombre y versión.
                  // Dibujado, sin el recuadro de fondo del ícono.
                  Semantics(
                    image: true,
                    label: 'Logo de Caserito',
                    child: const Tiendita(height: 120, ground: _brown),
                  ),
                  const SizedBox(height: CaseritoSpacing.md),
                  Text(
                    'Caserito',
                    style: CaseritoTypography.serif(
                      36,
                      weight: 600,
                    ).copyWith(color: _brown),
                  ),
                  // Mantener presionada la versión muestra la huella de
                  // autoría (para comprobar que esta copia es la original).
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snap) => GestureDetector(
                      onLongPress: () => _showFingerprint(context),
                      child: Text(
                        snap.hasData
                            ? 'Versión ${snap.data!.version}'
                                  '${snap.data!.buildNumber.isEmpty ? '' : ' (${snap.data!.buildNumber})'}'
                            : ' ',
                        style: text.bodyMedium?.copyWith(color: _brownMuted),
                      ),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.xl),
                  // Separador sutil.
                  LayoutBuilder(
                    builder: (context, c) => Row(
                      children: [
                        // Las dos líneas se reparten lo que sobra: así el
                        // texto queda justo al centro.
                        const Expanded(child: _Line()),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: math.max(0, c.maxWidth - 64),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: CaseritoSpacing.md,
                            ),
                            child: Text(
                              'Desarrollado por',
                              textAlign: TextAlign.center,
                              style: text.labelLarge?.copyWith(
                                color: _brownMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        const Expanded(child: _Line()),
                      ],
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.xl),
                  // Emblema del creador, sin fondo, sobre el crema de la app.
                  Image.asset(
                    'assets/branding/leon_creador.png',
                    width: 136,
                    height: 136,
                    fit: BoxFit.contain,
                    semanticLabel: 'Emblema del creador',
                  ),
                  const SizedBox(height: CaseritoSpacing.lg),
                  Text(
                    creatorName,
                    textAlign: TextAlign.center,
                    style: CaseritoTypography.serif(
                      24,
                      weight: 600,
                    ).copyWith(color: _brown),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    creatorTitle,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: _brownMuted),
                  ),
                  const SizedBox(height: CaseritoSpacing.lg),
                  // Correo: tocar abre el correo; mantener presionado copia.
                  Semantics(
                    button: true,
                    label:
                        'Escribir a $creatorEmail. Mantén presionado para '
                        'copiar.',
                    excludeSemantics: true,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(CaseritoRadii.pill),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(CaseritoRadii.pill),
                        onTap: () => _writeEmail(context),
                        onLongPress: () => _copyEmail(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: CaseritoSpacing.lg,
                            vertical: CaseritoSpacing.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.mail_outline_rounded,
                                color: _brown,
                                size: 20,
                              ),
                              const SizedBox(width: CaseritoSpacing.xs),
                              // Nunca se parte: si no cabe, se achica.
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    creatorEmail,
                                    maxLines: 1,
                                    style: text.bodyLarge?.copyWith(
                                      color: _brown,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.xs),
                  TextButton.icon(
                    onPressed: () => _copyEmail(context),
                    style: TextButton.styleFrom(foregroundColor: _brownMuted),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copiar correo'),
                  ),
                  const SizedBox(height: CaseritoSpacing.xl),
                  // Dónde descargar la app original (evita copias cambiadas).
                  Text(
                    'Descarga oficial',
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(color: _brown),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Instala la app y sus actualizaciones solo desde aquí '
                    '(o desde Google Play, cuando esté). Una copia de otro '
                    'lado puede estar cambiada.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: _brownMuted),
                  ),
                  const SizedBox(height: CaseritoSpacing.sm),
                  Semantics(
                    button: true,
                    label:
                        'Abrir la página oficial de descarga en GitHub. '
                        'Mantén presionado para copiar la dirección.',
                    excludeSemantics: true,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(CaseritoRadii.lg),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(CaseritoRadii.lg),
                        onTap: () => _openDownloads(context),
                        onLongPress: () => _copyLink(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: CaseritoSpacing.lg,
                            vertical: CaseritoSpacing.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.download_rounded,
                                color: _brown,
                                size: 20,
                              ),
                              const SizedBox(width: CaseritoSpacing.xs),
                              Flexible(
                                child: Text(
                                  'Abrir la página de descarga',
                                  textAlign: TextAlign.center,
                                  style: text.bodyLarge?.copyWith(
                                    color: _brown,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // La dirección completa, en una sola línea.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      officialDownloadLabel,
                      maxLines: 1,
                      style: text.bodySmall?.copyWith(color: _brownMuted),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.xxl),
                  OutlinedButton.icon(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Caserito',
                      applicationLegalese: copyrightNotice,
                      applicationIcon: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Image.asset(
                          'assets/branding/caserito_icon.png',
                          width: 64,
                        ),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _brown,
                      side: const BorderSide(color: _coral, width: 1.5),
                    ),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Licencias'),
                  ),
                  const SizedBox(height: CaseritoSpacing.lg),
                  Text(
                    copyrightNotice,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: _brownMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) =>
      Container(height: 1.2, color: _coral.withValues(alpha: 0.6));
}
