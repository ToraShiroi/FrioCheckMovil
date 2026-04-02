import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SellerBottomNav extends StatelessWidget {
  final String currentScreen;

  const SellerBottomNav({
    super.key,
    required this.currentScreen,
  });

  IconData _getLogoForScreen(String screen) {
    switch (screen) {
      case 'route':
        return Icons.alt_route_rounded;
      case 'metrics':
        return Icons.insights_rounded;
      case 'map':
        return Icons.explore_rounded;
      default:
        return Icons.ac_unit;
    }
  }

  bool _shouldShowLogo(String screen) {
    return screen == 'route' || screen == 'metrics' || screen == 'map';
  }

  void _navigate(BuildContext context, String screen) {
    switch (screen) {
      case 'home':
        context.go('/home');
        break;
      case 'credential':
        context.push('/seller-credential');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final backgroundColor = isDark ? const Color(0xFF09101C) : Colors.white;
    final logoIcon = _getLogoForScreen(currentScreen);
    final showLogo = _shouldShowLogo(currentScreen);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          top: BorderSide(
            color:
                isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(
                context: context,
                icon: Icons.home_rounded,
                label: 'Inicio',
                screen: 'home',
                primaryColor: primaryColor,
                isDark: isDark,
              ),
              if (showLogo)
                _buildLogoCenter(primaryColor, logoIcon)
              else
                const SizedBox(width: 56),
              _buildNavItem(
                context: context,
                icon: Icons.person_rounded,
                label: 'Credencial',
                screen: 'credential',
                primaryColor: primaryColor,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String screen,
    required Color primaryColor,
    required bool isDark,
  }) {
    final isSelected = screen == currentScreen;
    final color = isSelected
        ? primaryColor
        : (isDark ? Colors.grey.shade500 : Colors.grey.shade400);

    return InkWell(
      onTap: () => _navigate(context, screen),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoCenter(Color primaryColor, IconData logoIcon) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: primaryColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Icon(
        logoIcon,
        color: primaryColor,
        size: 28,
      ),
    );
  }
}
