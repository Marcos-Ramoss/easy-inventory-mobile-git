import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AppToastSeverity { success, info, warn, error }

/// Notificações padronizadas equivalentes ao MessageService/Toast do PrimeNG.
class AppToast {
  const AppToast._();

  static void show(
    BuildContext context, {
    required String title,
    required String message,
    AppToastSeverity severity = AppToastSeverity.info,
  }) {
    final colors = _resolveColors(severity);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.background,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: colors.border),
        ),
        content: Row(
          children: [
            Icon(colors.icon, color: colors.foreground, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: TextStyle(
                      color: colors.foreground,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static _ToastColors _resolveColors(AppToastSeverity severity) {
    switch (severity) {
      case AppToastSeverity.success:
        return const _ToastColors(
          background: AppTheme.successSoft,
          foreground: AppTheme.success,
          border: AppTheme.success,
          icon: Icons.check_circle_outline,
        );
      case AppToastSeverity.warn:
        return const _ToastColors(
          background: AppTheme.warningSoft,
          foreground: AppTheme.warning,
          border: AppTheme.warning,
          icon: Icons.warning_amber_rounded,
        );
      case AppToastSeverity.error:
        return const _ToastColors(
          background: AppTheme.dangerSoft,
          foreground: AppTheme.danger,
          border: AppTheme.danger,
          icon: Icons.error_outline,
        );
      case AppToastSeverity.info:
        return const _ToastColors(
          background: AppTheme.primarySoft,
          foreground: AppTheme.primary,
          border: AppTheme.primary,
          icon: Icons.info_outline,
        );
    }
  }
}

class _ToastColors {
  const _ToastColors({
    required this.background,
    required this.foreground,
    required this.border,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final IconData icon;
}
