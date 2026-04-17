import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data = await supabase
        .from('project_members')
        .select('*, projects(name)')
        .order('created_at', ascending: false);

    setState(() {
      _members = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  void _showInviteDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;

    final emailCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 0.5)),
        title: Text('Inviter un membre',
          style: TextStyle(fontSize: 18,
            fontWeight: FontWeight.w500, color: text)),
        content: Column(mainAxisSize: MainAxisSize.min,
          children: [
          Text(
            'Entrez l\'email de la personne à inviter.',
            style: TextStyle(fontSize: 13, color: sub)),
          const SizedBox(height: 16),
          TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: text),
            decoration: const InputDecoration(
              hintText: 'email@exemple.com'),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler',
              style: TextStyle(color: sub))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Invitation envoyée — Bientôt disponible !'),
                  backgroundColor: blue,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Inviter')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blue = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(children: [
        _buildTopBar(),
        Expanded(child: _loading
          ? Center(child: CircularProgressIndicator(
              color: blue))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 640),
                  child: Column(children: [
                    _buildCurrentUser(user),
                    const SizedBox(height: 20),
                    _buildMembersCard(),
                    const SizedBox(height: 20),
                    _buildInviteCard(),
                  ]),
                ),
              ),
            )),
      ]),
    );
  }

  Widget _buildTopBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: surface,
        border: Border(bottom: BorderSide(
          color: border, width: 0.5))),
      child: Row(children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios,
            size: 16, color: sub)),
        const SizedBox(width: 8),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: dim,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: blue.withOpacity(0.2), width: 0.5)),
          child: Icon(Icons.people_outline,
            color: blue, size: 16)),
        const SizedBox(width: 12),
        Expanded(child: Text('Équipe', style: TextStyle(
          fontSize: 15, fontWeight: FontWeight.w500,
          color: text))),
        ElevatedButton.icon(
          onPressed: _showInviteDialog,
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Inviter')),
      ]),
    );
  }

  Widget _buildCurrentUser(user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;

    final email = user?.email ?? '';
    final name = user?.userMetadata?['full_name']
      ?? email.split('@')[0];
    final initials = name.isNotEmpty
      ? name[0].toUpperCase() : '?';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: blue, width: 1)),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: dim,
            shape: BoxShape.circle,
            border: Border.all(color: blue, width: 1.5)),
          child: Center(child: Text(initials,
            style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.w500, color: light)))),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(name, style: TextStyle(fontSize: 14,
            fontWeight: FontWeight.w500, color: text)),
          Text(email, style: TextStyle(
            fontSize: 12, color: sub)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: dim,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: blue.withOpacity(0.2), width: 0.5)),
          child: Text('Propriétaire',
            style: TextStyle(fontSize: 11,
              color: light, fontWeight: FontWeight.w500))),
      ]),
    );
  }

  Widget _buildMembersCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(children: [
          Icon(Icons.people_outline,
            size: 16, color: sub),
          const SizedBox(width: 8),
          Text('Membres', style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w500,
            color: text)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: dim,
              borderRadius: BorderRadius.circular(20)),
            child: Text('${_members.length}',
              style: TextStyle(
                fontSize: 11, color: light))),
        ]),
        const SizedBox(height: 20),
        Divider(color: border, height: 1),
        const SizedBox(height: 20),
        if (_members.isEmpty)
          Center(child: Column(children: [
            Icon(Icons.people_outline, size: 32,
              color: muted),
            const SizedBox(height: 8),
            Text('Aucun membre pour l\'instant',
              style: TextStyle(fontSize: 13,
                color: muted)),
          ]))
        else
          ..._members.map((m) => _memberRow(m)),
      ]),
    );
  }

  Widget _memberRow(Map<String, dynamic> member) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;

    final role = member['role'] ?? 'member';
    final projectName =
      member['projects']?['name'] as String?;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: dim, shape: BoxShape.circle,
            border: Border.all(
              color: blue.withOpacity(0.2), width: 0.5)),
          child: Icon(Icons.person_outline,
            color: light, size: 16)),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text('Membre', style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w500,
            color: text)),
          if (projectName != null)
            Text(projectName, style: TextStyle(
              fontSize: 11, color: sub)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: dim,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: blue.withOpacity(0.2), width: 0.5)),
          child: Text(role, style: TextStyle(
            fontSize: 10, color: light,
            fontWeight: FontWeight.w500))),
      ]),
    );
  }

  Widget _buildInviteCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: dim,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: blue.withOpacity(0.2), width: 0.5)),
      child: Column(children: [
        Icon(Icons.mail_outline, color: light, size: 28),
        const SizedBox(height: 12),
        Text('Invitez votre équipe',
          style: TextStyle(fontSize: 15,
            fontWeight: FontWeight.w500, color: light)),
        const SizedBox(height: 8),
        Text(
          'Collaborez avec vos designers, développeurs '
          'et managers sur Flowly.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: sub)),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _showInviteDialog,
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Inviter un membre')),
      ]),
    );
  }
}