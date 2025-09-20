import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/openai_service.dart';

class ClassDetailScreen extends ConsumerStatefulWidget {
  final String classId;
  final Map<String, dynamic> classInfo;

  const ClassDetailScreen({
    super.key,
    required this.classId,
    required this.classInfo,
  });

  @override
  ConsumerState<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends ConsumerState<ClassDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final classInfo = widget.classInfo;
    final tests = List<Map<String, dynamic>>.from(classInfo['tests'] ?? _sampleTests(classInfo['name']));
    final quizzes = List<Map<String, dynamic>>.from(classInfo['quizzes'] ?? _sampleQuizzes(classInfo['name']));
    final homework = List<Map<String, dynamic>>.from(classInfo['homework'] ?? _sampleHomework(classInfo['name']));

    return Scaffold(
      appBar: AppBar(
        title: Text(classInfo['name'] as String? ?? 'Class Details'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tests'),
            Tab(text: 'Quizzes'),
            Tab(text: 'Homework'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAssessmentList(context, tests, emptyText: 'No tests yet'),
          _buildAssessmentList(context, quizzes, emptyText: 'No quizzes yet'),
          _buildAssessmentList(context, homework, emptyText: 'No homework yet', showScore: false),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTestDialog(context),
        icon: const Icon(Icons.add_chart),
        label: const Text('Add Test Score'),
      ),
    );
  }

  Widget _buildAssessmentList(BuildContext context, List<Map<String, dynamic>> items, {required String emptyText, bool showScore = true}) {
    if (items.isEmpty) {
      return Center(child: Text(emptyText));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final item = items[index];
        final score = item['score'] as int?;
        final needsImprovement = score != null && score < 80;
        
        return Card(
          child: ListTile(
            title: Text(item['title']?.toString() ?? 'Untitled'),
            subtitle: Text(item['date']?.toString() ?? ''),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showScore && score != null) ...[
                  Chip(
                    label: Text('$score%'),
                    backgroundColor: score >= 90 
                        ? Colors.green.withOpacity(0.2)
                        : score >= 80 
                            ? Colors.blue.withOpacity(0.2)
                            : Colors.orange.withOpacity(0.2),
                  ),
                  if (needsImprovement) ...[
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _showFixItDialog(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                      ),
                      child: const Text('Fix It', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: items.length,
    );
  }

  void _showAddTestDialog(BuildContext context) {
    final titleController = TextEditingController();
    final scoreController = TextEditingController();
    final dateController = TextEditingController(text: _todayString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Test Score'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Test Title',
                hintText: 'e.g., Unit 3 Exam',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: scoreController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Score (%)',
                hintText: 'e.g., 92',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: 'Date',
                hintText: 'e.g., Nov 12, 2024',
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
              final tests = List<Map<String, dynamic>>.from(widget.classInfo['tests'] ?? []);
              tests.add({
                'title': titleController.text.trim().isEmpty ? 'Test' : titleController.text.trim(),
                'score': int.tryParse(scoreController.text.trim()) ?? 0,
                'date': dateController.text.trim(),
              });
              setState(() {
                widget.classInfo['tests'] = tests;
              });
              Navigator.of(context).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showFixItDialog(Map<String, dynamic> testItem) {
    final targetController = TextEditingController(text: '90');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Improve ${testItem['title']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Score: ${testItem['score']}%'),
            const SizedBox(height: 16),
            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Target Score (%)',
                hintText: 'e.g., 90',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'ChatGPT will provide specific study tactics to help you improve.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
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
              final targetScore = int.tryParse(targetController.text.trim()) ?? 90;
              Navigator.of(context).pop();
              _generateStudyTactics(testItem, targetScore);
            },
            child: const Text('Get Study Tactics'),
          ),
        ],
      ),
    );
  }

  void _generateStudyTactics(Map<String, dynamic> testItem, int targetScore) async {
    final openai = ref.read(openAIServiceProvider);
    final className = widget.classInfo['name'] as String? ?? 'Class';
    final testTopic = testItem['title'] as String? ?? 'Test';
    final currentScore = testItem['score'] as int? ?? 0;

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('ChatGPT is generating study tactics...'),
          ],
        ),
      ),
    );

    try {
      final tactics = await openai.generateStudyTactics(
        className: className,
        testTopic: testTopic,
        currentScore: currentScore,
        targetScore: targetScore,
      );

      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog

      // Show tactics dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Study Tactics for $testTopic'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Goal: Improve from $currentScore% to $targetScore%',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Text(tactics),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating tactics: $e')),
      );
    }
  }

  String _todayString() {
    final now = DateTime.now();
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  List<Map<String, dynamic>> _sampleTests(String name) {
    return [
      {'title': 'Unit 1 Test', 'score': 88, 'date': 'Sep 20, 2024'},
      {'title': 'Unit 2 Test', 'score': 75, 'date': 'Oct 10, 2024'}, // Below 80 - shows Fix It
      {'title': 'Unit 3 Test', 'score': 92, 'date': 'Oct 25, 2024'},
    ];
  }

  List<Map<String, dynamic>> _sampleQuizzes(String name) {
    return [
      {'title': 'Quiz 1', 'score': 93, 'date': 'Sep 10, 2024'},
      {'title': 'Quiz 2', 'score': 72, 'date': 'Sep 30, 2024'}, // Below 80 - shows Fix It
      {'title': 'Quiz 3', 'score': 85, 'date': 'Oct 15, 2024'},
    ];
  }

  List<Map<String, dynamic>> _sampleHomework(String name) {
    return [
      {'title': 'Homework 1', 'date': 'Sep 05, 2024'},
      {'title': 'Homework 2', 'date': 'Sep 15, 2024'},
      {'title': 'Lab Report', 'date': 'Oct 05, 2024'},
    ];
  }
}


