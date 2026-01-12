import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';

/// Dialog shown when user reaches message limit
class MessageLimitDialog extends StatelessWidget {
  const MessageLimitDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const MessageLimitDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.message_outlined,
                size: 48,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Message Limit Reached',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'You\'ve used all your free messages. Subscribe to continue chatting with your therapist.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push(AppRoutes.payment);
                },
                child: const Text('Subscribe Now'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Maybe Later'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline message limit banner
class MessageLimitBanner extends StatelessWidget {
  final int remaining;
  final VoidCallback? onSubscribe;

  const MessageLimitBanner({
    super.key,
    required this.remaining,
    this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
    if (remaining > 5) return const SizedBox.shrink();

    final isUrgent = remaining <= 2;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: isUrgent
          ? AppColors.error.withOpacity(0.1)
          : AppColors.warning.withOpacity(0.1),
      child: Row(
        children: [
          Icon(
            isUrgent ? Icons.warning : Icons.info_outline,
            color: isUrgent ? AppColors.error : AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              remaining == 0
                  ? 'No messages remaining'
                  : '$remaining message${remaining == 1 ? '' : 's'} remaining',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isUrgent ? AppColors.error : AppColors.warning,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          if (onSubscribe != null)
            TextButton(
              onPressed: onSubscribe,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Subscribe'),
            ),
        ],
      ),
    );
  }
}
