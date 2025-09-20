import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/openai_service.dart';

class StudyPlanDetailScreen extends ConsumerStatefulWidget {
  final String planId;
  final Map<String, dynamic> plan;

  const StudyPlanDetailScreen({
    super.key,
    required this.planId,
    required this.plan,
  });

  @override
  ConsumerState<StudyPlanDetailScreen> createState() => _StudyPlanDetailScreenState();
}

class _StudyPlanDetailScreenState extends ConsumerState<StudyPlanDetailScreen> {
  String? _generatedPlan;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Auto-generate on open
    Future.microtask(() async {
      setState(() => _loading = true);
      await _regenerateWithAI();
    });
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    return Scaffold(
      appBar: AppBar(
        title: Text(plan['title'] as String? ?? 'Study Plan'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _regenerateWithAI,
            icon: const Icon(Icons.refresh),
            tooltip: 'Regenerate with AI',
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.menu_book),
                        const SizedBox(width: 8),
                        Text(plan['subject']?.toString() ?? ''),
                        const Spacer(),
                        Text('Due: ${plan['dueDate'] ?? ''}')
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_generatedPlan == null) ...[
                      Text(
                        'Sample Plan',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(_buildSampleMarkdown(plan['subject']?.toString() ?? 'Subject')),
                    ] else ...[
                      Text(
                        'AI-Generated Plan',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(_generatedPlan!),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _regenerateWithAI() async {
    if (mounted && !_loading) setState(() => _loading = true);
    final openai = ref.read(openAIServiceProvider);
    // Provide some sample units for demo
    final units = (widget.plan['units'] as List<dynamic>? ?? ['Unit 1', 'Unit 2', 'Unit 3']).map((e) => e.toString()).toList();
    final subject = widget.plan['subject']?.toString() ?? 'Subject';
    final text = await openai.generateStudyPlan(className: subject, units: units);
    if (!mounted) return;
    setState(() {
      _generatedPlan = text;
      _loading = false;
    });
  }

  String _buildSampleMarkdown(String subject) {
    return [
      '# $subject Study Plan',
      '',
      '## Week 1',
      '- Day 1: Review Unit 1 notes, make flashcards',
      '- Day 2: Practice problems (30 mins), summary sheet (15 mins)',
      '- Day 3: Quiz yourself, identify weak topics',
      '',
      '## Week 2',
      '- Day 1: Review Unit 2 concepts, watch 1 video',
      '- Day 2: Mixed practice set, focus on weak areas',
      '- Day 3: Mini-mock test, reflect and adjust'
    ].join('\n');
  }
}


