import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/animated_card.dart';
import '../core/theme.dart';
import 'profile_page.dart';
import 'time_tracking_page.dart';
import 'tasks_page.dart';
import 'team_page.dart';
import 'settings_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _projects = [];
  bool _loading = true;
  String _currentPage = 'Dashboard';

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    final data = await supabase
        .from('projects')
        .select('*, tasks(count)')
        .eq('owner_id', user.id)
        .order('created_at', ascending: false);
    setState(() {
      _projects = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  Future<void> _createProject(String name, String desc) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase.from('projects').insert({
      'name': name,
      'description': desc,
      'owner_id': user.id,
      'status': 'active',
    });
    _loadProjects();
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted) Navigator.pushReplacementNamed(context, '/landing');
  }

  void _showCreateDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 0.5)),
        title: Text('Nouveau projet',
          style: TextStyle(fontSize: 18,
            fontWeight: FontWeight.w500, color: text)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _dialogField(nameCtrl, 'Nom du projet', text),
          const SizedBox(height: 12),
          _dialogField(descCtrl, 'Description (optionnel)', text,
            maxLines: 3),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler',
              style: TextStyle(color: sub))),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                _createProject(nameCtrl.text, descCtrl.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Créer')),
        ],
      ),
    );
  }

  TextField _dialogField(TextEditingController ctrl,
      String hint, Color text, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      autofocus: maxLines == 1,
      maxLines: maxLines,
      style: TextStyle(color: text),
      decoration: InputDecoration(hintText: hint),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final blue = Theme.of(context).colorScheme.primary;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;
    final dim = isDark ? FlowlyTheme.blueDim : FlowlyTheme.blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : FlowlyTheme.blue;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(children: [
        _buildTopBar(email, surface, border, blue, text, sub, dim, light),
        Expanded(child: Row(children: [
          _buildSidebar(surface, border, text, sub, muted, dim, blue),
          Expanded(child: _buildMain(text, sub, blue)),
        ])),
      ]),
    );
  }

  // ── TOP BAR ──
  Widget _buildTopBar(String email, Color surface, Color border, Color blue, Color text, Color sub, Color dim, Color light) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: surface,
        border: Border(bottom: BorderSide(
          color: border, width: 0.5))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
        Row(children: [
          _pulseDot(blue),
          const SizedBox(width: 8),
          Text('Flowly', style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w500,
            color: blue)),
        ]),
        Row(children: [
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/profile').then((_) => setState(() {})),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: dim,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: light.withOpacity(0.2), width: 0.5)),
              child: Row(mainAxisSize: MainAxisSize.min,
                children: [
                Icon(Icons.person_outline,
                  size: 12, color: light),
                const SizedBox(width: 6),
                Text(email, style: TextStyle(
                  fontSize: 12, color: light)),
              ]),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: _logout,
            icon: Icon(Icons.logout, size: 18, color: sub),
            tooltip: 'Se déconnecter'),
        ]),
      ]),
    );
  }

  Widget _pulseDot(Color blue) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1.0),
      duration: const Duration(seconds: 2),
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: Container(width: 8, height: 8,
        decoration: BoxDecoration(
          color: blue, shape: BoxShape.circle)),
    );
  }

  // ── SIDEBAR ──
  Widget _buildSidebar(Color surface, Color border, Color text, Color sub, Color muted, Color dim, Color blue) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: surface,
        border: Border(right: BorderSide(
          color: border, width: 0.5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        _sidebarLabel('Navigation', muted),
        _sidebarItem(Icons.grid_view_rounded, 'Dashboard', dim, blue, sub),
        _sidebarItem(Icons.folder_outlined, 'Projets', dim, blue, sub),
        _sidebarItem(Icons.check_circle_outline, 'Mes tâches', dim, blue, sub),
        _sidebarItem(Icons.timer_outlined, 'Temps', dim, blue, sub),
        _sidebarItem(Icons.people_outline, 'Équipe', dim, blue, sub),
        const Divider(height: 32, indent: 16, endIndent: 16),
        _sidebarLabel('Compte', muted),
        _sidebarItem(Icons.person_outline, 'Profil', dim, blue, sub),
        _sidebarItem(Icons.settings_outlined, 'Paramètres', dim, blue, sub),
      ]),
    );
  }

  Widget _sidebarLabel(String label, Color muted) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(label, style: TextStyle(
        fontSize: 11, color: muted,
        fontWeight: FontWeight.w500)),
    );
  }

  Widget _sidebarItem(IconData icon, String label, Color dim, Color blue, Color sub) {
    final active = _currentPage == label;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: active ? dim : Colors.transparent,
        borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        dense: true,
        leading: Icon(icon, size: 18,
          color: active ? blue : sub),
        title: Text(label, style: TextStyle(
          fontSize: 13,
          color: active ? blue : sub,
          fontWeight: active
            ? FontWeight.w500 : FontWeight.normal)),
        onTap: () {
          switch (label) {
            case 'Dashboard':
              setState(() => _currentPage = 'Dashboard');
              break;
            case 'Projets':
              setState(() => _currentPage = 'Projets');
              break;
            case 'Profil':
              Navigator.pushNamed(context, '/profile').then((_) => setState(() {}));
              break;
            case 'Temps':
              Navigator.pushNamed(context, '/time-tracking').then((_) => _loadProjects());
              break;
            case 'Mes tâches':
              Navigator.pushNamed(context, '/tasks').then((_) => _loadProjects());
              break;
            case 'Équipe':
              Navigator.pushNamed(context, '/team').then((_) => _loadProjects());
              break;
            case 'Paramètres':
              Navigator.pushNamed(context, '/settings').then((_) => setState(() {}));
              break;
          }
        },
      ),
    );
  }

  // ── MAIN CONTENT ──
  Widget _buildMain(Color text, Color sub, Color blue) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        _buildMainHeader(text, sub),
        const SizedBox(height: 32),
        if (_loading)
          Center(child: CircularProgressIndicator(
            color: blue))
        else
          _buildContent(text, sub, blue),
      ]),
    );
  }

  Widget _buildMainHeader(Color text, Color sub) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Text(
          _currentPage == 'Projets'
            ? 'Tous les projets'
            : 'Mes projets',
          style: TextStyle(fontSize: 22,
            fontWeight: FontWeight.w500, color: text)),
        const SizedBox(height: 4),
        Text(
          _currentPage == 'Projets'
            ? 'Vue complète de tous vos projets.'
            : 'Vos projets récents en un coup d\'œil.',
          style: TextStyle(fontSize: 13, color: sub)),
      ]),
      ElevatedButton.icon(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add, size: 16),
        label: const Text('Nouveau projet')),
    ]);
  }

  Widget _buildContent(Color text, Color sub, Color blue) {
    final displayed = _currentPage == 'Dashboard'
      ? _projects.take(6).toList()
      : _projects;

    if (displayed.isEmpty) return _buildEmpty(text, sub, blue);

    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          if (_currentPage == 'Dashboard') ...[
            _buildStatsRow(blue, sub),
            const SizedBox(height: 24),
            Text(
              _projects.length > 6
                ? 'Projets récents (${_projects.length} au total)'
                : 'Projets récents',
              style: TextStyle(fontSize: 13,
                fontWeight: FontWeight.w500, color: sub)),
            const SizedBox(height: 12),
          ],
          _buildProjectGrid(displayed, text, sub, blue),
        ]),
      ),
    );
  }

  // ── STATS ──
  Widget _buildStatsRow(Color blue, Color sub) {
    final total = _projects.length;
    final active = _projects
      .where((p) => p['status'] == 'active').length;
    int tasks = 0;
    for (final p in _projects) {
      final t = p['tasks'] as List?;
      if (t?.isNotEmpty == true) {
        tasks += (t![0]['count'] as int? ?? 0);
      }
    }

    return Row(children: [
      Expanded(child: _statCard(
        Icons.folder_outlined, '$total', 'Projets', blue, sub)),
      const SizedBox(width: 12),
      Expanded(child: _statCard(
        Icons.check_circle_outline, '$active',
        'Actifs', Colors.green, sub)),
      const SizedBox(width: 12),
      Expanded(child: _statCard(
        Icons.task_outlined, '$tasks',
        'Tâches', const Color(0xFFFF9800), sub)),
    ]);
  }

  Widget _statCard(IconData icon, String value,
      String label, Color color, Color sub) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.5)),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 18)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(value, style: TextStyle(fontSize: 20,
            fontWeight: FontWeight.w500, color: color)),
          Text(label, style: TextStyle(
            fontSize: 11, color: sub)),
        ]),
      ]),
    );
  }

  // ── EMPTY STATE ──
  Widget _buildEmpty(Color text, Color sub, Color blue) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dim = isDark ? FlowlyTheme.blueDim : FlowlyTheme.blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : FlowlyTheme.blue;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        const SizedBox(height: 60),
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: dim,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: light.withOpacity(0.2), width: 0.5)),
          child: Icon(Icons.folder_outlined,
            color: blue, size: 32)),
        const SizedBox(height: 16),
        Text('Aucun projet pour l\'instant',
          style: TextStyle(fontSize: 16,
            fontWeight: FontWeight.w500, color: text)),
        const SizedBox(height: 8),
        Text('Créez votre premier projet pour commencer.',
          style: TextStyle(fontSize: 13, color: sub)),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _showCreateDialog,
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Créer un projet')),
      ]),
    );
  }

  // ── PROJECT GRID ──
  Widget _buildProjectGrid(List<Map<String, dynamic>> projects, Color text, Color sub, Color blue) {
    return LayoutBuilder(builder: (context, constraints) {
      final cols = constraints.maxWidth > 800 ? 3
        : constraints.maxWidth > 500 ? 2 : 1;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.6),
        itemCount: projects.length,
        itemBuilder: (_, i) => _projectCard(projects[i], i, text, sub, blue),
      );
    });
  }

  Widget _projectCard(Map<String, dynamic> project, int index, Color text, Color sub, Color blue) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Theme.of(context).cardColor;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final dim = isDark ? FlowlyTheme.blueDim : FlowlyTheme.blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : FlowlyTheme.blue;

    final status = project['status'] ?? 'active';
    final statusColor =
      status == 'active' ? Colors.green : Colors.orange;
    final taskData = project['tasks'] as List?;
    final count = taskData?.isNotEmpty == true
      ? (taskData![0]['count'] ?? 0) : 0;

    return AnimatedCard(
      index: index,
      child: GestureDetector(
        onTap: () async {
          await Navigator.pushNamed(
            context, '/project', arguments: project);
          _loadProjects();
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 0.5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: dim,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: light.withOpacity(0.2), width: 0.5)),
                child: Icon(Icons.folder_outlined,
                  color: blue, size: 18)),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20)),
                child: Text(
                  status == 'active' ? 'Actif' : 'En pause',
                  style: TextStyle(fontSize: 11,
                    color: statusColor,
                    fontWeight: FontWeight.w500))),
            ]),
            const SizedBox(height: 14),
            Text(project['name'] ?? '',
              style: TextStyle(fontSize: 15,
                fontWeight: FontWeight.w500, color: text),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(project['description'] ?? 'Aucune description',
              style: TextStyle(fontSize: 12, color: sub),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
            const Spacer(),
            Row(children: [
              Icon(Icons.check_circle_outline,
                size: 13, color: sub),
              const SizedBox(width: 4),
              Text('$count tâche${count > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 11, color: sub)),
              const Spacer(),
              Icon(Icons.arrow_forward_ios,
                size: 11, color: sub),
            ]),
          ]),
        ),
      ),
    );
  }
}
