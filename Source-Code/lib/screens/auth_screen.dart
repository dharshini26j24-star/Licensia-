import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';

/// Authentication screen with Login, Registration, Forgot Password,
/// Email Verification, Password Validation, and Guest Access.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.onAuthenticated});

  final VoidCallback? onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _loading = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _setStatus(String? message, {bool isError = false}) {
    setState(() {
      _statusMessage = message;
      _isError = isError;
    });
  }

  void _navigateNext() {
    if (widget.onAuthenticated != null) {
      widget.onAuthenticated!();
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    _setStatus(null);

    try {
      if (_isRegister) {
        await AuthService.instance.registerWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
        _setStatus(
          'Account created! Verification email sent. Please verify your inbox.',
        );
      } else {
        final cred = await AuthService.instance.signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
        if (cred.user != null && !cred.user!.emailVerified) {
          _setStatus(
            'Email not verified yet. Check your inbox or resend verification.',
            isError: true,
          );
          return;
        }
        if (mounted) _navigateNext();
      }
    } on FirebaseAuthException catch (e) {
      _setStatus(e.message ?? 'Authentication failed', isError: true);
    } catch (e) {
      _setStatus('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final emailError = AuthService.validateEmail(_emailController.text);
    if (emailError != null) {
      _setStatus('Enter a valid email above to reset your password.', isError: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendPasswordResetEmail(_emailController.text);
      _setStatus('Password reset link sent to ${_emailController.text.trim()}.');
    } on FirebaseAuthException catch (e) {
      _setStatus(e.message ?? 'Could not send reset email', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resendVerification() async {
    setState(() => _loading = true);
    try {
      await AuthService.instance.sendEmailVerification();
      _setStatus('Verification email resent.');
    } catch (e) {
      _setStatus('Could not resend verification: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _continueAsGuest() async {
    setState(() => _loading = true);
    _setStatus(null);
    try {
      await AuthService.instance.signInAsGuest();
      if (mounted) _navigateNext();
    } on FirebaseAuthException catch (e) {
      _setStatus(e.message ?? 'Guest sign-in failed', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isRegister ? 'Create Account' : 'Sign In')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: AnimatedFadeSlide(
              child: LicensiaCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _isRegister ? 'Register for LICENSIA' : 'Welcome Back',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isRegister
                            ? 'Create an account to manage licenses and compliance.'
                            : 'Sign in with your email and password.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      if (_statusMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _isError
                                ? colors.errorContainer
                                : colors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _statusMessage!,
                            style: TextStyle(
                              color: _isError
                                  ? colors.onErrorContainer
                                  : colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: AuthService.validateEmail,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        validator: AuthService.validatePassword,
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirmController,
                          obscureText: _obscurePassword,
                          decoration: const InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: Icon(Icons.lock_reset_outlined),
                          ),
                          validator: (v) => v != _passwordController.text
                              ? 'Passwords do not match'
                              : null,
                        ),
                      ],
                      if (!_isRegister)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _loading ? null : _forgotPassword,
                            child: const Text('Forgot Password?'),
                          ),
                        ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_isRegister ? 'Register' : 'Login'),
                      ),
                      if (AuthService.instance.currentUser != null &&
                          !AuthService.instance.isEmailVerified &&
                          !AuthService.instance.isGuest) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _loading ? null : _resendVerification,
                          child: const Text('Resend Verification Email'),
                        ),
                      ],
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _continueAsGuest,
                        icon: const Icon(Icons.person_outline),
                        label: const Text('Continue as Guest'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () {
                                setState(() {
                                  _isRegister = !_isRegister;
                                  _statusMessage = null;
                                });
                              },
                        child: Text(
                          _isRegister
                              ? 'Already have an account? Login'
                              : 'New to LICENSIA? Create an account',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
