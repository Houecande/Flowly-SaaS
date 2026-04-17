import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  bool _loadingProfile = true;
  bool _savingProfile = false;
  bool _savingPass = false;
  bool _obscureNew = true;
  String? _successMsg;
  String? _errorMsg;

  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  static const _blue = FlowlyTheme.blue;
  static const _surface = FlowlyTheme.darkSurface;
  static const _border = FlowlyTheme.darkBorder;
  static const _text = FlowlyTheme.darkText;
  static const _sub = FlowlyTheme.darkTextSub;
  static const _muted = FlowlyTheme.darkTextMuted;
  static const _dim = FlowlyTheme.blueDim;
  static const _light = FlowlyTheme.blueLight;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(
      parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06), end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _ctrl, curve: Curves.easeOut));
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    setState(() {
      _emailCtrl.text = user.email ?? '';
      _nameCtrl.text =
        user.userMetadata?['full_name'] ?? '';
      _loadingProfile = false;
    });
    _ctrl.forward();
  }

  Future<void> _saveProfile() async {
    setState(() {
      _savingProfile = true;
      _successMsg = null;
      _errorMsg = null;
    });
    try {
      await supabase.auth.updateUser(UserAttributes(
        data: {'full_name': _nameCtrl.text.trim()},
      ));
      setState(() => _successMsg = 'Profil mis à jour !');
    } catch (e) {
      setState(() => _errorMsg = 'Erreur lors de la mise à jour.');
    } finally {
      setState(() => _savingProfile = false);
    }
  }

  Future<void> _savePassword() async {
    if (_newPassCtrl.text.trim().length < 6) {
      setState(() => _errorMsg = 'Minimum 6 caractères.');
      return;
    }
    setState(() {
      _savingPass = true;
      _successMsg = null;
      _errorMsg = null;
    });
    try {
      await supabase.auth.updateUser(UserAttributes(
        password: _newPassCtrl.text.trim()));
      _newPassCtrl.clear();
      setState(() => _successMsg = 'Mot de passe mis à jour !');
    } catch (e) {
      setState(() => _errorMsg = 'Erreur lors du changement.');
    } finally {
      setState(() => _savingPass = false);
    }
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/landing');
    }
  }

  String get _initials {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      final email = _emailCtrl.text;
      return email.isNotEmpty
        ? email[0].toUpperCase() : '?';
    }
    final parts = name.split(' ');
    return parts.length >= 2
      ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
      : name[0].toUpperCase();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlowlyTheme.darkBg,
      body: Column(children: [
        _buildTopBar(),
        Expanded(child: _loadingProfile
          ? const Center(child: CircularProgressIndicator(
              color: _blue))
          : FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 640),
                      child: Column(children: [
                        _buildAvatar(),
                        const SizedBox(height: 28),
                        _buildFeedback(),
                        _buildSection(
                          'Informations personnelles',
                          Icons.person_outline,
                          _buildProfileFields()),
                        const SizedBox(height: 16),
                        _buildSection(
                          'Sécurité',
                          Icons.lock_outline,
                          _buildPasswordFields()),
                        const SizedBox(height: 16),
                        _buildSection(
                          'Connexion',
                          Icons.login,
                          _buildProviderInfo()),
                        const SizedBox(height: 16),
                        _buildDangerZone(),
                      ]),
                    ),
                  ),
                ),
              ),
            )),
      ]),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24, vertical: 14),
      decoration: const BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(
          color: _border, width: 0.5))),
      child: Row(children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios,
            size: 16, color: _sub)),
        const SizedBox(width: 8),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: _dim,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF1A3A5C), width: 0.5)),
          child: const Icon(Icons.person_outline,
            color: _blue, size: 16)),
        const SizedBox(width: 12),
        const Text('Mon profil', style: TextStyle(
          fontSize: 15, fontWeight: FontWeight.w500,
          color: _text)),
      ]),
    );
  }

  Widget _buildAvatar() {
    final user = supabase.auth.currentUser;
    final provider = user?.appMetadata['provider'] ?? 'email';
    final avatarUrl = user?.userMetadata?['avatar_url'];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 0.5)),
      child: Column(children: [
        Stack(children: [
          avatarUrl != null
            ? CircleAvatar(
                radius: 44,
                backgroundImage: NetworkImage(avatarUrl),
              )
            : Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  color: _dim,
                  shape: BoxShape.circle,
                  border: Border.all(color: _blue, width: 2)),
                child: Center(child: Text(_initials,
                  style: const TextStyle(fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: _light)))),
          Positioned(bottom: 0, right: 0,
            child: Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: _blue, shape: BoxShape.circle,
                border: Border.all(
                  color: FlowlyTheme.darkBg, width: 2)),
              child: const Icon(Icons.edit,
                size: 12, color: Colors.white))),
        ]),
        const SizedBox(height: 16),
        Text(
          _nameCtrl.text.isNotEmpty
            ? _nameCtrl.text : 'Utilisateur',
          style: const TextStyle(fontSize: 18,
            fontWeight: FontWeight.w500, color: _text)),
        const SizedBox(height: 4),
        Text(_emailCtrl.text,
          style: const TextStyle(fontSize: 13, color: _sub)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center,
          children: [
          _badge(
            provider == 'google' ? 'Google' : 'Email',
            provider == 'google'
              ? Icons.g_mobiledata : Icons.email_outlined,
            const Color(0xFF0F6E56)),
          const SizedBox(width: 8),
          _badge('Plan Gratuit', Icons.star_outline, _blue),
        ]),
      ]),
    );
  }

  Widget _badge(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3), width: 0.5)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(
          fontSize: 11, color: color,
          fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _buildFeedback() {
    if (_successMsg == null && _errorMsg == null) {
      return const SizedBox.shrink();
    }
    final isSuccess = _successMsg != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isSuccess
          ? Colors.green.withOpacity(0.1)
          : const Color(0xFF1A0A0A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSuccess
            ? Colors.green.withOpacity(0.3)
            : const Color(0xFF3A1515),
          width: 0.5)),
      child: Row(children: [
        Icon(
          isSuccess
            ? Icons.check_circle_outline
            : Icons.error_outline,
          size: 16,
          color: isSuccess
            ? Colors.green : const Color(0xFFE24B4A)),
        const SizedBox(width: 8),
        Text(isSuccess ? _successMsg! : _errorMsg!,
          style: TextStyle(fontSize: 13,
            color: isSuccess
              ? Colors.green : const Color(0xFFE24B4A))),
      ]),
    );
  }

  Widget _buildSection(String title, IconData icon,
      Widget content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(children: [
          Icon(icon, size: 16, color: _sub),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.w500,
            color: _text)),
        ]),
        const SizedBox(height: 20),
        Divider(color: _border, height: 1),
        const SizedBox(height: 20),
        content,
      ]),
    );
  }

  Widget _buildProfileFields() {
    return Column(children: [
      _fieldLabel('Nom complet'),
      const SizedBox(height: 6),
      TextField(
        controller: _nameCtrl,
        style: const TextStyle(color: _text),
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Votre nom complet'),
      ),
      const SizedBox(height: 16),
      _fieldLabel('Adresse email'),
      const SizedBox(height: 6),
      TextField(
        controller: _emailCtrl,
        enabled: false,
        style: const TextStyle(color: _sub),
        decoration: InputDecoration(
          hintText: 'Email',
          suffixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.symmetric(
              horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _dim,
              borderRadius: BorderRadius.circular(6)),
            child: const Text('Non modifiable',
              style: TextStyle(fontSize: 10, color: _light))),
        ),
      ),
      const SizedBox(height: 20),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _savingProfile ? null : _saveProfile,
          child: _savingProfile
            ? const SizedBox(height: 18, width: 18,
                child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2))
            : const Text('Sauvegarder'),
        ),
      ),
    ]);
  }

  Widget _buildPasswordFields() {
    return Column(children: [
      _fieldLabel('Nouveau mot de passe'),
      const SizedBox(height: 6),
      TextField(
        controller: _newPassCtrl,
        obscureText: _obscureNew,
        style: const TextStyle(color: _text),
        decoration: InputDecoration(
          hintText: '••••••••',
          suffixIcon: IconButton(
            icon: Icon(
              _obscureNew
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
              size: 18, color: _sub),
            onPressed: () =>
              setState(() => _obscureNew = !_obscureNew),
          ),
        ),
      ),
      const SizedBox(height: 6),
      const Align(
        alignment: Alignment.centerLeft,
        child: Text('Minimum 6 caractères',
          style: TextStyle(fontSize: 11, color: _muted))),
      const SizedBox(height: 20),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _savingPass ? null : _savePassword,
          child: _savingPass
            ? const SizedBox(height: 18, width: 18,
                child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2))
            : const Text('Changer le mot de passe'),
        ),
      ),
    ]);
  }

  Widget _buildProviderInfo() {
    final user = supabase.auth.currentUser;
    final provider = user?.appMetadata['provider'] ?? 'email';
    final isGoogle = provider == 'google';

    return Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: isGoogle
            ? const Color(0xFF0F3D1A)
            : _dim,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isGoogle
              ? const Color(0xFF1A5C2A)
              : const Color(0xFF1A3A5C),
            width: 0.5)),
        child: Icon(
          isGoogle
            ? Icons.g_mobiledata
            : Icons.email_outlined,
          color: isGoogle
            ? Colors.green : _light,
          size: 20)),
      const SizedBox(width: 14),
      Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Text(
          isGoogle ? 'Connecté via Google' : 'Connecté via Email',
          style: const TextStyle(fontSize: 13,
            fontWeight: FontWeight.w500, color: _text)),
        Text(
          isGoogle
            ? 'Authentification Google active'
            : 'Email + mot de passe',
          style: const TextStyle(fontSize: 11, color: _sub)),
      ]),
    ]);
  }

  Widget _buildDangerZone() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF3A1515), width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        const Row(children: [
          Icon(Icons.warning_amber_outlined,
            size: 16, color: Color(0xFFE24B4A)),
          SizedBox(width: 8),
          Text('Zone de danger', style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w500,
            color: Color(0xFFE24B4A))),
        ]),
        const SizedBox(height: 16),
        const Text(
          'En vous déconnectant, vous serez redirigé vers '
          'la page d\'accueil.',
          style: TextStyle(fontSize: 13, color: _sub)),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('Se déconnecter'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFE24B4A),
              side: const BorderSide(
                color: Color(0xFF3A1515), width: 0.5),
              padding: const EdgeInsets.symmetric(
                vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _fieldLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(label, style: const TextStyle(
        fontSize: 13, fontWeight: FontWeight.w500,
        color: _sub)),
    );
  }
}