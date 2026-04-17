import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() { _loading = true; _error = null; });
    try {
      await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        data: {'full_name': _nameController.text.trim()},
      );
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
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
                Text('Créer un compte',
                  style: TextStyle(fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: textColor)),
                const SizedBox(height: 4),
                Text('Rejoignez Flowly gratuitement.',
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
                _label('Nom complet', subColor),
                const SizedBox(height: 6),
                _field(_nameController,
                  'Armand Blade', false, textColor),
                const SizedBox(height: 16),
                _label('Email', subColor),
                const SizedBox(height: 6),
                _field(_emailController,
                  'vous@exemple.com', false, textColor,
                  type: TextInputType.emailAddress),
                const SizedBox(height: 16),
                _label('Mot de passe', subColor),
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
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _register,
                    child: _loading
                      ? const SizedBox(
                          height: 18, width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2))
                      : const Text('Créer mon compte'),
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
                        Text('S\'inscrire avec Google'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context, '/login'),
                    child: RichText(text: TextSpan(
                      text: 'Déjà un compte ? ',
                      style: TextStyle(
                        color: subColor,
                        fontSize: 13),
                      children: [const TextSpan(
                        text: 'Se connecter',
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

  Widget _label(String text, Color subColor) => Text(text,
    style: TextStyle(fontSize: 13,
      fontWeight: FontWeight.w500,
      color: subColor));

  Widget _field(TextEditingController ctrl, String hint,
      bool obscure, Color textColor, {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: type,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(hintText: hint),
    );
  }
}
