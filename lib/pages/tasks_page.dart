import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';
import '../widgets/animated_card.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    final data = await supabase
        .from('tasks')
        .select('*, projects(name)')
        .eq('assigned_to', user.id)
        .order('created_at', ascending: false);
    setState(() {
      _tasks = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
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
          : _buildTaskList()),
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
          child: Icon(Icons.check_circle_outline,
            color: blue, size: 16)),
        const SizedBox(width: 12),
        Text('Mes tâches', style: TextStyle(
          fontSize: 15, fontWeight: FontWeight.w500,
          color: text)),
      ]),
    );
  }

  Widget _buildTaskList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    if (_tasks.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
          children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: dim,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: blue.withOpacity(0.2), width: 0.5)),
            child: Icon(Icons.check_circle_outline,
              color: blue, size: 32)),
          const SizedBox(height: 16),
          Text('Aucune tâche assignée',
            style: TextStyle(fontSize: 16,
              fontWeight: FontWeight.w500, color: text)),
          const SizedBox(height: 8),
          Text('Toutes vos tâches apparaîtront ici.',
            style: TextStyle(fontSize: 13, color: sub)),
        ]),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _tasks.length,
      itemBuilder: (_, i) => _taskCard(_tasks[i], i),
    );
  }

  Widget _taskCard(Map<String, dynamic> task, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Theme.of(context).cardColor;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    final status = task['status'] ?? 'todo';
    final statusColor = status == 'done'
      ? Colors.green : status == 'in_progress'
        ? FlowlyTheme.blue : Colors.orange;
    final projectName = task['projects']?['name'] ?? 'Sans projet';

    return AnimatedCard(
      index: index,
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(
          context, '/task-detail', arguments: task).then((_) => _loadTasks()),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 0.5)),
          child: Row(children: [
            Container(
              width: 4, height: 32,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(task['title'] ?? '',
                style: TextStyle(fontSize: 14,
                  fontWeight: FontWeight.w500, color: text)),
              const SizedBox(height: 4),
              Text(projectName, style: TextStyle(
                fontSize: 11, color: sub)),
            ])),
            const SizedBox(width: 12),
            Icon(Icons.arrow_forward_ios, size: 12, color: sub),
          ]),
        ),
      ),
    );
  }
}