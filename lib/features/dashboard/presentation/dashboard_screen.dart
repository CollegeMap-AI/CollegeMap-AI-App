import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/services/user_service.dart';
import '../../../core/services/maps_service.dart';
import '../../../shared/widgets/dashboard_card.dart';
import '../../../shared/widgets/today_focus_card.dart';
import '../../../shared/widgets/at_risk_alert.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final MapsService _mapsService = MapsService();
  List<Map<String, dynamic>> _nearbyOpportunities = [];
  bool _isLoadingOpportunities = false;

  @override
  void initState() {
    super.initState();
    _loadNearbyOpportunities();
  }

  Future<void> _loadNearbyOpportunities() async {
    setState(() {
      _isLoadingOpportunities = true;
    });

    try {
      final position = await _mapsService.getCurrentLocation();
      final opportunities = await _mapsService.searchECOpportunitiesNearby(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      setState(() {
        _nearbyOpportunities = opportunities.take(3).toList(); // Show top 3
        _isLoadingOpportunities = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingOpportunities = false;
        // Fallback to mock data
        _nearbyOpportunities = _getMockOpportunities();
      });
    }
  }

  List<Map<String, dynamic>> _getMockOpportunities() {
    return [
      {
        'name': 'Local Library Volunteer Program',
        'description': 'Help organize community events and assist with reading programs',
        'category': 'Community Service',
        'timeCommitment': '3 hrs/week',
        'location': {'name': 'Community Library'},
        'match': 85,
      },
      {
        'name': 'Youth Science Club',
        'description': 'Participate in STEM activities and science fair preparation',
        'category': 'STEM & Innovation',
        'timeCommitment': '2 hrs/week',
        'location': {'name': 'Community Center'},
        'match': 78,
      },
      {
        'name': 'High School Debate League',
        'description': 'Competitive debate team for college preparation',
        'category': 'Academic Programs',
        'timeCommitment': '4 hrs/week',
        'location': {'name': 'Regional High School'},
        'match': 92,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final userData = ref.watch(userServiceProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome message
            Text(
              _getGreeting(userData.name),
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Here\'s your focus for today',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.xl),

            // Today's Focus
            const TodayFocusCard(),
            const SizedBox(height: AppSpacing.xl),

            // At-risk alerts
            const AtRiskAlert(),
            const SizedBox(height: AppSpacing.xl),

            // Quick stats
            Row(
              children: [
                Expanded(
                  child: DashboardCard(
                    title: 'Current GPA',
                    value: userData.gpa?.toStringAsFixed(1) ?? 'N/A',
                    subtitle: _getGpaStatus(userData.gpa),
                    icon: Icons.trending_up,
                    color: _getGpaColor(userData.gpa),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child:                   DashboardCard(
                    title: 'Study Streak',
                    value: '7',
                    subtitle: 'days in a row',
                    icon: Icons.local_fire_department,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // EC Spotlight
            Text(
              'Opportunities Near You',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 200,
              child: _isLoadingOpportunities
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _nearbyOpportunities.length,
                      itemBuilder: (context, index) {
                        final opportunity = _nearbyOpportunities[index];
                        return Container(
                          width: 280,
                          margin: const EdgeInsets.only(right: AppSpacing.lg),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).colorScheme.primaryContainer,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          _getCategoryIcon(opportunity['category']),
                                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              opportunity['name'],
                                              style: Theme.of(context).textTheme.titleMedium,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              opportunity['location']?['name'] ?? 'Near you',
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Expanded(
                                    child: Text(
                                      opportunity['description'],
                                      style: Theme.of(context).textTheme.bodyMedium,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.schedule,
                                        size: 16,
                                        color: Theme.of(context).colorScheme.outline,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        opportunity['timeCommitment'] ?? 'Varies',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${opportunity['match'] ?? 0}% match',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Upcoming milestones
            Text(
              'Upcoming Milestones',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            Column(
              children: [
                _buildMilestone(
                  context,
                  'Chemistry Test',
                  'Tomorrow, 2nd period',
                  Icons.quiz,
                  Colors.red[600]!,
                ),
                _buildMilestone(
                  context,
                  'SAT Registration',
                  'Due in 3 days',
                  Icons.assignment,
                  Colors.grey[700]!,
                ),
                _buildMilestone(
                  context,
                  'Volunteer Hours Log',
                  'Due next week',
                  Icons.volunteer_activism,
                  Colors.grey[600]!,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestone(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // TODO: Navigate to milestone detail
        },
      ),
    );
  }

  String _getGreeting(String name) {
    final hour = DateTime.now().hour;
    String timeOfDay;
    
    if (hour < 12) {
      timeOfDay = 'Good morning';
    } else if (hour < 17) {
      timeOfDay = 'Good afternoon';
    } else {
      timeOfDay = 'Good evening';
    }
    
    final firstName = name.split(' ').first;
    return '$timeOfDay, $firstName!';
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'academic programs':
        return Icons.school;
      case 'stem & innovation':
        return Icons.science;
      case 'community service':
        return Icons.volunteer_activism;
      case 'arts & culture':
        return Icons.palette;
      case 'sports & recreation':
        return Icons.sports_soccer;
      case 'leadership & governance':
        return Icons.group;
      case 'career & vocational':
        return Icons.work;
      default:
        return Icons.category;
    }
  }

  String _getGpaStatus(double? gpa) {
    if (gpa == null) return 'Not set';
    if (gpa >= 3.8) return 'Excellent!';
    if (gpa >= 3.5) return 'Very good';
    if (gpa >= 3.0) return 'Good';
    if (gpa >= 2.5) return 'Fair';
    return 'Needs improvement';
  }

  Color _getGpaColor(double? gpa) {
    if (gpa == null) return Colors.grey;
    if (gpa >= 3.8) return Colors.green;
    if (gpa >= 3.5) return Colors.lightGreen;
    if (gpa >= 3.0) return Colors.orange;
    if (gpa >= 2.5) return Colors.deepOrange;
    return Colors.red;
  }

  String _getGradeDisplay(int grade) {
    switch (grade) {
      case 9: return '9th';
      case 10: return '10th';
      case 11: return '11th';
      case 12: return '12th';
      default: return '${grade}th';
    }
  }

  String _getGradeSubtitle(int grade) {
    switch (grade) {
      case 9: return 'Freshman year';
      case 10: return 'Sophomore year';
      case 11: return 'Junior year';
      case 12: return 'Senior year';
      default: return 'Grade $grade';
    }
  }

  String _getOpportunityMatch(UserData userData) {
    final targetSchool = userData.targetSchools.isNotEmpty 
        ? userData.targetSchools.first 
        : 'your target school';
    final interest = userData.interests.isNotEmpty 
        ? userData.interests.first.toLowerCase() 
        : 'your interests';
    
    return 'Perfect match for your $interest interests and $targetSchool application';
  }
}
