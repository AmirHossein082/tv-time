import 'package:flutter/material.dart';

import '../../core/network/network_exceptions.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  factory ErrorView.fromError(Object error, {VoidCallback? onRetry}) {
    final text = error is NetworkException
        ? error.message
        : 'خطای غیرمنتظره رخ داد.';
    return ErrorView(message: text, onRetry: onRetry);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onRetry, child: const Text('تلاش مجدد')),
            ],
          ],
        ),
      ),
    );
  }
}
