import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_animations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../data/services/auth_validators.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _photoUrlController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isRegisterMode = !_isRegisterMode;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final authCubit = context.read<AuthCubit>();
    if (_isRegisterMode) {
      await authCubit.register(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        photoUrl: _photoUrlController.text.trim(),
      );
    } else {
      await authCubit.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDark;
    final authCubit = context.read<AuthCubit>();
    final passwordText = _passwordController.text;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final isSubmitting =
                state is AuthUnauthenticated && state.isSubmitting;
            final errorMessage =
                state is AuthUnauthenticated ? state.errorMessage : null;

            return SingleChildScrollView(
              padding: const EdgeInsets.only(top: 16, bottom: 32),
              child: ResponsiveContainer(
                maxWidth: 480,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          tooltip: isDark
                              ? 'Switch to light mode'
                              : 'Switch to dark mode',
                          onPressed: () =>
                              context.read<ThemeCubit>().toggleTheme(),
                          icon: Icon(
                            isDark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AppFadeSlideIn(
                        child: AppGradientCard(
                        colors: const [AppColors.navyStart, AppColors.navyEnd],
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Center(
                              child: Image.asset(
                                'assets/images/alexu_fcds_logo.png',
                                height: 86,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Center ID · ${AppConfig.centerId}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Center(
                            child :Text(
                              'Smart Campus',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            )),
                            const SizedBox(height: 6),
                            Text(
                              _isRegisterMode
                                  ? 'Register with your @alexu.eg email to access classes, live updates, and your profile.'
                                  : 'Sign in with your @alexu.eg email (or admin@alexu.eg for Admin mode).',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 13.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ),
                      const SizedBox(height: 20),
                      if (!authCubit.isFirebaseEnabled) ...[
                        AppCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.orange,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Demo Mode active (Firebase not initialized on this target). Sign in with any @alexu.eg email or use the Demo buttons below.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: context.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (errorMessage != null && errorMessage.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.isDarkMode
                                ? AppColors.danger.withValues(alpha: 0.18)
                                : AppColors.dangerTint,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: AppColors.danger,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  errorMessage,
                                  style: TextStyle(
                                    color: context.isDarkMode
                                        ? Colors.red.shade200
                                        : AppColors.danger,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: AppCard(
                          padding: const EdgeInsets.all(20),
                          child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _isRegisterMode ? 'Create account' : 'Sign in',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_isRegisterMode) ...[
                                TextFormField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'Full name',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your full name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                              ],
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  labelText: 'University email (@alexu.eg)',
                                  hintText: 'student@alexu.eg',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: AuthValidators.validateEmail,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: _isRegisterMode
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                onChanged: (_) {
                                  if (_isRegisterMode) setState(() {});
                                },
                                onFieldSubmitted: (_) {
                                  if (!_isRegisterMode) _submit();
                                },
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (value) =>
                                    AuthValidators.validatePassword(
                                      value,
                                      isRegister: _isRegisterMode,
                                    ),
                              ),
                              if (_isRegisterMode) ...[
                                const SizedBox(height: 10),
                                _PasswordRulesChecklist(password: passwordText),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _photoUrlController,
                                  keyboardType: TextInputType.url,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: const InputDecoration(
                                    labelText: 'Profile photo URL (optional)',
                                    hintText: 'https://example.com/avatar.jpg',
                                    prefixIcon: Icon(Icons.link_rounded),
                                  ),
                                  validator: (value) {
                                    final trimmed = value?.trim() ?? '';
                                    if (trimmed.isEmpty) return null;
                                    final uri = Uri.tryParse(trimmed);
                                    if (uri == null ||
                                        !(uri.isScheme('http') ||
                                            uri.isScheme('https')) ||
                                        uri.host.isEmpty) {
                                      return 'Enter a valid http(s) URL or leave empty';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: isSubmitting ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        _isRegisterMode
                                            ? 'Create account'
                                            : 'Sign in',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                              if (!authCubit.isFirebaseEnabled) ...[
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: isSubmitting
                                      ? null
                                      : () => authCubit.continueInDemoMode(),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Continue in Demo Mode'),
                                ),
                                const SizedBox(height: 8),
                                TextButton.icon(
                                  onPressed: isSubmitting
                                      ? null
                                      : () => authCubit.continueInDemoMode(
                                            asAdmin: true,
                                          ),
                                  icon: const Icon(
                                    Icons.admin_panel_settings_outlined,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Continue as Demo Admin (admin@alexu.eg)',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _isRegisterMode
                                ? 'Already have an account?'
                                : "Don't have an account?",
                            style: TextStyle(color: context.textSecondary),
                          ),
                          TextButton(
                            onPressed: isSubmitting ? null : _toggleMode,
                            child: Text(
                              _isRegisterMode ? 'Sign in' : 'Register',
                              style: TextStyle(
                                color: context.primaryAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            );
          },
        ),
      ),
    );
  }
}

class _PasswordRulesChecklist extends StatelessWidget {
  final String password;

  const _PasswordRulesChecklist({required this.password});

  @override
  Widget build(BuildContext context) {
    final rules = [
      ('At least 8 characters', AuthValidators.hasMinLength(password)),
      ('At least 1 uppercase letter (A-Z)', AuthValidators.hasUppercase(password)),
      ('At least 1 lowercase letter (a-z)', AuthValidators.hasLowercase(password)),
      ('At least 1 number (0-9)', AuthValidators.hasDigit(password)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, met) in rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Icon(
                  met
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 15,
                  color: met ? const Color(0xFF16A34A) : context.textMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: met ? const Color(0xFF16A34A) : context.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
