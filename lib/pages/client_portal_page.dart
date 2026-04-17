import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';

class ClientPortalPage extends StatefulWidget {
  final Map<String, dynamic> project;
  const ClientPortalPage({super.key, required this.project});

  @override
  State<ClientPortalPage> createState() =>
    _ClientPortalPageState();
}

class _ClientPortalPageState extends State<ClientPortalPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final data = await supabase
        .from('tasks')
        .select()
        .eq('project_id', widget.project['id'])
        .order('created_at');
    setState(() {
      _tasks = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  int get _todoCount =>
    _tasks.where((t) => t['status'] == 'todo').length;
  int get _inProgressCount =>
    _tasks.where((t) => t['status'] == 'in_progress').length;
  int get _doneCount =>
    _tasks.where((t) => t['status'] == 'done').length;
  double get _progress =>
    _tasks.isEmpty ? 0 : _doneCount / _tasks.length;
  String get _portalLink =>
    'flowly.app/portal/${widget.project['id']}';

  void _copyLink() {
    final blue = Theme.of(context).colorScheme.primary;
    Clipboard.setData(ClipboardData(text: _portalLink));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Lien copié !'),
      backgroundColor: blue,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8)),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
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
                  constraints:
                    const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment:
                      CrossAxisAlignment.start,
                    children: [
                    _buildShareCard(),
                    const SizedBox(height: 24),
                    _buildProgressCard(),
                    const SizedBox(height: 24),
                    _buildStatsRow(),
                    const SizedBox(height: 24),
                    _buildTaskList(),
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
          color: border, width: 0.5)),
      ),
      child: Row(children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios,
            size: 16, color: sub),
        ),
        const SizedBox(width: 8),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: dim,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: blue.withOpacity(0.2), width: 0.5),
          ),
          child: Icon(Icons.people_outline,
            color: blue, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text('Portail — ${widget.project['name']}',
            style: TextStyle(fontSize: 15,
              fontWeight: FontWeight.w500,
              color: text)),
          Text('Vue partageable avec votre client',
            style: TextStyle(fontSize: 12,
              color: sub)),
        ])),
      ]),
    );
  }

  Widget _buildShareCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dim,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: blue.withOpacity(0.2), width: 0.5),
      ),
      child: Row(children: [
        Icon(Icons.link,
          color: light, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text('Lien de partage client',
            style: TextStyle(fontSize: 13,
              fontWeight: FontWeight.w500,
              color: light)),
          const SizedBox(height: 4),
          Text(_portalLink,
            style: TextStyle(fontSize: 12,
              color: sub)),
        ])),
        ElevatedButton.icon(
          onPressed: _copyLink,
          icon: const Icon(Icons.copy, size: 14),
          label: const Text('Copier'),
        ),
      ]),
    );
  }

  Widget _buildProgressCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;
    final card = Theme.of(context).cardColor;

    final percent = (_progress * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
          Text('Avancement global',
            style: TextStyle(fontSize: 15,
              fontWeight: FontWeight.w500,
              color: text)),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: percent == 100
                ? Colors.green.withOpacity(0.15)
                : dim,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('$percent%',
              style: TextStyle(fontSize: 14,
                fontWeight: FontWeight.w500,
                color: percent == 100
                  ? Colors.green
                  : light)),
          ),
        ]),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: isDark ? FlowlyTheme.darkCard : FlowlyTheme.lightCard,
            valueColor: AlwaysStoppedAnimation<Color>(
              percent == 100
                ? Colors.green : blue),
            minHeight: 10,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          percent == 100
            ? '🎉 Projet terminé !'
            : '$_doneCount tâche${_doneCount > 1 ? 's' : ''}'
              ' terminée${_doneCount > 1 ? 's' : ''}'
              ' sur ${_tasks.length}',
          style: TextStyle(fontSize: 12,
            color: sub)),
      ]),
    );
  }

  Widget _buildStatsRow() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blue = Theme.of(context).colorScheme.primary;

    return LayoutBuilder(builder: (context, constraints) {
      final isDesktop = constraints.maxWidth > 500;
      final stats = [
        {'label': 'À faire', 'value': '$_todoCount',
          'color': const Color(0xFFFF9800),
          'icon': Icons.radio_button_unchecked},
        {'label': 'En cours', 'value': '$_inProgressCount',
          'color': blue,
          'icon': Icons.timelapse},
        {'label': 'Terminé', 'value': '$_doneCount',
          'color': Colors.green,
          'icon': Icons.check_circle_outline},
      ];

      if (isDesktop) {
        return Row(children: stats.asMap().entries.map((e) =>
          Expanded(child: Padding(
            padding: EdgeInsets.only(
              right: e.key < stats.length - 1 ? 12 : 0),
            child: _statCard(e.value),
          ))
        ).toList());
      }
      return Column(children: stats.map((s) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _statCard(s),
      )).toList());
    });
  }

  Widget _statCard(Map<String, dynamic> stat) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    final color = stat['color'] as Color;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border, width: 0.5),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(stat['icon'] as IconData,
            color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(stat['value'] as String,
            style: TextStyle(fontSize: 24,
              fontWeight: FontWeight.w500, color: color)),
          Text(stat['label'] as String,
            style: TextStyle(fontSize: 12,
              color: sub)),
        ]),
      ]),
    );
  }

  Widget _buildTaskList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;

    final groups = {
      'done': _tasks
        .where((t) => t['status'] == 'done').toList(),
      'in_progress': _tasks
        .where((t) => t['status'] == 'in_progress').toList(),
      'todo': _tasks
        .where((t) => t['status'] == 'todo').toList(),
    };
    final labels = {
      'done': 'Terminées',
      'in_progress': 'En cours',
      'todo': 'À faire',
    };
    final colors = {
      'done': Colors.green,
      'in_progress': blue,
      'todo': const Color(0xFFFF9800),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      Text('Détail des tâches',
        style: TextStyle(fontSize: 15,
          fontWeight: FontWeight.w500,
          color: text)),
      const SizedBox(height: 16),
      if (_tasks.isEmpty)
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: border, width: 0.5),
          ),
          child: Center(child: Text(
            'Aucune tâche dans ce projet.',
            style: TextStyle(
              color: sub))),
        ),
      ...groups.entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              CircleAvatar(radius: 4,
                backgroundColor: colors[e.key]),
              const SizedBox(width: 8),
              Text(labels[e.key]!,
                style: TextStyle(fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: colors[e.key])),
              const SizedBox(width: 8),
              Text('(${e.value.length})',
                style: TextStyle(fontSize: 12,
                  color: sub)),
            ]),
          ),
          ...e.value.map((task) =>
            _clientTaskCard(task, colors[e.key]!)),
          const SizedBox(height: 16),
        ])),
    ]);
  }

  Widget _clientTaskCard(
      Map<String, dynamic> task, Color statusColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Theme.of(context).cardColor;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final blue = Theme.of(context).colorScheme.primary;

    final type = task['type'] ?? 'dev';
    final typeColors = {
      'dev': blue,
      'design': const Color(0xFF9C27B0),
      'admin': const Color(0xFFFF9800),
    };
    final typeColor = typeColors[type] ?? blue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: border, width: 0.5),
      ),
      child: Row(children: [
        Container(width: 8, height: 8,
          decoration: BoxDecoration(
            color: statusColor, shape: BoxShape.circle)),
        const SizedBox(width: 12),
        Expanded(child: Text(task['title'] ?? '',
          style: TextStyle(fontSize: 13,
            fontWeight: FontWeight.w500,
            color: text))),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: typeColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(type, style: TextStyle(
            fontSize: 11, color: typeColor,
            fontWeight: FontWeight.w500)),
        ),
      ]),
    );
  }
}