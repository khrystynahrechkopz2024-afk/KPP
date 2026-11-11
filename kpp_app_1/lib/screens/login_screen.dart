import 'package:flutter/material.dart';
// ignore: unused_import
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import '../theme/app_theme.dart';
import '../widgets/status_banner.dart';
import '../services/analytics_service.dart';
import '../data/auth_repository.dart';

class LoginScreen extends StatefulWidget {
  final Function(String)? onNavigate;

  const LoginScreen({super.key, this.onNavigate});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthRepository _authRepository = AuthRepository();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authRepository.signIn(email: email, password: password);
      
      // Firebase Analytics logLogin
      AnalyticsService.logLogin(loginMethod: 'email');

      if (mounted) {
        if (widget.onNavigate != null) {
          widget.onNavigate!('home');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // Top Briefcase Logo
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.work_outline,
                    color: AppTheme.primaryBlue,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 24),

                // Title and Subtitle
                const Text(
                  'З поверненням!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Увійдіть, щоб продовжити пошук нової можливості.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppTheme.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Email field з Form Validation
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Email',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(fontSize: 15, color: AppTheme.primaryDark),
                  decoration: const InputDecoration(
                    hintText: 'khrystyna.hrechko@gmail.com',
                    prefixIcon: Icon(Icons.mail_outline, color: AppTheme.textSecondary, size: 20),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Будь ласка, введіть email';
                    }
                    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegExp.hasMatch(value.trim())) {
                      return 'Введіть коректний адрес електронної пошти';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Password field з Form Validation
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Пароль',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: const TextStyle(fontSize: 15, color: AppTheme.primaryDark),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textSecondary, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppTheme.textSecondary,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Будь ласка, введіть пароль';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Remember me & Forgot Password row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (val) {
                              setState(() {
                                _rememberMe = val ?? true;
                              });
                            },
                            activeColor: AppTheme.primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Запам\'ятати мене',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        AnalyticsService.logCustomEvent(name: 'forgot_password_clicked');
                        if (widget.onNavigate != null) {
                          widget.onNavigate!('forgot_step1');
                        } else {
                          Navigator.pushNamed(context, '/forgot_step1');
                        }
                      },
                      child: const Text(
                        'Забули пароль?',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Error banner if any
                if (_errorMessage != null)
                  StatusBanner(
                    text: _errorMessage!,
                    icon: Icons.error_outline,
                    backgroundColor: AppTheme.errorBg,
                    textColor: AppTheme.errorRed,
                    iconColor: AppTheme.errorRed,
                  ),

                if (_errorMessage != null) const SizedBox(height: 20),

                // Action Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text('Увійти'),
                ),
                const SizedBox(height: 32),

                // Bottom Security Note
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: Color(0xFF94A3B8),
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Ваші дані надійно захищені',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Navigation Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Ще не з нами? ',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        if (widget.onNavigate != null) {
                          widget.onNavigate!('register');
                        } else {
                          Navigator.pushNamed(context, '/register');
                        }
                      },
                      child: const Text(
                        'Створити акаунт',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Тимчасова кнопка виклику помилки для захисту/демонстрації Firebase Crashlytics (Закоментовано)
                /*
                ElevatedButton.icon(
                  onPressed: () {
                    // Згенеривати фатальну помилку для Firebase Crashlytics
                    FirebaseCrashlytics.instance.crash();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorRed,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.bug_report, color: Colors.white, size: 18),
                  label: const Text(
                    'Тест Crashlytics (Згенерувати помилку)',
                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
                */
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
