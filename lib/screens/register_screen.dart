// lib/screens/register_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart'; // ✅ أضف هذا
import '../l10n/app_translations.dart'; // ✅ أضف هذا
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../utils/helpers.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.register(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      fullName: _fullNameController.text.trim().isEmpty
          ? null
          : _fullNameController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSnackBar(
        context,
        AppTranslations.translate('register_success', lang),
      );
      Navigator.pop(context);
    } else {
      Helpers.showSnackBar(
        context,
        AppTranslations.translate('register_error', lang),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(AppTranslations.translate('register', lang))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      AppTranslations.translate('register', lang),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      AppTranslations.translate('login_subtitle', lang),
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // اسم المستخدم
                  CustomTextField(
                    label: AppTranslations.translate('username', lang),
                    hint: 'أحمد_حسن',
                    controller: _usernameController,
                    prefixIcon: const Icon(Icons.person, color: Colors.grey),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppTranslations.translate(
                          'please_enter_username',
                          lang,
                        );
                      }
                      if (value.length < 3) {
                        return AppTranslations.translate(
                          'username_length',
                          lang,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // الاسم الكامل (اختياري)
                  CustomTextField(
                    label:
                        '${AppTranslations.translate('full_name', lang)} (${AppTranslations.translate('optional', lang)})',
                    hint: 'أحمد حسن',
                    controller: _fullNameController,
                    prefixIcon: const Icon(Icons.badge, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // البريد الإلكتروني
                  CustomTextField(
                    label: AppTranslations.translate('email', lang),
                    hint: 'example@email.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email, color: Colors.grey),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppTranslations.translate(
                          'please_enter_email',
                          lang,
                        );
                      }
                      if (!Helpers.isValidEmail(value)) {
                        return AppTranslations.translate('email_invalid', lang);
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // كلمة المرور
                  CustomTextField(
                    label: AppTranslations.translate('password', lang),
                    hint: '••••••••',
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppTranslations.translate(
                          'please_enter_password',
                          lang,
                        );
                      }
                      if (value.length < 6) {
                        return AppTranslations.translate(
                          'password_length',
                          lang,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // تأكيد كلمة المرور
                  CustomTextField(
                    label: AppTranslations.translate('confirm_password', lang),
                    hint: '••••••••',
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Colors.grey,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppTranslations.translate(
                          'please_enter_password',
                          lang,
                        );
                      }
                      if (value != _passwordController.text) {
                        return AppTranslations.translate(
                          'password_mismatch',
                          lang,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // زر إنشاء الحساب
                  CustomButton(
                    text: AppTranslations.translate('register', lang),
                    onPressed: _register,
                    isLoading: authProvider.isLoading,
                  ),
                  const SizedBox(height: 16),

                  // رابط تسجيل الدخول
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppTranslations.translate('have_account', lang),
                        style: const TextStyle(color: Colors.grey),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          AppTranslations.translate('login', lang),
                          style: const TextStyle(
                            color: Color(0xFF4A6CF7),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
