import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_drawer.dart';
import './app_user_avatar.dart';

class DashboardTab {
  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final Widget body;

  const DashboardTab({
    required this.label,
    required this.icon,
    this.activeIcon,
    required this.body,
  });
}

class FrioCheckDashboardWrapper extends ConsumerStatefulWidget {
  final String appBarTitle;
  final List<DashboardTab> tabs;
  final String currentRoute;
  final int? inventoryTabIndex;
  final int? ordersTabIndex;

  const FrioCheckDashboardWrapper({
    super.key,
    required this.appBarTitle,
    required this.tabs,
    required this.currentRoute,
    this.inventoryTabIndex,
    this.ordersTabIndex,
  });

  @override
  ConsumerState<FrioCheckDashboardWrapper> createState() =>
      _FrioCheckDashboardWrapperState();
}

class _FrioCheckDashboardWrapperState
    extends ConsumerState<FrioCheckDashboardWrapper> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
          return;
        }

        final bool shouldPop = await _showExitDialog(context, isDark, cyanColor) ?? false;
        if (shouldPop) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        drawer: AppDrawer(
          currentRoute: widget.currentRoute,
          onHomeTapped: () {
            if (_selectedIndex != 0) {
              setState(() => _selectedIndex = 0);
            }
          },
          onInventoryTapped: widget.inventoryTabIndex != null ? () {
            setState(() => _selectedIndex = widget.inventoryTabIndex!);
          } : null,
          onOrdersTapped: widget.ordersTabIndex != null ? () {
            setState(() => _selectedIndex = widget.ordersTabIndex!);
          } : null,
        ),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: Text(widget.appBarTitle, 
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          actions: [
            const AppUserAvatar(),
            const SizedBox(width: 16),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: widget.tabs.map((tab) => tab.body).toList(),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          selectedItemColor: cyanColor,
          unselectedItemColor: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          type: BottomNavigationBarType.fixed,
          backgroundColor: isDark ? const Color(0xFF09101C) : Colors.white,
          elevation: 8,
          items: widget.tabs.map((tab) {
            return BottomNavigationBarItem(
              icon: Icon(tab.icon),
              activeIcon: Icon(tab.activeIcon ?? tab.icon),
              label: tab.label.toUpperCase(),
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<bool?> _showExitDialog(BuildContext context, bool isDark, Color primaryCyan) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF131B2A) : Colors.white,
          title: Text('Salir de FrioCheck',
              style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1E232C),
                  fontWeight: FontWeight.bold)),
          content: Text('¿Estás seguro que deseas cerrar la aplicación?',
              style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade700)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Salir',
                  style: TextStyle(color: primaryCyan, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
