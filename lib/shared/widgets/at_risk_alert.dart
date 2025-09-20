import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';

class AtRiskAlert extends StatelessWidget {
  const AtRiskAlert({super.key});

  @override
  Widget build(BuildContext context) {
    // For demo purposes, showing an at-risk alert
    // In real app, this would be conditional based on actual data
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_rounded,
            color: Colors.orange,
            size: 24,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chemistry needs attention',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.orange[800],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Your grade dropped to 78%. Let\'s create a study plan.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to study plan creation
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[600],
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Fix It'),
            ),
        ],
      ),
    );
  }
}
