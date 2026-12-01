import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/auth_providers.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final auth = ref.read(authControllerProvider.notifier);
    try {
      if (_isSignUp) {
        await auth.signUp(
          name: _nameCtrl.text,
          phone: _phoneCtrl.text,
          password: _passCtrl.text,
        );
      } else {
        await auth.signIn(phone: _phoneCtrl.text, password: _passCtrl.text);
      }
      if (mounted) context.go(AppRoutes.home);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      await showAppErrorDialog(
        context,
        title: _isSignUp
            ? appText(context, 'Inscription impossible', 'Sign up failed')
            : appText(context, 'Connexion impossible', 'Sign in failed'),
        message: e.message,
      );
      return;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HekiLogo(size: 76, light: isDark),
              const SizedBox(height: 28),
              Eyebrow(
                appText(
                  context,
                  _isSignUp ? 'Inscription' : 'Connexion',
                  _isSignUp ? 'Sign up' : 'Sign in',
                ),
              ),
              const SizedBox(height: 14),
              Text(
                appText(
                  context,
                  _isSignUp ? 'Créer un compte' : 'Bon retour',
                  _isSignUp ? 'Create an account' : 'Welcome back',
                ),
                style: text.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _isSignUp
                    ? appText(
                        context,
                        'Inscrivez-vous pour faire ramasser votre linge en quelques minutes.',
                        'Sign up to schedule a laundry pickup in minutes.',
                      )
                    : appText(
                        context,
                        'Connectez-vous pour retrouver vos commandes et vos adresses.',
                        'Sign in to see your orders and saved addresses.',
                      ),
                style: text.bodyMedium,
              ),
              const SizedBox(height: 32),
              if (_isSignUp) ...[
                TextField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: appText(context, 'Nom complet', 'Full name'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: appText(
                    context,
                    'Numéro de téléphone',
                    'Phone number',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passCtrl,
                obscureText: _hidePassword,
                decoration: InputDecoration(
                  labelText: appText(context, 'Mot de passe', 'Password'),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
              ),
              if (!_isSignUp)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: Text(
                      appText(
                        context,
                        'Mot de passe oublié ?',
                        'Forgot password?',
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 8),
              const SizedBox(height: 16),
              HekiButton(
                label: appText(
                  context,
                  _isSignUp ? 'S\'inscrire' : 'Se connecter',
                  _isSignUp ? 'Create account' : 'Sign in',
                ),
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    appText(
                      context,
                      _isSignUp ? 'Déjà un compte ?' : 'Pas encore de compte ?',
                      _isSignUp
                          ? 'Already have an account?'
                          : 'New to Heki Clean?',
                    ),
                    style: text.bodyMedium,
                  ),
                  TextButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      appText(
                        context,
                        _isSignUp ? 'Se connecter' : 'S\'inscrire',
                        _isSignUp ? 'Sign in' : 'Sign up',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
