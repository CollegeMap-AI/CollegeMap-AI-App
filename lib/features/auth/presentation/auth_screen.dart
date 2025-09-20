import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/router/route_names.dart';
import '../../../core/services/user_service.dart';
import '../../../core/services/supabase_service.dart';

class AuthScreen extends ConsumerStatefulWidget {
  final String? mode;
  
  const AuthScreen({super.key, this.mode});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _supabaseService = SupabaseService();
  late bool _isSignUp;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Set mode based on parameter, default to signup
    _isSignUp = widget.mode != 'login';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(_isSignUp ? 'Create Account' : 'Sign In'),
        ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              
                // Welcome text
                Text(
                  _isSignUp ? 'Join CollegeMap AI' : 'Welcome Back',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  _isSignUp 
                      ? 'Create your account to start your personalized college journey'
                      : 'Sign in to continue your college prep journey',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              const SizedBox(height: 32),
              
              // Email field
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'Enter your email address',
                ),
              ),
              const SizedBox(height: 16),
              
              // Password field
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  hintText: 'Enter your password',
                ),
              ),
              const SizedBox(height: 16),
              
              
              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(_isSignUp ? 'Create Account' : 'Sign In'),
                ),
              ),
              const SizedBox(height: 16),
              
              // Toggle sign up/in
                // Mode toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isSignUp ? 'Already have an account?' : 'Don\'t have an account?',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isSignUp = !_isSignUp;
                        });
                      },
                      child: Text(_isSignUp ? 'Sign In' : 'Sign Up'),
                    ),
                  ],
                ),
              
              const SizedBox(height: 32),
              
              // Privacy notice
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'By continuing, you agree to our Terms of Service and Privacy Policy',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      late final AuthResponse response;
      
      if (_isSignUp) {
        // Sign up with Supabase
        response = await _supabaseService.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        // Sign in with Supabase
        response = await _supabaseService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      }

      if (mounted && response.user != null) {
        // Save email to user service
        final userService = ref.read(userServiceProvider.notifier);
        userService.updateEmail(_emailController.text.trim());

        setState(() {
          _isLoading = false;
        });

        if (_isSignUp) {
          // For new users, go to onboarding
          print('New user created - navigating to onboarding: ${RouteNames.onboarding}');
          context.go(RouteNames.onboarding);
        } else {
          // For existing users, load their profile and go to dashboard
          try {
            final profile = await _supabaseService.getUserProfile(response.user!.id);
            if (profile != null && mounted) {
              // Load user data from Supabase
              userService.updateName(profile['name'] ?? '');
              userService.updateCurrentSchool(profile['current_school'] ?? '');
              userService.updateMajor(profile['major'] ?? '');
              
              context.go(RouteNames.dashboard);
            } else {
              // Profile doesn't exist, go to onboarding
              context.go(RouteNames.onboarding);
            }
          } catch (e) {
            // If profile loading fails, go to onboarding
            context.go(RouteNames.onboarding);
          }
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        String errorMessage = 'Authentication failed';
        if (error.toString().contains('Invalid login credentials')) {
          errorMessage = 'Invalid email or password';
        } else if (error.toString().contains('User already registered')) {
          errorMessage = 'An account with this email already exists';
        } else if (error.toString().contains('Password should be at least 6 characters')) {
          errorMessage = 'Password should be at least 6 characters';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    }
  }
}
