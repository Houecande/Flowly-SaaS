import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';
import '../widgets/animated_card.dart';

class ProjectPage extends StatefulWidget {
  final Map<String, dynamic> project;
  const ProjectPage({super.key, required this.project});

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  final supabase = Supabase.instance.client;
  Map<String, List<Map<String, dynamic>>> _columns = {
    'todo': [], 'in_progress': [], 'done': [],
  };
  bool _loading = true;

  final _columnLabels = {
    'todo': 'À faire',
    'in_progress': 'En cours',
    'done': 'Terminé',
  };

  final _columnColors = {
    'todo': const Color(0xFFFF9800),
    'in_progress': FlowlyTheme.blue,
    'done': Colors.green,
  };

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
    final Map<String, List<Map<String, dynamic>>> columns = {
      'todo': [], 'in_progress': [], 'done': [],
    };
    for (final task in data) {
      final status = task['status'] ?? 'todo';
      if (columns.containsKey(status)) {
        columns[status]!.add(task);
      }
    }
    setState(() { _columns = columns; _loading = false; });
  }

  Future<void> _createTask(String title, String type,
      String? deadline) async {
    await supabase.from('tasks').insert({
      'title': title,
      'status': 'todo',
      'type': type,
      'project_id': widget.project['id'],
      'assigned_to': supabase.auth.currentUser?.id,
      if (deadline != null) 'deadline': deadline,
    });
    _loadTasks();
  }

  void _showCreateTask() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;
    final card = Theme.of(context).cardColor;

    final titleCtrl = TextEditingController();
    String selectedType = 'dev';
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: border, width: 0.5)),
          title: Text('Nouvelle tâche',
            style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.w500,
              color: text)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            TextField(
              controller: titleCtrl,
              autofocus: true,
              style: TextStyle(color: text),
              decoration: const InputDecoration(
                hintText: 'Titre de la tâche'),
            ),
            const SizedBox(height: 16),
            Text('Type',
              style: TextStyle(fontSize: 13,
                fontWeight: FontWeight.w500,
                color: sub)),
            const SizedBox(height: 8),
            Row(children: ['dev', 'design', 'admin']
              .map((type) {
              final icons = {
                'dev': Icons.code,
                'design': Icons.brush_outlined,
                'admin': Icons.admin_panel_settings_outlined,
              };
              final selected = selectedType == type;
              return Expanded(child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setS(() => selectedType = type),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                        ? FlowlyTheme.blue.withOpacity(0.1)
                        : card,
                      border: Border.all(
                        color: selected
                          ? FlowlyTheme.blue
                          : border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(children: [
                      Icon(icons[type], size: 18,
                        color: selected
                          ? FlowlyTheme.blue
                          : sub),
                      const SizedBox(height: 4),
                      Text(type, style: TextStyle(
                        fontSize: 11,
                        color: selected
                          ? FlowlyTheme.blue
                          : sub)),
                    ]),
                  ),
                ),
              ));
            }).toList()),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(
                    const Duration(days: 365)),
                );
                if (picked != null) {
                  setS(() => selectedDate = picked);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: card,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(children: [
                  Icon(Icons.calendar_today_outlined,
                    size: 16,
                    color: sub),
                  const SizedBox(width: 8),
                  Text(
                    selectedDate == null
                      ? 'Deadline (optionnel)'
                      : '${selectedDate!.day}/'
                        '${selectedDate!.month}/'
                        '${selectedDate!.year}',
                    style: TextStyle(fontSize: 13,
                      color: selectedDate == null
                        ? muted
                        : text)),
                ]),
              ),
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Annuler',
                style: TextStyle(color: sub)),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.isNotEmpty) {
                  _createTask(
                    titleCtrl.text,
                    selectedType,
                    selectedDate != null
                      ? '${selectedDate!.year}-'
                        '${selectedDate!.month.toString().padLeft(2, '0')}-'
                        '${selectedDate!.day.toString().padLeft(2, '0')}'
                      : null,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(children: [
        _buildTopBar(),
        Expanded(child: _loading
          ? Center(child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary))
          : _buildKanban()),
      ]),
    );
  }

  Widget _buildTopBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final dim = isDark ? FlowlyTheme.blueDim : FlowlyTheme.blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : FlowlyTheme.blue;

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
              color: light.withOpacity(0.2), width: 0.5),
          ),
          child: Icon(Icons.folder_outlined,
            color: light, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(widget.project['name'] ?? '',
            style: TextStyle(fontSize: 15,
              fontWeight: FontWeight.w500,
              color: text)),
          Text(widget.project['description'] ??
            'Aucune description',
            style: TextStyle(fontSize: 12,
              color: sub)),
        ])),
        OutlinedButton.icon(
          onPressed: () => Navigator.pushNamed(
            context,
            '/client-portal',
            arguments: widget.project,
          ),
          icon: const Icon(Icons.people_outline, size: 16),
          label: const Text('Portail client'),
          style: OutlinedButton.styleFrom(
            foregroundColor: light,
            side: BorderSide(color: border, width: 0.5),
            padding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          onPressed: _showCreateTask,
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Nouvelle tâche'),
        ),
      ]),
    );
  }

  Widget _buildKanban() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 700;
        if (isDesktop) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _columns.entries.map((e) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _buildColumn(e.key, e.value),
              ),
            )).toList(),
          );
        }
        return ListView(
          children: _columns.entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildColumn(e.key, e.value),
          )).toList(),
        );
      }),
    );
  }

  Widget _buildColumn(String status,
      List<Map<String, dynamic>> tasks) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    final color = _columnColors[status]!;
    final label = _columnLabels[status]!;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(width: 8, height: 8,
              decoration: BoxDecoration(
                color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w500,
              color: text)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${tasks.length}',
                style: TextStyle(fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w500)),
            ),
          ]),
        ),
        const Divider(height: 1),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text('Aucune tâche',
                style: TextStyle(fontSize: 12,
                  color: muted)),
            ),
          ),
        ...tasks.asMap().entries.map((e) =>
          _buildTaskCard(e.value, status, e.key)),
        Padding(
          padding: const EdgeInsets.all(12),
          child: GestureDetector(
            onTap: _showCreateTask,
            child: Row(children: [
              Icon(Icons.add, size: 14,
                color: muted),
              const SizedBox(width: 6),
              Text('Ajouter une tâche',
                style: TextStyle(fontSize: 12,
                  color: muted)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task,
      String currentStatus, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Theme.of(context).cardColor;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    final type = task['type'] ?? 'dev';
    final typeColors = {
      'dev': FlowlyTheme.blue,
      'design': const Color(0xFF9C27B0),
      'admin': const Color(0xFFFF9800),
    };
    final typeColor = typeColors[type] ?? FlowlyTheme.blue;

    return AnimatedCard(
      index: index,
      delay: const Duration(milliseconds: 100),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(
          context,
          '/task-detail',
          arguments: task,
        ).then((_) => _loadTasks()),
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: border, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(type, style: TextStyle(
                fontSize: 10, color: typeColor,
                fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 8),
            Text(task['title'] ?? '',
              style: TextStyle(fontSize: 13,
                fontWeight: FontWeight.w500,
                color: text)),
            if (task['deadline'] != null) ...[
              const SizedBox(height: 6),
              Row(children: [
                Icon(Icons.calendar_today_outlined,
                  size: 11,
                  color: sub),
                const SizedBox(width: 4),
                Text(task['deadline'],
                  style: TextStyle(fontSize: 11,
                    color: sub)),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}