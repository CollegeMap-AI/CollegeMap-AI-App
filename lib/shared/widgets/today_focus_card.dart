import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';

class TodayFocusCard extends StatelessWidget {
  const TodayFocusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.today,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Today\'s Focus',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            
            // Focus items
            _buildFocusItem(
              context,
              '1',
              'Review Chemistry Chapter 12',
              'Study for tomorrow\'s test (30 min)',
              Icons.science,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildFocusItem(
              context,
              '2',
              'Research Biology Lab Programs',
              'Find 2 new volunteer opportunities',
              Icons.search,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildFocusItem(
              context,
              '3',
              'Complete SAT Practice',
              'Math section (45 min)',
              Icons.quiz,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusItem(
    BuildContext context,
    String number,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              number,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
        Icon(
          icon,
          color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.6),
        ),
      ],
    );
  }
}
