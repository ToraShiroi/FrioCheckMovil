import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/providers/auth_provider.dart';

class AppUserAvatar extends ConsumerWidget {
  final double radius;
  final bool showBorder;

  const AppUserAvatar({
    super.key,
    this.radius = 16,
    this.showBorder = true,
  });

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCyan = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00B4D8);
    final userName = ref.watch(userNameProvider);
    final initials = _getInitials(userName);

    return GestureDetector(
      onTap: () => context.push('/profile'),
      child: Container(
        padding: showBorder ? const EdgeInsets.all(2) : null,
        decoration: showBorder ? BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: primaryCyan, width: 2),
        ) : null,
        child: CircleAvatar(
          radius: radius,
          backgroundColor: primaryCyan.withOpacity(0.2),
          child: Text(
            initials,
            style: TextStyle(
              color: primaryCyan,
              fontSize: radius * 0.8,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
