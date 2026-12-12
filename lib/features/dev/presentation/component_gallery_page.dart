import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../ajustes/presentation/appearance_controller.dart';

/// Galería de componentes (solo en modo debug): `/dev/componentes`.
///
/// TODOS los datos de esta pantalla son FICTICIOS y solo sirven para ver el
/// diseño. No forman parte del catálogo semilla ni tienen precios reales.
class ComponentGalleryPage extends ConsumerStatefulWidget {
  const ComponentGalleryPage({super.key});

  static const routeName = '/dev/componentes';

  @override
  ConsumerState<ComponentGalleryPage> createState() =>
      _ComponentGalleryPageState();
}

enum _DemoUnit { kg, g, unidad, saco }

class _ComponentGalleryPageState extends ConsumerState<ComponentGalleryPage> {
  _DemoUnit _unit = _DemoUnit.kg;
  double? _qty = 2.5;

  // Ficticio: el PIN de demostración es 1234.
  Future<bool> _checkDemoPin(String pin) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final ok = pin == '1234';
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN correcto (demostración)')),
      );
    }
    return ok;
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= CaseritoBreakpoints.desktop
        ? 3
        : width >= CaseritoBreakpoints.tablet
        ? 2
        : 1;

    final sections = <Widget>[
      _Section(
        title: 'Tarjeta KPI',
        children: [
          const SizedBox(
            height: 248,
            child: KpiCard.hero(
              label: 'Vendido hoy',
              value: 'S/ 482.50',
              delta: '12% vs ayer',
              caption: 'Ganancia S/ 96.10',
            ),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          SizedBox(
            height: 132,
            child: Row(
              children: [
                Expanded(
                  child: KpiCard(
                    label: 'Ganancia',
                    value: formatSoles(96.1),
                    icon: Icons.savings_outlined,
                    caption: 'margen 19.9%',
                  ),
                ),
                const SizedBox(width: CaseritoSpacing.sm),
                const Expanded(
                  child: KpiCard(
                    label: 'Gastos',
                    value: 'S/ 35.00',
                    icon: Icons.receipt_long_outlined,
                    delta: '8% vs ayer',
                    deltaPositive: false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      _Section(
        title: 'Fila de producto y chip de estado',
        children: [
          const Wrap(
            spacing: CaseritoSpacing.xs,
            runSpacing: CaseritoSpacing.xs,
            children: [
              StatusChip(status: StockStatus.normal),
              StatusChip(status: StockStatus.low),
              StatusChip(status: StockStatus.out),
              StatusChip(status: StockStatus.expiring),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.md),
          ProductRow(
            name: 'Arroz extra (ficticio)',
            detail: '2.5 kg · mín. 10 kg',
            status: StockStatus.low,
            price: 'S/ 4.50 /kg',
            onTap: () => _toast('Abrir producto'),
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          ProductRow(
            name: 'Leche evaporada (ficticio)',
            detail: '0 unid.',
            status: StockStatus.out,
            onTap: () => _toast('Abrir producto'),
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          ProductRow(
            name: 'Yogur de fresa 1 L (ficticio)',
            detail: 'Lote L-0142 · 6 unid.',
            status: StockStatus.expiring,
            statusLabel: 'Vence en 3 días',
            onTap: () => _toast('Abrir producto'),
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          ProductRow(
            name:
                'Fideo spaghetti 500 g con nombre muy largo para probar '
                'el corte (ficticio)',
            detail: '48 unid.',
            price: 'S/ 3.20',
            onTap: () => _toast('Abrir producto'),
          ),
        ],
      ),
      _Section(
        title: 'Botones',
        children: [
          MoneyButton(
            label: 'Vender',
            expand: true,
            onPressed: () => _toast('Nueva venta'),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          PrimaryButton(
            label: 'Guardar producto',
            icon: Icons.check_rounded,
            expand: true,
            onPressed: () => _toast('Guardado'),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          SecondaryButton(
            label: 'Escanear código',
            icon: Icons.qr_code_scanner_rounded,
            expand: true,
            onPressed: () => _toast('Escanear'),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          const Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Guardando',
                  loading: true,
                  onPressed: null,
                ),
              ),
              SizedBox(width: CaseritoSpacing.sm),
              Expanded(
                child: SecondaryButton(label: 'Desactivado', onPressed: null),
              ),
            ],
          ),
        ],
      ),
      _Section(
        title: 'Campo numérico y selector de unidad',
        children: [
          UnitSelector<_DemoUnit>(
            label: 'Unidad de venta',
            selected: _unit,
            onChanged: (u) => setState(() => _unit = u),
            options: const [
              UnitOption(value: _DemoUnit.kg, label: 'kg'),
              UnitOption(value: _DemoUnit.g, label: 'g', hint: '1000 g = 1 kg'),
              UnitOption(value: _DemoUnit.unidad, label: 'Unidad'),
              UnitOption(
                value: _DemoUnit.saco,
                label: 'Saco',
                hint: '1 saco = 50 kg (ejemplo ficticio)',
              ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.lg),
          DecimalField(
            label: 'Cantidad',
            unit: _unit.name == 'unidad' ? 'unid.' : _unit.name,
            initialValue: 2.5,
            step: 0.25,
            decimals: _unit == _DemoUnit.unidad ? 0 : 3,
            helper: 'Puedes usar coma o punto: 2,5 = 2.5',
            onChanged: (v) => setState(() => _qty = v),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          const DecimalField(
            label: 'Precio de venta',
            prefix: 'S/',
            decimals: 2,
            required: true,
            max: 99999,
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          Text(
            'Valor leído: ${_qty == null ? '—' : formatQuantity(_qty!)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      _Section(
        title: 'Teclado de PIN',
        subtitle: 'PIN de demostración: 1234',
        children: [
          Center(child: PinPad(onCompleted: _checkDemoPin, autofocus: false)),
        ],
      ),
      _Section(
        title: 'Estado vacío y diálogo de confirmación',
        children: [
          NeuSurface(
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Agrega tu primer producto',
              message:
                  'Registra lo que vendes para controlar stock, '
                  'vencimientos y ganancias.',
              actionLabel: 'Nuevo producto',
              actionIcon: Icons.add_rounded,
              onAction: () => _toast('Nuevo producto'),
            ),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          SecondaryButton(
            label: 'Anular venta (diálogo)',
            icon: Icons.block_rounded,
            expand: true,
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: '¿Anular esta venta?',
                message:
                    'Los productos vuelven al stock y la venta queda '
                    'registrada como anulada.',
                confirmLabel: 'Anular venta',
                destructive: true,
                icon: Icons.warning_amber_rounded,
              );
              _toast(ok ? 'Venta anulada (demostración)' : 'Sin cambios');
            },
          ),
        ],
      ),
    ];

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Galería de componentes'),
          actions: [
            IconButton(
              tooltip: isDark ? 'Usar tema claro' : 'Usar tema oscuro',
              onPressed: () => ref
                  .read(appearanceProvider.notifier)
                  .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
            const SizedBox(width: CaseritoSpacing.xs),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(CaseritoSpacing.md),
            children: [
              const _FictitiousBanner(),
              const SizedBox(height: CaseritoSpacing.md),
              _ColumnsLayout(columns: columns, children: sections),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reparte las secciones en N columnas (1 móvil, 2 tablet, 3 escritorio).
class _ColumnsLayout extends StatelessWidget {
  const _ColumnsLayout({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in children) ...[
            c,
            const SizedBox(height: CaseritoSpacing.xl),
          ],
        ],
      );
    }
    final cols = List.generate(columns, (_) => <Widget>[]);
    for (var i = 0; i < children.length; i++) {
      cols[i % columns].add(children[i]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var c = 0; c < columns; c++) ...[
          if (c > 0) const SizedBox(width: CaseritoSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final w in cols[c]) ...[
                  w,
                  const SizedBox(height: CaseritoSpacing.xl),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.subtitle});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleLarge),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: CaseritoSpacing.sm),
        ...children,
      ],
    );
  }
}

class _FictitiousBanner extends StatelessWidget {
  const _FictitiousBanner();

  @override
  Widget build(BuildContext context) {
    final tone = context.statusColors.expiring;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: CaseritoRadii.button,
      ),
      child: Padding(
        padding: const EdgeInsets.all(CaseritoSpacing.sm),
        child: Row(
          children: [
            Icon(Icons.science_outlined, color: tone.foreground),
            const SizedBox(width: CaseritoSpacing.xs),
            Expanded(
              child: Text(
                'Modo desarrollo · Todos los datos de esta pantalla son '
                'ficticios.',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: tone.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
