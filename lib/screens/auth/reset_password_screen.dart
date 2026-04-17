import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/translation_service.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String? token;

  const ResetPasswordScreen({super.key, this.token});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _isSuccess = false;
  String? _errorMessage;
  bool _isObscure = true;
  bool _isConfirmObscure = true;

  @override
  void initState() {
    super.initState();
    if (widget.token == null) {
      _errorMessage = 'Geçersiz veya eksik token. Lütfen e-postadaki linki tekrar kullanın.';
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate() || widget.token == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _authService.resetPassword(
      token: widget.token!,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.isSuccess) {
          _isSuccess = true;
        } else {
          _errorMessage = result.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('auth.reset_password_title') ?? 'Şifre Sıfırla'),
        leading: _isSuccess 
          ? IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => context.go('/auth/login'),
            )
          : IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/auth/login'), // Pop yerine go login çünkü deep link ile geldik
            ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: _isSuccess ? _buildSuccessView() : _buildFormView(),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          
          if (_errorMessage != null)
             Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                children: [
                   const Icon(Icons.error_outline, color: AppTheme.errorColor),
                  const SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppTheme.errorColor),
                    ),
                  ),
                ],
              ),
            ),

          Text(
            tr('auth.reset_password_subtitle') ?? 'Lütfen yeni şifrenizi belirleyin.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),

          // Password
          TextFormField(
            controller: _passwordController,
            obscureText: _isObscure,
            decoration: InputDecoration(
              labelText: tr('auth.password') ?? 'Yeni Şifre',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _isObscure ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _isObscure = !_isObscure;
                  });
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return tr('validation.password_required') ?? 'Şifre gerekli';
              }
              if (value.length < 6) {
                return tr('validation.password_min_length') ?? 'En az 6 karakter olmalı';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Confirm Password
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _isConfirmObscure,
            decoration: InputDecoration(
              labelText: tr('auth.password_confirm') ?? 'Şifre Tekrar',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _isConfirmObscure ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _isConfirmObscure = !_isConfirmObscure;
                  });
                },
              ),
            ),
            validator: (value) {
              if (value != _passwordController.text) {
                return tr('validation.passwords_match') ?? 'Şifreler eşleşmiyor';
              }
              return null;
            },
          ),
          const SizedBox(height: 32),

          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading || widget.token == null ? null : _handleSubmit,
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(tr('auth.reset_password_btn') ?? 'Şifreyi Güncelle'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 80),
        Center(
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.check_circle,
              size: 60,
              color: AppTheme.successColor,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          tr('auth.reset_password_success') ?? 'Şifreniz başarıyla değiştirildi!',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 24),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: () => context.go('/auth/login'),
            child: Text(tr('auth.back_to_login') ?? 'Giriş Yap'),
          ),
        ),
      ],
    );
  }
}
