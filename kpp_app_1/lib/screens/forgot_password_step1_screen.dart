import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/status_banner.dart';
import '../services/analytics_service.dart';
import '../data/auth_repository.dart';

class ForgotPasswordStep1Screen extends StatefulWidget {
  final Function(String)? onNavigate;

  const ForgotPasswordStep1Screen({super.key, this.onNavigate});

  @override
  State<ForgotPasswordStep1Screen> createState() => _ForgotPasswordStep1ScreenState();
}

class _ForgotPasswordStep1ScreenState extends State<ForgotPasswordStep1Screen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final AuthRepository _authRepository = AuthRepository();

  bool _isLoading = false;
  bool _isSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetEmail() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isSent = false;
    });

    try {
      await _authRepository.sendPasswordResetEmail(email: email);

      // Firebase Analytics
      AnalyticsService.logCustomEvent(
        name: 'password_reset_email_requested',
        parameters: {'email': email},
      );

      setState(() {
        _isSent = true;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                // Navigation Top Bar
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        if (widget.onNavigate != null) {
                          widget.onNavigate!('login');
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.cardBorder),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppTheme.primaryDark,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Відновлення паролю',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Особисті дані й безпека',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Subtitle instruction
                const Text(
                  'Введіть вашу електронну пошту, і ми надішлемо вам посилання для створення нового пароля.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Email field з Form Validation
                const Text(
                  'Email',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryDark,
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
                const SizedBox(height: 24),

                // Send Reset Link Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleSendResetEmail,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text('Надіслати лист для скидання пароля'),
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

                // Reusable Success Banner Widget if email sent
                if (_isSent)
                  const StatusBanner(
                    text: 'Лист із посиланням для відновлення надіслано на вказаний email.',
                  ),

                const SizedBox(height: 32),

                // Return to Login Link
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      if (widget.onNavigate != null) {
                        widget.onNavigate!('login');
                      } else {
                        Navigator.pushReplacementNamed(context, '/login');
                      }
                    },
                    icon: const Icon(Icons.arrow_back, size: 18, color: AppTheme.primaryBlue),
                    label: const Text(
                      'Повернутися до входу',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
