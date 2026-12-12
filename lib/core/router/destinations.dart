import 'package:flutter/material.dart';

/// Secciones principales. El orden define el índice de cada rama del
/// router y el atajo de teclado en escritorio (Ctrl+1 … Ctrl+8).
enum AppDestination {
  inicio(
    path: '/inicio',
    label: 'Inicio',
    desktopLabelOverride: 'Panel',
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard_rounded,
  ),
  inventario(
    path: '/inventario',
    label: 'Inventario',
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2_rounded,
  ),
  vender(
    path: '/vender',
    label: 'Vender',
    desktopLabelOverride: 'Nueva venta',
    icon: Icons.point_of_sale_outlined,
    selectedIcon: Icons.point_of_sale_rounded,
  ),
  compras(
    path: '/compras',
    label: 'Compras',
    icon: Icons.local_shipping_outlined,
    selectedIcon: Icons.local_shipping_rounded,
  ),
  fiados(
    path: '/fiados',
    label: 'Fiados',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
  ),
  encargos(
    path: '/encargos',
    label: 'Encargos',
    icon: Icons.assignment_outlined,
    selectedIcon: Icons.assignment_rounded,
  ),
  reportes(
    path: '/reportes',
    label: 'Reportes',
    icon: Icons.insert_chart_outlined_rounded,
    selectedIcon: Icons.insert_chart_rounded,
  ),
  mas(
    path: '/mas',
    label: 'Más',
    desktopLabelOverride: 'Ajustes',
    icon: Icons.menu_rounded,
    selectedIcon: Icons.menu_open_rounded,
  );

  const AppDestination({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.desktopLabelOverride,
  });

  final String path;
  final String label;
  final String? desktopLabelOverride;
  final IconData icon;
  final IconData selectedIcon;

  String get desktopLabel => desktopLabelOverride ?? label;

  /// Secciones visibles en la barra inferior del móvil. Compras, Fiados,
  /// Encargos y Reportes se abren desde Inicio y desde Más.
  static const mobileBar = [inicio, inventario, vender, mas];
}
