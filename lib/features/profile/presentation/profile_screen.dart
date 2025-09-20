import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/services/user_service.dart';
import '../../../core/services/gemini_service.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/router/route_names.dart';
import '../../../shared/widgets/university_search_field.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _gradeController = TextEditingController();
  final _gpaController = TextEditingController();
  final _geminiService = GeminiService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  void _loadUserData() {
    final userData = ref.read(userServiceProvider);
    _nameController.text = userData.name;
    _emailController.text = userData.email;
    _gradeController.text = userData.grade;
    _gpaController.text = userData.gpa.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _gradeController.dispose();
    _gpaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile header
            _buildProfileHeader(),
            const SizedBox(height: 24),
            
            // Basic info section
            _buildBasicInfoSection(),
            const SizedBox(height: 24),
            
            // Academic info section
            _buildAcademicInfoSection(),
            const SizedBox(height: 24),
            
            // Target schools section
            _buildTargetSchoolsSection(),
            const SizedBox(height: 24),
            
            // Interests section
            _buildInterestsSection(),
            const SizedBox(height: 24),
            
            // Stats section
            _buildStatsSection(),
            const SizedBox(height: 24),
            
            // Quick actions
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final userData = ref.watch(userServiceProvider);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            // Profile picture
            CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                userData.initials,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Basic info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userData.name.isNotEmpty ? userData.name : 'User Name',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${userData.grade.isNotEmpty ? userData.grade : "Grade"} • ${userData.currentSchool.isNotEmpty ? userData.currentSchool : "School"}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.grade,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'GPA: ${userData.gpa.toStringAsFixed(1)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Edit button
            IconButton(
              onPressed: _editProfile,
              icon: const Icon(Icons.edit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    final userData = ref.watch(userServiceProvider);
    
    return _buildSection(
      title: 'Basic Information',
      child: Column(
        children: [
          _buildInfoRow('Name', userData.name.isNotEmpty ? userData.name : 'Not set'),
          _buildInfoRow('Email', userData.email.isNotEmpty ? userData.email : 'Not set'),
          _buildInfoRow('School', userData.currentSchool.isNotEmpty ? userData.currentSchool : 'Not set'),
          _buildInfoRow('Grade', userData.grade.isNotEmpty ? userData.grade : 'Not set'),
          _buildInfoRow('Location', userData.location.isNotEmpty ? userData.location : 'Not set'),
        ],
      ),
    );
  }

  Widget _buildAcademicInfoSection() {
    final userData = ref.watch(userServiceProvider);
    
    return _buildSection(
      title: 'Academic Information',
      child: Column(
        children: [
          _buildInfoRow('Current GPA', userData.gpa > 0 ? userData.gpa.toStringAsFixed(1) : 'Not set'),
          _buildInfoRow('Class Rank', 'Top 25%'), // TODO: Make dynamic
          _buildInfoRow('SAT Score', 'Not taken yet'), // TODO: Add to user data
          _buildInfoRow('AP Courses', '4 completed, 3 in progress'), // TODO: Add to user data
          _buildInfoRow('Graduation Year', '2026'), // TODO: Calculate from grade
        ],
      ),
    );
  }

  Widget _buildTargetSchoolsSection() {
    final userData = ref.watch(userServiceProvider);
    final targetSchools = userData.targetSchools;

    return _buildSection(
      title: 'Target Schools',
      trailing: TextButton.icon(
        onPressed: _editTargetSchools,
        icon: const Icon(Icons.edit, size: 18),
        label: const Text('Edit'),
      ),
      child: Column(
        children: [
          ...targetSchools.map((school) => _buildTargetSchoolItem(school)),
          if (targetSchools.length < 5)
            ListTile(
              leading: Icon(
                Icons.add_circle_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                'Add Target School',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              onTap: _addTargetSchool,
            ),
        ],
      ),
    );
  }

  Widget _buildTargetSchoolItem(String schoolName) {
    final userData = ref.watch(userServiceProvider);
    final hasAnalysis = userData.targetSchoolsAnalysis.containsKey(schoolName);
    
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.school,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      title: Text(schoolName),
      subtitle: Text(hasAnalysis ? 'Tap to view analysis' : 'Tap to analyze with AI'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasAnalysis)
            Icon(
              Icons.check_circle,
              color: Colors.green.shade600,
              size: 20,
            ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: () => _removeTargetSchool(schoolName),
          ),
        ],
      ),
      onTap: () => _viewSchoolAnalysis(schoolName),
    );
  }

  Widget _buildInterestsSection() {
    final userData = ref.watch(userServiceProvider);
    final interests = userData.interests;

    return _buildSection(
      title: 'Interests & Goals',
      trailing: TextButton.icon(
        onPressed: _editInterests,
        icon: const Icon(Icons.edit, size: 18),
        label: const Text('Edit'),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: interests.map((interest) => Chip(
          label: Text(interest),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        )).toList(),
      ),
    );
  }

  Widget _buildStatsSection() {
    return _buildSection(
      title: 'Your Progress',
      child: Column(
        children: [
          _buildStatRow('Completed Assignments', '47/52', 0.9),
          const SizedBox(height: 12),
          _buildStatRow('Study Plans Active', '3', null),
          const SizedBox(height: 12),
          _buildStatRow('EC Activities', '5', null),
          const SizedBox(height: 12),
          _buildStatRow('College Readiness', '68%', 0.68),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, double? progress) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (progress != null) ...[
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return _buildSection(
      title: 'Quick Actions',
      child: Column(
        children: [
          _buildActionTile(
            Icons.school,
            'View Transcript',
            'See your complete academic record',
            () => _viewTranscript(),
          ),
          _buildActionTile(
            Icons.analytics,
            'College Match Analysis',
            'Get AI-powered college recommendations',
            () => _runCollegeMatch(),
          ),
          _buildActionTile(
            Icons.share,
            'Export Profile',
            'Share your profile with counselors',
            () => _exportProfile(),
          ),
          _buildActionTile(
            Icons.backup,
            'Backup Data',
            'Save your progress to cloud',
            () => _backupData(),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _editProfile() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _gradeController,
                decoration: const InputDecoration(labelText: 'Grade'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _gpaController,
                decoration: const InputDecoration(labelText: 'GPA'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editTargetSchools() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Target Schools'),
        content: const SizedBox(
          width: double.maxFinite,
          child: UniversitySearchField(
            labelText: 'Add University',
            hintText: 'Search for universities...',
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
  }

  void _addTargetSchool() {
    _editTargetSchools();
  }

  void _removeTargetSchool(String schoolName) {
    ref.read(userServiceProvider.notifier).removeTargetSchool(schoolName);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed $schoolName from target schools')),
    );
  }

  void _viewSchoolAnalysis(String schoolName) async {
    final userData = ref.read(userServiceProvider);
    final existingAnalysis = userData.targetSchoolsAnalysis[schoolName];
    
    if (existingAnalysis != null) {
      _showAnalysisDialog(schoolName, existingAnalysis);
    } else {
      // Generate new analysis
      _generateSchoolAnalysis(schoolName);
    }
  }

  void _generateSchoolAnalysis(String schoolName) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Analyzing school requirements...'),
          ],
        ),
      ),
    );

    try {
      final analysisText = await _geminiService.analyzeCollegeRequirements(schoolName);
      
      // Parse the analysis (simplified for demo)
      final analysis = {
        'requirements': analysisText,
        'generated_at': DateTime.now().toIso8601String(),
        'admission_tips': [
          'Maintain strong GPA (3.8+)',
          'Excel in standardized tests',
          'Demonstrate leadership',
          'Show passion through ECs',
        ],
      };
      
      // Save analysis
      ref.read(userServiceProvider.notifier).updateTargetSchoolAnalysis(schoolName, analysis);
      
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      
      // Show analysis
      _showAnalysisDialog(schoolName, analysis);
      
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to analyze $schoolName: $e')),
        );
      }
    }
  }

  void _showAnalysisDialog(String schoolName, Map<String, dynamic> analysis) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$schoolName Analysis'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Requirements & Tips:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(analysis['requirements'] ?? 'Analysis not available'),
              
              if (analysis['admission_tips'] != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Key Tips:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ...((analysis['admission_tips'] as List<String>).map((tip) => 
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(child: Text(tip)),
                      ],
                    ),
                  ),
                )),
              ],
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
  }

  void _editInterests() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Interest editing coming soon!')),
    );
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.settings,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Settings options
              _buildSettingsOption(
                icon: Icons.person,
                title: 'Account Settings',
                subtitle: 'Manage your account preferences',
                onTap: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Account settings coming soon!')),
                  );
                },
              ),
              
              const SizedBox(height: 8),
              
              _buildSettingsOption(
                icon: Icons.notifications,
                title: 'Notifications',
                subtitle: 'Configure your notification preferences',
                onTap: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification settings coming soon!')),
                  );
                },
              ),
              
              const SizedBox(height: 8),
              
              _buildSettingsOption(
                icon: Icons.privacy_tip,
                title: 'Privacy & Security',
                subtitle: 'Manage your privacy settings',
                onTap: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Privacy settings coming soon!')),
                  );
                },
              ),
              
              const SizedBox(height: 16),
              
              // Divider
              Divider(color: Theme.of(context).dividerColor),
              
              const SizedBox(height: 16),
              
              // Sign out option
              _buildSettingsOption(
                icon: Icons.logout,
                title: 'Sign Out',
                subtitle: 'Sign out of your account',
                onTap: _handleSignOut,
                isDestructive: true,
              ),
              
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDestructive
                ? Theme.of(context).colorScheme.error.withOpacity(0.3)
                : Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isDestructive
                          ? Theme.of(context).colorScheme.error
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSignOut() async {
    Navigator.of(context).pop(); // Close settings sheet

    // Show confirmation dialog
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (shouldSignOut == true) {
      try {
        // Sign out from Supabase
        await SupabaseService.client.auth.signOut();
        
        // Clear user data
        ref.read(userServiceProvider.notifier).clearUserData();
        
        if (mounted) {
          // Navigate to welcome screen
          context.go(RouteNames.welcome);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Successfully signed out')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error signing out: $e')),
          );
        }
      }
    }
  }

  void _viewTranscript() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transcript view coming soon!')),
    );
  }

  void _runCollegeMatch() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('College match analysis coming soon!')),
    );
  }

  void _exportProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile export coming soon!')),
    );
  }

  void _backupData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data backup coming soon!')),
    );
  }
}
