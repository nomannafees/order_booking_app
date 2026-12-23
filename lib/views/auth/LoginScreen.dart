import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_header.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/gradient_button.dart';
import '../home/home_screen.dart';
import 'RegisterScreen.dart';
import '../../core/utils/start_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  String? _generalError;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearFieldError(String field) {
    if (_fieldErrors.containsKey(field)) {
      setState(() => _fieldErrors = {..._fieldErrors}..remove(field));
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _generalError = null;
      _fieldErrors = {};
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      final screen = await buildStartScreen();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _fieldErrors = e.fieldErrors;
        // No field errors means it's a general error, so use the banner
        _generalError = e.fieldErrors.isEmpty ? e.message : null;
      });
      _formKey.currentState!.validate(); // re-run so field errors appear
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _generalError = 'Unexpected error. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const AuthHeader(
                    title: 'Welcome Back',
                    subtitle:
                    'Sign in to continue your conversations and stay connected',
                  ),
                  const SizedBox(height: 36),
                  if (_generalError != null) ...[
                    ErrorBanner(message: _generalError!),
                    const SizedBox(height: 16),
                  ],
                  AppTextField(
                    controller: _emailController,
                    label: 'Email Address',
                    hint: 'Enter your email address',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !_isLoading,
                    onChanged: (_) => _clearFieldError('email'),
                    validator: (value) =>
                    _fieldErrors['email'] ,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    controller: _passwordController,
                    label: 'Password',
                    hint: 'Enter your password',
                    isPassword: true,
                    prefixIcon: Icons.lock_outline,
                    textInputAction: TextInputAction.done,
                    enabled: !_isLoading,
                    onChanged: (_) => _clearFieldError('password'),
                    onSubmitted: (_) => _submit(),
                    validator: (value) =>
                    _fieldErrors['password'] ??
                        Validators.required(value, 'Password is required'),
                  ),
                  const SizedBox(height: 20),
                  GradientButton(
                    text: 'Log In',
                    isLoading: _isLoading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 28),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   children: [
                  //     const Text(
                  //       "Don't have an account?",
                  //       style: TextStyle(
                  //           color: AppColors.textGrey, fontSize: 16),
                  //     ),
                  //     const SizedBox(width: 8),
                  //     // GestureDetector(
                  //     //   onTap: () {
                  //     //     Navigator.push(
                  //     //       context,
                  //     //       MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  //     //     );
                  //     //   },
                  //     //   child: const Text(
                  //     //     'Create Account',
                  //     //     style: TextStyle(
                  //     //       color: AppColors.primaryDark,
                  //     //       fontSize: 16,
                  //     //       fontWeight: FontWeight.w700,
                  //     //     ),
                  //     //   ),
                  //     // ),
                  //   ],
                  // ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}