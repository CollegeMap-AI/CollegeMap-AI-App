import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/dashboard_card.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/route_names.dart';

class ClassesScreen extends ConsumerStatefulWidget {
  const ClassesScreen({super.key});

  @override
  ConsumerState<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends ConsumerState<ClassesScreen> {
  int _selectedSemester = 0;
  final List<String> _semesters = ['Fall 2024', 'Spring 2025', 'Fall 2025'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Classes'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddClassDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Semester selector
            _buildSemesterSelector(),
            const SizedBox(height: 24),
            
            // Quick stats
            _buildQuickStats(),
            const SizedBox(height: 24),
            
            // Current classes
            _buildCurrentClasses(),
            const SizedBox(height: 24),
            
            // Study plans section
            _buildStudyPlansSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildSemesterSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Semester',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _semesters.asMap().entries.map((entry) {
                final index = entry.key;
                final semester = entry.value;
                final isSelected = _selectedSemester == index;
                
                return FilterChip(
                  label: Text(semester),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedSemester = index;
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: DashboardCard(
            title: 'GPA',
            value: '3.7',
            subtitle: 'current semester',
            icon: Icons.grade,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DashboardCard(
            title: 'Credits',
            value: '18',
            subtitle: 'enrolled',
            icon: Icons.credit_score,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentClasses() {
    final classes = _getMockClasses();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current Classes',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        ...classes.map((classInfo) => _buildClassCard(classInfo)),
      ],
    );
  }

  Widget _buildClassCard(Map<String, dynamic> classInfo) {
    final grade = classInfo['grade'] as String;
    final gradeColor = _getGradeColor(grade);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openClassDetail(classInfo),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          classInfo['name'] as String,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          classInfo['teacher'] as String,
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
                              classInfo['schedule'] as String,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: gradeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      grade,
                      style: TextStyle(
                        color: gradeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Progress indicator
              LinearProgressIndicator(
                value: (classInfo['progress'] as double) / 100,
                backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(gradeColor),
              ),
              
              const SizedBox(height: 8),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress: ${classInfo['progress']}%',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'Next: ${classInfo['nextAssignment']}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudyPlansSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Study Plans',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: _createStudyPlan,
              icon: const Icon(Icons.add),
              label: const Text('Create Plan'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        ..._getMockStudyPlans().map((plan) => _buildStudyPlanCard(plan)),
      ],
    );
  }

  Widget _buildStudyPlanCard(Map<String, dynamic> plan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openStudyPlan(plan),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.menu_book,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan['title'] as String,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          plan['subject'] as String,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${plan['progress']}%',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (plan['progress'] as int) / 100,
                backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
              const SizedBox(height: 8),
              Text(
                'Due: ${plan['dueDate']}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A':
      case 'A+':
      case 'A-':
        return Colors.green.shade600;
      case 'B+':
      case 'B':
      case 'B-':
        return Colors.blue.shade600;
      case 'C+':
      case 'C':
      case 'C-':
        return Colors.orange.shade600;
      default:
        return Colors.red.shade600;
    }
  }

  void _showAddClassDialog() {
    final nameController = TextEditingController();
    final teacherController = TextEditingController();
    final firstTestController = TextEditingController();
    final firstScoreController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Class'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Class Name',
                hintText: 'e.g., AP Chemistry',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: teacherController,
              decoration: const InputDecoration(
                labelText: 'Teacher',
                hintText: 'e.g., Mrs. Johnson',
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Optional: First Test Score',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: firstTestController,
              decoration: const InputDecoration(
                labelText: 'Test Title',
                hintText: 'e.g., Unit 1 Test',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: firstScoreController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Score (%)',
                hintText: 'e.g., 95',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newClass = {
                'id': nameController.text.trim().isEmpty ? 'class' : nameController.text.trim(),
                'name': nameController.text.trim().isEmpty ? 'New Class' : nameController.text.trim(),
                'teacher': teacherController.text.trim().isEmpty ? 'Teacher' : teacherController.text.trim(),
                'schedule': 'TBD',
                'grade': 'A',
                'progress': 0.0,
                'nextAssignment': 'TBD',
              };
              final testTitle = firstTestController.text.trim();
              final testScore = int.tryParse(firstScoreController.text.trim());
              if (testTitle.isNotEmpty && testScore != null) {
                newClass['tests'] = [
                  {'title': testTitle, 'score': testScore, 'date': 'TBD'}
                ];
              }
              Navigator.of(context).pop();
              _openClassDetail(newClass);
            },
            child: const Text('Add Class'),
          ),
        ],
      ),
    );
  }

  void _openClassDetail(Map<String, dynamic> classInfo) {
    final id = (classInfo['id'] as String?) ?? classInfo['name'] as String;
    context.pushNamed(
      RouteNames.classDetail,
      pathParameters: {'id': id},
      extra: classInfo,
    );
  }

  void _createStudyPlan() {
    _showCreatePlanDialog();
  }

  void _openStudyPlan(Map<String, dynamic> plan) {
    final id = (plan['id'] as String?) ?? (plan['subject'] as String? ?? 'plan');
    context.pushNamed(
      RouteNames.studyPlan,
      pathParameters: {'id': id},
      extra: plan,
    );
  }

  void _showCreatePlanDialog() {
    final classController = TextEditingController();
    final unitsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Study Plan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: classController,
              decoration: const InputDecoration(
                labelText: 'Class',
                hintText: 'e.g., AP Chemistry',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: unitsController,
              decoration: const InputDecoration(
                labelText: 'Units (comma separated)',
                hintText: 'e.g., Stoichiometry, Thermochemistry, Kinetics',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final subject = classController.text.trim();
              final units = unitsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
              final plan = {
                'id': subject.isEmpty ? 'plan' : subject,
                'title': subject.isEmpty ? 'Custom Plan' : '$subject Plan',
                'subject': subject.isEmpty ? 'Subject' : subject,
                'units': units,
                'progress': 0,
                'dueDate': 'TBD',
              };
              Navigator.of(context).pop();
              _openStudyPlan(plan);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getMockClasses() {
    return [
      {
        'name': 'AP Chemistry',
        'teacher': 'Mrs. Johnson',
        'schedule': 'MWF 9:00-10:00 AM',
        'grade': 'A-',
        'progress': 78.0,
        'nextAssignment': 'Lab Report',
      },
      {
        'name': 'AP Calculus BC',
        'teacher': 'Mr. Davis',
        'schedule': 'TTh 10:30-11:30 AM',
        'grade': 'B+',
        'progress': 85.0,
        'nextAssignment': 'Unit Test',
      },
      {
        'name': 'US History',
        'teacher': 'Ms. Williams',
        'schedule': 'MWF 1:00-2:00 PM',
        'grade': 'A',
        'progress': 92.0,
        'nextAssignment': 'Essay',
      },
      {
        'name': 'English Literature',
        'teacher': 'Mrs. Brown',
        'schedule': 'TTh 2:30-3:30 PM',
        'grade': 'B',
        'progress': 71.0,
        'nextAssignment': 'Book Analysis',
      },
    ];
  }

  List<Map<String, dynamic>> _getMockStudyPlans() {
    return [
      {
        'title': 'Chemistry Exam Prep',
        'subject': 'AP Chemistry',
        'progress': 65,
        'dueDate': 'Nov 15, 2024',
      },
      {
        'title': 'Calculus Integration Practice',
        'subject': 'AP Calculus BC',
        'progress': 40,
        'dueDate': 'Nov 20, 2024',
      },
    ];
  }
}
