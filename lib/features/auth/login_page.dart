import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monitor/features/auth/user.dart';
import 'package:monitor/features/auth/unified_auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isEmailLoginExpanded = false;
  bool _isNavigating = false; // Add this to prevent multiple navigations

  @override
  void initState() {
    super.initState();
    
    // Check if user is already authenticated when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialAuthState();
    });
  }

  void _checkInitialAuthState() {
    final authState = ref.read(unifiedAuthNotifierProvider);
    print('🔍 Initial auth check: ${authState.value?.email ?? 'null'}');
    
    if (authState.value != null && !_isNavigating) {
      print('✅ User already authenticated, navigating to dashboard...');
      setState(() {
        _isNavigating = true;
      });
      context.go('/dashboard');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(unifiedAuthNotifierProvider);
     // This is the single source of truth for navigation.
    // It's called once when the widget is created, and then every time the state changes.
    ref.listen<AsyncValue<User?>>(unifiedAuthNotifierProvider, (previous, next) {
      next.whenData((user) {
        // Only navigate if the user is not null AND we are still on this page.
        // This 'mounted' check is the key to preventing the error.
        if (user != null && mounted) {
          // Navigating away means this widget is about to be disposed.
          // Don't call setState() after this line.
          ScaffoldMessenger.of(context).clearSnackBars();
          context.go('/dashboard');
        }
      });
    });


    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              const Icon(
                Icons.security,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 32),
              const Text(
                'Gas Plant Monitor',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Secure Access Required',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),

              // Microsoft Sign-In Button (Primary)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: (authState.isLoading || _isNavigating) 
                      ? null 
                      : _handleMicrosoftLogin,
                  icon: (authState.isLoading || _isNavigating)
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Image.asset(
                          'assets/images/image.png', 
                          width: 20,
                          height: 20,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.business,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                  label: Text(
                    _isNavigating 
                        ? 'Signing in...' 
                        : 'Sign in with Microsoft',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0078D4), // Microsoft blue
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 2,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Divider
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'OR',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                ],
              ),

              const SizedBox(height: 24),

              // Email Login Section (Collapsible)
              Card(
                elevation: _isEmailLoginExpanded ? 4 : 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  child: ExpansionTile(
                    initiallyExpanded: _isEmailLoginExpanded,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        _isEmailLoginExpanded = expanded;
                      });
                    },
                    leading: const Icon(Icons.email, color: Colors.blue),
                    title: const Text(
                      'Sign in with Email',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text('Use your email and password'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.email_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your email';
                                  }
                                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                      .hasMatch(value)) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: !_isPasswordVisible,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _isPasswordVisible = !_isPasswordVisible;
                                      });
                                    },
                                  ),
                                  border: const OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your password';
                                  }
                                  if (value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _showForgotPasswordDialog,
                                  child: const Text('Forgot Password?'),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: (authState.isLoading || _isNavigating) 
                                      ? null 
                                      : _handleEmailLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: (authState.isLoading || _isNavigating)
                                      ? const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        )
                                      : const Text(
                                          'LOGIN WITH EMAIL',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Registration Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  TextButton(
                    onPressed: () {
                      context.go('/register');
                    },
                    child: const Text('Create Account'),
                  ),
                ],
              ),

              // Emergency Access
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Emergency Access? '),
                  TextButton(
                    onPressed: _showEmergencyAccessDialog,
                    child: const Text(
                      'Click Here',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Debug button (remove this in production)
              if (true) // Set to false in production
                Column(
                  children: [
                    TextButton(
                      onPressed: () {
                        ref.read(unifiedAuthNotifierProvider.notifier).debugAuthState();
                        final authState = ref.read(unifiedAuthNotifierProvider);
                        print('🔍 Current auth state from button: ${authState.value?.email ?? 'null'}');
                        
                        if (authState.value != null) {
                          print('✅ User found, attempting navigation...');
                          setState(() {
                            _isNavigating = true;
                          });
                          context.go('/dashboard');
                        } else {
                          print('❌ No user found');
                        }
                      },
                      child: const Text('DEBUG: Check Auth & Navigate'),
                    ),
                    TextButton(
                      onPressed: () {
                        // Force trigger the listener
                        print('🔄 Force triggering auth listener...');
                        ref.read(unifiedAuthNotifierProvider.notifier).refreshAuthState();
                      },
                      child: const Text('DEBUG: Refresh Auth State'),
                    ),
                  ],
                ),

              const SizedBox(height: 16),

              // Status Indicator
              if (authState.value != null && !_isNavigating)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade700,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Authentication successful',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

              if (_isNavigating)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Redirecting to dashboard...',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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

  Future<void> _handleMicrosoftLogin() async {
    if (_isNavigating) return;
    
    try {
      setState(() {
        _isNavigating = false; // Reset before starting
      });
      
      print('🚀 Starting Microsoft login from UI...');
      
      await ref.read(unifiedAuthNotifierProvider.notifier).loginWithMicrosoft();
      
      print('🔄 Microsoft login method returned, checking state...');
      
      // Debug current auth state
      ref.read(unifiedAuthNotifierProvider.notifier).debugAuthState();
      
      // Multiple checks to ensure navigation happens
      for (int i = 0; i < 5; i++) {
        await Future.delayed(Duration(milliseconds: 200 * (i + 1)));
        
        if (mounted) {
          final currentUser = ref.read(unifiedAuthNotifierProvider).value;
          print('🔍 Check $i: User = ${currentUser?.email ?? 'null'}');
          
          if (currentUser != null && !_isNavigating) {
            print('✅ User found, navigating to dashboard...');
            setState(() {
              _isNavigating = true;
            });
            context.go('/dashboard');
            return;
          }
        }
        // Add this at the end of _handleMicrosoftLogin method
print('🎯 Direct navigation attempt...');
context.go('/dashboard');
      }
      
      // If we get here, something went wrong
      print('❌ No user found after multiple checks');
      
    } catch (error) {
      print('💥 Microsoft login error: $error');
      setState(() {
        _isNavigating = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Microsoft sign-in failed: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _handleEmailLogin() async {
    if (_isNavigating) return;
    
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          _isNavigating = false; // Reset before starting
        });
        
        await ref.read(unifiedAuthNotifierProvider.notifier).loginWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } catch (error) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgot Password'),
        content: const Text(
          'Please contact your system administrator to reset your password.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showEmergencyAccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Access'),
        content: const Text(
          'Emergency access is only available during critical situations. Please contact your system administrator.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Implement emergency access logic
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Request Access'),
          ),
        ],
      ),
    );
  }
}