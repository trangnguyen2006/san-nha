import 'package:flutter/material.dart';

import '../core/theme.dart';

// =====================================================================
// 3 TRẠNG THÁI BẮT BUỘC của mỗi màn (theo RULE): đang tải / lỗi / trống.
// Cách dùng khi nối service (ví dụ):
//
//   FutureBuilder<List<Venue>>(
//     future: _future,
//     builder: (context, snap) {
//       if (snap.connectionState == ConnectionState.waiting) return const LoadingView();
//       if (snap.hasError) return ErrorView(message: '${snap.error}', onRetry: _reload);
//       final list = snap.data ?? [];
//       if (list.isEmpty) return const EmptyView(message: 'Chưa có sân nào.');
//       return ListView(...);
//     },
//   )
// =====================================================================

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Đang tải...'});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.darkGreen)),
          const SizedBox(height: 12),
          Text(message, style: AppStyles.muted),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});
  final String message; // hiện e.message
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: AppColors.red),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.text)),
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(onPressed: onRetry, child: const Text('Thử lại')),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, this.icon, this.actionText, this.onAction});
  final String message;
  final IconData? icon;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 34, color: AppColors.muted), const SizedBox(height: 10)],
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          if (actionText != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
              child: Text(actionText!),
            ),
          ],
        ],
      ),
    );
  }
}