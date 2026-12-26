import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/lista_web.dart';
import '../lista_web_controller.dart';
import 'pedido_widgets.dart';

/// Nombre y WhatsApp que verán los clientes. Devuelve verdadero si guardó.
Future<bool> showListaWebSheet(BuildContext context, WidgetRef ref) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      builder: (_) => const _ListaWebSheet(),
    ) ??
    false;

/// El enlace fijo, arriba de la lista del día.
class ListaWebCard extends ConsumerWidget {
  const ListaWebCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final web = ref.watch(listaWebProvider);
    final link = ref.watch(listaWebLinkProvider).value;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final live = web != null && web.published && link != null;

    Future<void> shareLink() async {
      final copied = await shareText(
        'Mira lo que hay hoy en ${web!.name} y arma tu pedido: $link',
      );
      if (copied && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enlace copiado. Pégalo en tu estado o en un chat.'),
          ),
        );
      }
    }

    Future<void> remove() async {
      final ok = await showConfirmDialog(
        context,
        title: '¿Quitar tu lista de internet?',
        message:
            'Se abrirá tu navegador para quitarla y nadie más la verá. Si la '
            'vuelves a publicar, tu enlace será el mismo.',
        confirmLabel: 'Quitar',
        icon: Icons.visibility_off_outlined,
      );
      if (ok) await ref.read(listaWebProvider.notifier).remove();
    }

    return NeuSurface(
      radius: CaseritoRadii.lg,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              live ? 'Tu enlace' : 'Tu lista, siempre en el mismo enlace',
              style: CaseritoTypography.serif(
                22,
                weight: 700,
              ).copyWith(color: theme.colorScheme.onSurface),
            ),
          ),
          const SizedBox(height: CaseritoSpacing.xxs),
          if (!live)
            Text(
              'Compártelo una vez. Tus clientes ven lo que hay hoy, buscan y '
              'te mandan su pedido por WhatsApp.',
              style: muted,
            )
          else ...[
            SelectableText(
              link.replaceFirst(RegExp(r'^https?://'), ''),
              style: theme.textTheme.bodyLarge,
            ),
            Text('Ponlo en tu estado o en tu grupo: no cambia.', style: muted),
            if (web.oldServer.isNotEmpty) ...[
              const SizedBox(height: CaseritoSpacing.sm),
              Text(
                'Te falta un paso: avisar a quienes tienen tu enlace anterior.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: CaseritoSpacing.xs),
              SecondaryButton(
                label: 'Avisar mi cambio',
                icon: Icons.campaign_outlined,
                expand: true,
                onPressed: ref.read(listaWebProvider.notifier).announceMove,
              ),
            ],
            const SizedBox(height: CaseritoSpacing.sm),
            SecondaryButton(
              label: 'Compartir enlace',
              icon: Icons.ios_share_rounded,
              expand: true,
              onPressed: shareLink,
            ),
            const SizedBox(height: CaseritoSpacing.xs),
            Wrap(
              spacing: CaseritoSpacing.xs,
              children: [
                PlainOption(
                  label: 'Cambiar datos',
                  icon: Icons.edit_outlined,
                  onTap: () => showListaWebSheet(context, ref),
                ),
                PlainOption(
                  label: 'Cartel para tu puerta',
                  icon: Icons.qr_code_2_rounded,
                  onTap: () => context.push('/encargos/cartel'),
                ),
                PlainOption(
                  label: 'Quitar de internet',
                  icon: Icons.visibility_off_outlined,
                  onTap: remove,
                ),
              ],
            ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: PlainOption(
              label: web != null && web.server.isNotEmpty
                  ? 'Mi propia página'
                  : 'Usar mi propia página',
              icon: Icons.cloud_outlined,
              onTap: () => context.push('/encargos/mi-enlace'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListaWebSheet extends ConsumerStatefulWidget {
  const _ListaWebSheet();

  @override
  ConsumerState<_ListaWebSheet> createState() => _ListaWebSheetState();
}

class _ListaWebSheetState extends ConsumerState<_ListaWebSheet> {
  late final ListaWeb? _before = ref.read(listaWebProvider);
  late final bool _first = (_before?.name ?? '').isEmpty;
  late final _name = TextEditingController(text: _before?.name);
  late final _phone = TextEditingController(text: _before?.phone);
  String? _nameError;
  String? _phoneError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final phone = whatsappNumber(_phone.text);
    setState(() {
      _nameError = _name.text.trim().isEmpty
          ? 'Escribe el nombre de tu bodega.'
          : null;
      _phoneError = phone == null
          ? 'Revisa el número: son 9 dígitos, como 987 654 321.'
          : null;
    });
    if (_nameError != null || phone == null) return;
    ref
        .read(listaWebProvider.notifier)
        .configure(name: _name.text, phone: phone);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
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
            'Lo que verán tus clientes',
            style: CaseritoTypography.serif(24, weight: 700),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          TextField(
            controller: _name,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nombre de tu bodega',
              errorText: _nameError,
              errorMaxLines: 3,
              counterText: '',
            ),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          TextField(
            controller: _phone,
            maxLength: 20,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'WhatsApp (opcional)',
              helperText: 'Para que el pedido te llegue directo',
              helperMaxLines: 3,
              errorText: _phoneError,
              errorMaxLines: 3,
              counterText: '',
            ),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          Text(
            'Se publican estos datos y tus productos con sus precios: los ve '
            'cualquiera que tenga el enlace. Tus clientes, ventas, fiados y '
            'caja nunca salen de aquí.',
            style: muted,
          ),
          const SizedBox(height: CaseritoSpacing.md),
          PrimaryButton(
            label: _first ? 'Publicar mi lista' : 'Guardar',
            icon: Icons.check_rounded,
            expand: true,
            onPressed: _save,
          ),
          if (!_first) ...[
            const SizedBox(height: CaseritoSpacing.xs),
            Text(
              'El cambio se ve cuando toques “Actualizar mi lista”.',
              textAlign: TextAlign.center,
              style: muted,
            ),
          ],
        ],
      ),
    );
  }
}
