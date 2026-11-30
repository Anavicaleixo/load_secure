import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Drawer(
      width: 224,
      backgroundColor: const Color(0xFF111111),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 54,
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  const Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                        children: [
                          TextSpan(
                            text: 'LOAD',
                            style: TextStyle(color: Colors.white),
                          ),
                          TextSpan(
                            text: 'SECURE',
                            style: TextStyle(color: AppColors.red),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar menu',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 19),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            _DrawerItem(
              icon: Icons.dashboard_outlined,
              label: 'Dashboard',
              selected: location == AppRoutes.dashboard,
              onTap: () => context.go(AppRoutes.dashboard),
            ),
            _DrawerItem(
              icon: Icons.warning_amber_rounded,
              label: 'Impactos',
              selected: false,
              onTap: () => context.go(
                '${AppRoutes.dashboard}?section=impactos',
              ),
            ),
            _DrawerItem(
              icon: Icons.swap_horiz_rounded,
              label: 'Movimentações',
              selected: false,
              onTap: () => context.go(
                '${AppRoutes.dashboard}?section=movimentacoes',
              ),
            ),
            _DrawerItem(
              icon: Icons.inventory_2_outlined,
              label: 'Estoque',
              selected: location == AppRoutes.cargos,
              onTap: () => context.go(AppRoutes.cargos),
            ),
            _DrawerItem(
              icon: Icons.checklist_rounded,
              label: 'Checklists',
              selected: false,
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('A área de checklists ainda não está disponível.'),
                  ),
                );
              },
            ),
            _DrawerItem(
              icon: Icons.settings_outlined,
              label: 'Configurações',
              selected: location == AppRoutes.profile,
              onTap: () => context.go(AppRoutes.profile),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Material(
          color: selected ? AppColors.redDark.withAlpha(100) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: SizedBox(
              height: 38,
              child: Row(
                children: [
                  const SizedBox(width: 11),
                  Icon(icon, size: 17, color: AppColors.red),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
