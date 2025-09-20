import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';

class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTimeline = 'High School';

  final List<String> _timelines = [
    'High School',
    'This Year',
    'Next Year',
    'College Prep',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Roadmap'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Timeline'),
            Tab(text: 'Progress'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTimelineTab(),
          _buildProgressTab(),
        ],
      ),
    );
  }

  Widget _buildTimelineTab() {
    return Column(
      children: [
        // Timeline selector
        _buildTimelineSelector(),
        
        // Timeline content
        Expanded(
          child: _buildTimelineContent(),
        ),
      ],
    );
  }

  Widget _buildTimelineSelector() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Timeline View',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _timelines.length,
              itemBuilder: (context, index) {
                final timeline = _timelines[index];
                final isSelected = _selectedTimeline == timeline;
                
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(timeline),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTimeline = timeline;
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineContent() {
    final milestones = _getTimelineMilestones(_selectedTimeline);
    
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: milestones.length,
      itemBuilder: (context, index) {
        final milestone = milestones[index];
        final isLast = index == milestones.length - 1;
        
        return _buildTimelineMilestone(milestone, isLast);
      },
    );
  }

  Widget _buildTimelineMilestone(Map<String, dynamic> milestone, bool isLast) {
    final isCompleted = milestone['completed'] as bool;
    final isInProgress = milestone['inProgress'] as bool? ?? false;
    final importance = milestone['importance'] as String;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.green.shade600
                    : isInProgress
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 2,
                ),
              ),
              child: Icon(
                isCompleted
                    ? Icons.check
                    : isInProgress
                        ? Icons.schedule
                        : Icons.radio_button_unchecked,
                size: 14,
                color: Colors.white,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              ),
          ],
        ),
        
        const SizedBox(width: 16),
        
        // Milestone content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      milestone['title'] as String,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  _buildImportanceBadge(importance),
                ],
              ),
              
              const SizedBox(height: 4),
              
              Text(
                milestone['description'] as String,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    milestone['timeframe'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (milestone['deadline'] != null) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      milestone['deadline'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              
              if (milestone['actionItems'] != null) ...[
                const SizedBox(height: 12),
                ...(milestone['actionItems'] as List<String>).map((item) =>
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_right,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              if (!isCompleted) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (!isInProgress)
                      OutlinedButton.icon(
                        onPressed: () => _startMilestone(milestone),
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Start'),
                      ),
                    if (isInProgress) ...[
                      OutlinedButton.icon(
                        onPressed: () => _viewMilestoneDetails(milestone),
                        icon: const Icon(Icons.info, size: 18),
                        label: const Text('Details'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _completeMilestone(milestone),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Complete'),
                      ),
                    ],
                  ],
                ),
              ],
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImportanceBadge(String importance) {
    Color color;
    switch (importance.toLowerCase()) {
      case 'critical':
        color = Colors.red.shade600;
        break;
      case 'high':
        color = Colors.orange.shade600;
        break;
      case 'medium':
        color = Colors.blue.shade600;
        break;
      default:
        color = Colors.grey.shade600;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        importance.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildProgressTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall progress
          _buildOverallProgress(),
          const SizedBox(height: 24),
          
          // Category progress
          _buildCategoryProgress(),
          const SizedBox(height: 24),
          
          // Recent achievements
          _buildRecentAchievements(),
        ],
      ),
    );
  }

  Widget _buildOverallProgress() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overall Progress',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'College Readiness',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: 0.68,
                        backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '68% Complete',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                CircularProgressIndicator(
                  value: 0.68,
                  strokeWidth: 8,
                  backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryProgress() {
    final categories = [
      {'name': 'Academic Performance', 'progress': 0.85, 'color': Colors.blue},
      {'name': 'Extracurriculars', 'progress': 0.60, 'color': Colors.green},
      {'name': 'Test Preparation', 'progress': 0.45, 'color': Colors.orange},
      {'name': 'College Applications', 'progress': 0.20, 'color': Colors.purple},
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Progress by Category',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        ...categories.map((category) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      category['name'] as String,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${((category['progress'] as double) * 100).round()}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: category['progress'] as double,
                  backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    (category['color'] as MaterialColor).shade600,
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildRecentAchievements() {
    final achievements = [
      {
        'title': 'Chemistry Lab Report Completed',
        'date': '2 days ago',
        'icon': Icons.science,
        'color': Colors.green,
      },
      {
        'title': 'SAT Registration Completed',
        'date': '1 week ago',
        'icon': Icons.assignment,
        'color': Colors.blue,
      },
      {
        'title': 'NHS Application Submitted',
        'date': '2 weeks ago',
        'icon': Icons.school,
        'color': Colors.purple,
      },
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Achievements',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        ...achievements.map((achievement) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: (achievement['color'] as MaterialColor).shade100,
              child: Icon(
                achievement['icon'] as IconData,
                color: (achievement['color'] as MaterialColor).shade600,
              ),
            ),
            title: Text(achievement['title'] as String),
            subtitle: Text(achievement['date'] as String),
            trailing: Icon(
              Icons.check_circle,
              color: Colors.green.shade600,
            ),
          ),
        )),
      ],
    );
  }

  void _startMilestone(Map<String, dynamic> milestone) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Started: ${milestone['title']}')),
    );
  }

  void _completeMilestone(Map<String, dynamic> milestone) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Completed: ${milestone['title']}')),
    );
  }

  void _viewMilestoneDetails(Map<String, dynamic> milestone) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(milestone['title'] as String),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(milestone['description'] as String),
            if (milestone['actionItems'] != null) ...[
              const SizedBox(height: 16),
              const Text('Action Items:'),
              const SizedBox(height: 8),
              ...(milestone['actionItems'] as List<String>).map((item) =>
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $item'),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getTimelineMilestones(String timeline) {
    switch (timeline) {
      case 'High School':
        return _getHighSchoolMilestones();
      case 'This Year':
        return _getThisYearMilestones();
      case 'Next Year':
        return _getNextYearMilestones();
      case 'College Prep':
        return _getCollegePrepMilestones();
      default:
        return [];
    }
  }

  List<Map<String, dynamic>> _getHighSchoolMilestones() {
    return [
      {
        'title': 'Maintain Strong GPA',
        'description': 'Keep GPA above 3.5 for competitive college admissions',
        'timeframe': 'Ongoing',
        'importance': 'Critical',
        'completed': false,
        'inProgress': true,
        'actionItems': [
          'Complete all assignments on time',
          'Attend office hours when needed',
          'Form study groups for difficult subjects',
        ],
      },
      {
        'title': 'Take Standardized Tests',
        'description': 'Complete SAT/ACT for college applications',
        'timeframe': 'Junior/Senior Year',
        'deadline': 'March 2025',
        'importance': 'High',
        'completed': false,
        'inProgress': false,
        'actionItems': [
          'Register for test dates',
          'Complete practice tests',
          'Consider test prep course',
        ],
      },
      {
        'title': 'Build Extracurricular Profile',
        'description': 'Develop leadership roles and community involvement',
        'timeframe': 'Throughout High School',
        'importance': 'High',
        'completed': false,
        'inProgress': true,
        'actionItems': [
          'Join 2-3 meaningful activities',
          'Seek leadership positions',
          'Volunteer regularly in community',
        ],
      },
      {
        'title': 'Research Target Colleges',
        'description': 'Create list of reach, match, and safety schools',
        'timeframe': 'Junior Year',
        'importance': 'Medium',
        'completed': true,
        'actionItems': [
          'Visit college campuses',
          'Attend college fairs',
          'Talk to current students and alumni',
        ],
      },
    ];
  }

  List<Map<String, dynamic>> _getThisYearMilestones() {
    return [
      {
        'title': 'Complete Chemistry Final Project',
        'description': 'Finish lab report and presentation for chemistry class',
        'timeframe': 'This Month',
        'deadline': 'December 15, 2024',
        'importance': 'High',
        'completed': false,
        'inProgress': true,
      },
      {
        'title': 'Submit NHS Application',
        'description': 'Complete National Honor Society application',
        'timeframe': 'This Month',
        'deadline': 'December 20, 2024',
        'importance': 'Medium',
        'completed': true,
      },
      {
        'title': 'Finalize Course Selection',
        'description': 'Choose courses for next semester',
        'timeframe': 'This Month',
        'deadline': 'January 5, 2025',
        'importance': 'Medium',
        'completed': false,
        'inProgress': false,
      },
    ];
  }

  List<Map<String, dynamic>> _getNextYearMilestones() {
    return [
      {
        'title': 'Take SAT/ACT',
        'description': 'Complete standardized testing for college applications',
        'timeframe': 'Spring 2025',
        'deadline': 'June 2025',
        'importance': 'Critical',
        'completed': false,
        'inProgress': false,
      },
      {
        'title': 'College Visits',
        'description': 'Visit target colleges and universities',
        'timeframe': 'Summer 2025',
        'importance': 'High',
        'completed': false,
        'inProgress': false,
      },
    ];
  }

  List<Map<String, dynamic>> _getCollegePrepMilestones() {
    return [
      {
        'title': 'Draft Personal Statement',
        'description': 'Write compelling personal essay for applications',
        'timeframe': 'Summer before Senior Year',
        'importance': 'Critical',
        'completed': false,
        'inProgress': false,
      },
      {
        'title': 'Request Letters of Recommendation',
        'description': 'Ask teachers and counselors for recommendation letters',
        'timeframe': 'Spring of Junior Year',
        'importance': 'Critical',
        'completed': false,
        'inProgress': false,
      },
      {
        'title': 'Complete FAFSA',
        'description': 'Submit financial aid applications',
        'timeframe': 'Senior Year Fall',
        'importance': 'High',
        'completed': false,
        'inProgress': false,
      },
    ];
  }
}
