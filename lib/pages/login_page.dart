import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (e) {
      setState(() {
        _error = 'Email ou mot de passe incorrect.';
      });
    } finally {
      if (mounted) setState(() { _loading = false; });
    }
  }

  Future<void> _googleSignIn() async {
    setState(() { _loading = true; _error = null; });
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : 'io.supabase.flowly://login-callback/',
      );
    } catch (e) {
      setState(() {
        _error = "Une erreur s'est produite lors de l'authentification Google.";
      });
    } finally {
      if (mounted) setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final borderColor = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subColor = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final mutedColor = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: borderColor, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(children: [
                  Container(width: 8, height: 8,
                    decoration: const BoxDecoration(
                      color: FlowlyTheme.blue,
                      shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  const Text('Flowly', style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: FlowlyTheme.blue)),
                ]),
                const SizedBox(height: 28),
                Text('Bon retour !', style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: textColor)),
                const SizedBox(height: 4),
                Text(
                  'Connectez-vous à votre espace Flowly.',
                  style: TextStyle(
                    color: subColor,
                    fontSize: 13)),
                const SizedBox(height: 28),
                if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1A0A0A) : const Color(0xFFFFEAEA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? const Color(0xFF3A1515) : const Color(0xFFF5C2C2),
                        width: 0.5),
                    ),
                    child: Text(_error!,
                      style: const TextStyle(
                        color: Color(0xFFE24B4A),
                        fontSize: 13)),
                  ),
                Text('Email', style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: subColor)),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(
                    color: textColor),
                  decoration: const InputDecoration(
                    hintText: 'vous@exemple.com'),
                ),
                const SizedBox(height: 16),
                Text('Mot de passe', style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: subColor)),
                const SizedBox(height: 6),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  style: TextStyle(
                    color: textColor),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                        size: 18,
                        color: subColor),
                      onPressed: () => setState(
                        () => _obscure = !_obscure),
                    ),
                  ),
                  onSubmitted: (_) => _login(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                      ? const SizedBox(
                          height: 18, width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2))
                      : const Text('Se connecter'),
                  ),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('OU', style: TextStyle(
                      color: mutedColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2)),
                  ),
                  const Expanded(child: Divider()),
                ]),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _loading ? null : _googleSignIn,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.g_mobiledata, size: 24),
                        SizedBox(width: 8),
                        Text('Continuer avec Google'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context, '/register'),
                    child: RichText(text: TextSpan(
                      text: 'Pas encore de compte ? ',
                      style: TextStyle(
                        color: subColor,
                        fontSize: 13),
                      children: [const TextSpan(
                        text: 'Créer un compte',
                        style: TextStyle(
                          color: FlowlyTheme.blue,
                          fontWeight: FontWeight.w500),
                      )],
                    )),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
