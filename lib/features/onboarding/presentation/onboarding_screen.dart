import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/user_service.dart';
import '../../../core/services/gemini_service.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/widgets/university_search_field.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> 
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Form controllers
  final _nameController = TextEditingController();
  final _schoolController = TextEditingController();
  
  // Services
  final _geminiService = GeminiService();
  
  // State variables
  List<String> _targetSchools = [];
  Map<String, dynamic>? _schoolInfo;
  bool _isLoadingSchool = false;
  String? _schoolErrorMessage;
  String _selectedMajor = '';
  String _selectedGrade = '';
  
  // Grade options
  final List<String> _gradeOptions = [
    '9th Grade (Freshman)',
    '10th Grade (Sophomore)', 
    '11th Grade (Junior)',
    '12th Grade (Senior)',
  ];
  
  // Major options
  final List<String> _majorOptions = [
    'Computer Science',
    'Engineering',
    'Business',
    'Medicine/Pre-Med',
    'Biology',
    'Psychology',
    'Economics',
    'English/Literature',
    'History',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Political Science',
    'Art/Fine Arts',
    'Communications',
    'Education',
    'Environmental Science',
    'Philosophy',
    'Sociology',
    'Other',
  ];
  
  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    print('OnboardingScreen: initState called');
    _setupAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _schoolController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.05),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with progress
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Progress indicator
                    Row(
                      children: [
                        for (int i = 0; i < 5; i++)
                          Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(right: i < 4 ? 8 : 0),
                              decoration: BoxDecoration(
                                color: i <= _currentPage
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Title and subtitle
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          Text(
                            _getPageTitle(),
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getPageSubtitle(),
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Page content
              Expanded(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (page) {
                        setState(() {
                          _currentPage = page;
                        });
                        _animatePageChange();
                      },
                      children: [
                        _buildNamePage(),
                        _buildSchoolPage(),
                        _buildGradePage(), // New grade selection page
                        _buildMajorPage(), // Major selection page
                        _buildTargetSchoolsPage(),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      OutlinedButton(
                        onPressed: _previousPage,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back, size: 18),
                            const SizedBox(width: 8),
                            const Text('Back'),
                          ],
                        ),
                      ),
                    
                    const Spacer(),
                    
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: ElevatedButton(
                        onPressed: _canContinue() ? _nextPage : null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          elevation: _canContinue() ? 8 : 0,
                          shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _currentPage == 4 ? 'Finish' : 'Continue',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              _currentPage == 4 ? Icons.check : Icons.arrow_forward,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _animatePageChange() {
    _fadeController.reset();
    _slideController.reset();
    _fadeController.forward();
    _slideController.forward();
  }

  Widget _buildNamePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),
          
          // Name input with animation
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 600),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.9 + (0.1 * value),
                child: Opacity(
                  opacity: value,
                  child: TextFormField(
                    controller: _nameController,
                    style: Theme.of(context).textTheme.headlineSmall,
                    decoration: InputDecoration(
                      hintText: 'Enter your full name',
                      prefixIcon: const Icon(Icons.person_outline, size: 28),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      contentPadding: const EdgeInsets.all(20),
                    ),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) => setState(() {}),
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // Helpful tip
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'We\'ll use your name to personalize your experience throughout the app.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchoolPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),
          
          // School input
          TextFormField(
            controller: _schoolController,
            style: Theme.of(context).textTheme.titleLarge,
            decoration: InputDecoration(
              hintText: 'Enter your school name',
              prefixIcon: const Icon(Icons.school_outlined, size: 28),
              suffixIcon: _isLoadingSchool
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _schoolInfo != null
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              contentPadding: const EdgeInsets.all(20),
            ),
            onChanged: _onSchoolNameChanged,
          ),
          
          const SizedBox(height: 24),
          
          // School info card
          if (_schoolInfo != null) _buildSchoolInfoCard(),
          
          if (_schoolErrorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _schoolErrorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSchoolInfoCard() {
    final schoolInfo = _schoolInfo!;
    final isValid = schoolInfo['isValid'] as bool? ?? false;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isValid 
            ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
            : Theme.of(context).colorScheme.errorContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isValid 
              ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
              : Theme.of(context).colorScheme.error.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isValid ? Icons.verified : Icons.warning_amber,
                color: isValid 
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 8),
              Text(
                isValid ? 'School Found!' : 'School Not Recognized',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isValid 
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ),
          
          if (isValid) ...[
            const SizedBox(height: 12),
            Text(
              schoolInfo['name'] ?? 'Unknown School',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            if (schoolInfo['location'] != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${schoolInfo['location']['city']}, ${schoolInfo['location']['state']}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ],
            if (schoolInfo['description'] != null) ...[
              const SizedBox(height: 8),
              Text(
                schoolInfo['description'],
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ],
      ),
    );
  }

      Widget _buildGradePage() {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Grade selection grid
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 6,
                  ),
                  itemCount: _gradeOptions.length,
                  itemBuilder: (context, index) {
                    final grade = _gradeOptions[index];
                    final isSelected = _selectedGrade == grade;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedGrade = grade;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                            width: isSelected ? 2 : 1,
                          ),
                          color: isSelected
                              ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
                              : Theme.of(context).colorScheme.surface,
                        ),
                        child: Center(
                          child: Text(
                            grade,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Helpful tip
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Theme.of(context).colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your grade level helps us provide age-appropriate recommendations and opportunities.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      Widget _buildMajorPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),
          
          // Major selection grid
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3.5,
              ),
              itemCount: _majorOptions.length,
              itemBuilder: (context, index) {
                final major = _majorOptions[index];
                final isSelected = _selectedMajor == major;
                
                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedMajor = major;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected 
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                        width: isSelected ? 2 : 1,
                      ),
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
                          : Theme.of(context).colorScheme.surface,
                    ),
                    child: Center(
                      child: Text(
                        major,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected 
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Helpful tip
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your major helps us recommend the most relevant extracurricular activities and opportunities.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetSchoolsPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          
          // University search
          UniversitySearchField(
            onUniversitySelected: _addTargetSchool,
            hintText: 'Search for universities...',
          ),
          
          const SizedBox(height: 24),
          
          // Selected schools
          Expanded(
            child: _targetSchools.isNotEmpty ? Column(
              children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Selected Schools (${_targetSchools.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            Expanded(
              child: ListView.builder(
                itemCount: _targetSchools.length,
                itemBuilder: (context, index) {
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300 + (index * 100)),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Text(
                            _targetSchools[index][0].toUpperCase(),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          _targetSchools[index],
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => _removeTargetSchool(index),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
              ],
            ) : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  'No schools selected yet',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Search and add universities you\'re interested in applying to.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Event handlers
  void _onSchoolNameChanged(String value) {
    if (value.length >= 3) {
      _debouncedSchoolSearch(value);
    } else {
      setState(() {
        _schoolInfo = null;
        _schoolErrorMessage = null;
      });
    }
  }

  Timer? _debounceTimer;
  void _debouncedSchoolSearch(String schoolName) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      _searchSchool(schoolName);
    });
  }

  Future<void> _searchSchool(String schoolName) async {
    if (!mounted) return;
    
    setState(() {
      _isLoadingSchool = true;
      _schoolErrorMessage = null;
    });

    try {
      final schoolInfo = await _geminiService.getSchoolInfo(schoolName);
      
      if (mounted) {
        setState(() {
          _schoolInfo = schoolInfo;
          _isLoadingSchool = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _schoolErrorMessage = 'Failed to get school information. Please try again.';
          _isLoadingSchool = false;
          _schoolInfo = null;
        });
      }
    }
  }

  void _addTargetSchool(Map<String, dynamic> university) {
    final name = university['name'] as String;
    if (!_targetSchools.contains(name)) {
      setState(() {
        _targetSchools.add(name);
      });
    }
  }

  void _removeTargetSchool(int index) {
    setState(() {
      _targetSchools.removeAt(index);
    });
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextPage() {
    if (_canContinue()) {
      if (_currentPage < 4) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      } else {
        _completeOnboarding();
      }
    }
  }

  bool _canContinue() {
    switch (_currentPage) {
      case 0: // Name
        return _nameController.text.trim().isNotEmpty;
      case 1: // School
        return _schoolController.text.trim().isNotEmpty;
      case 2: // Grade
        return _selectedGrade.isNotEmpty;
      case 3: // Major
        return _selectedMajor.isNotEmpty;
      case 4: // Target schools
        return _targetSchools.isNotEmpty;
      default:
        return false;
    }
  }

  String _getPageTitle() {
    switch (_currentPage) {
      case 0:
        return 'What\'s your name?';
      case 1:
        return 'Tell us about your school';
      case 2:
        return 'What grade are you in?';
      case 3:
        return 'What do you want to major in?';
      case 4:
        return 'Your Target Schools';
      default:
        return 'Setup';
    }
  }

  String _getPageSubtitle() {
    switch (_currentPage) {
      case 0:
        return 'Let\'s personalize your college journey';
      case 1:
        return 'We\'ll analyze your school with Gemini AI to provide personalized recommendations';
      case 2:
        return 'Your grade level helps us provide age-appropriate recommendations';
      case 3:
        return 'This helps us recommend relevant extracurricular activities';
      case 4:
        return 'Which universities are you interested in applying to?';
      default:
        return '';
    }
  }

  void _completeOnboarding() {
    // Save user data using UserService
    final userService = ref.read(userServiceProvider.notifier);
    userService.updateName(_nameController.text.trim());
    userService.updateCurrentSchool(_schoolController.text.trim(), schoolInfo: _schoolInfo);
    userService.updateGrade(_selectedGrade); // Save selected grade
    userService.updateMajor(_selectedMajor);
    
    // Add target schools
    for (String school in _targetSchools) {
      userService.addTargetSchool(school);
    }
    
    // Save to Supabase if user is authenticated
    if (SupabaseService.client.auth.currentUser != null) {
      _saveToSupabase();
    }
    
    // Navigate to dashboard
    context.go(RouteNames.dashboard);
  }
  
  Future<void> _saveToSupabase() async {
    try {
      final supabaseService = SupabaseService();
      final user = SupabaseService.client.auth.currentUser!;
      
      await supabaseService.createUserProfile(
        userId: user.id,
        name: _nameController.text.trim(),
        email: user.email ?? '',
        currentSchool: _schoolController.text.trim(),
        major: _selectedMajor,
        grade: _convertGradeToNumber(_selectedGrade),
        targetSchools: _targetSchools,
      );
    } catch (e) {
      // Handle error silently for now
      print('Error saving to Supabase: $e');
    }
  }

  int _convertGradeToNumber(String grade) {
    switch (grade) {
      case '9th Grade (Freshman)':
        return 9;
      case '10th Grade (Sophomore)':
        return 10;
      case '11th Grade (Junior)':
        return 11;
      case '12th Grade (Senior)':
        return 12;
      default:
        return 9; // Default to 9th grade
    }
  }
}