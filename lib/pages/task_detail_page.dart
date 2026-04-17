import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';

class TaskDetailPage extends StatefulWidget {
  final Map<String, dynamic> task;
  const TaskDetailPage({super.key, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  final supabase = Supabase.instance.client;
  final _commentCtrl = TextEditingController();
  List<Map<String, dynamic>> _comments = [];
  late Map<String, dynamic> _task;
  bool _loadingComments = true;
  bool _sendingComment = false;

  final _statusLabels = {
    'todo': 'À faire',
    'in_progress': 'En cours',
    'done': 'Terminé',
  };

  final _statusColors = {
    'todo': const Color(0xFFFF9800),
    'in_progress': FlowlyTheme.blue,
    'done': Colors.green,
  };

  final _typeColors = {
    'dev': FlowlyTheme.blue,
    'design': const Color(0xFF9C27B0),
    'admin': const Color(0xFFFF9800),
  };

  @override
  void initState() {
    super.initState();
    _task = Map<String, dynamic>.from(widget.task);
    _loadComments();
  }

  Future<void> _loadComments() async {
    final data = await supabase
        .from('comments')
        .select()
        .eq('task_id', _task['id'])
        .order('created_at');
    setState(() {
      _comments = List<Map<String, dynamic>>.from(data);
      _loadingComments = false;
    });
  }

  Future<void> _sendComment() async {
    if (_commentCtrl.text.trim().isEmpty) return;
    setState(() => _sendingComment = true);
    await supabase.from('comments').insert({
      'content': _commentCtrl.text.trim(),
      'task_id': _task['id'],
      'author_id': supabase.auth.currentUser?.id,
    });
    _commentCtrl.clear();
    await _loadComments();
    setState(() => _sendingComment = false);
  }

  Future<void> _updateStatus(String newStatus) async {
    await supabase.from('tasks')
        .update({'status': newStatus}).eq('id', _task['id']);
    setState(() => _task['status'] = newStatus);
  }

  void _showStatusPicker() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final text = Theme.of(context).colorScheme.onSurface;
    final blue = Theme.of(context).colorScheme.primary;

    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min,
          children: [
          Text('Changer le statut',
            style: TextStyle(fontSize: 16,
              fontWeight: FontWeight.w500,
              color: text)),
          const SizedBox(height: 16),
          ..._statusLabels.entries.map((e) => ListTile(
            leading: CircleAvatar(radius: 5,
              backgroundColor: _statusColors[e.key]),
            title: Text(e.value, style: TextStyle(
              fontSize: 14,
              color: _task['status'] == e.key
                ? blue
                : text,
              fontWeight: _task['status'] == e.key
                ? FontWeight.w500 : FontWeight.normal)),
            trailing: _task['status'] == e.key
              ? Icon(Icons.check, size: 16,
                  color: blue)
              : null,
            onTap: () {
              _updateStatus(e.key);
              Navigator.pop(context);
            },
          )),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    
    final status = _task['status'] ?? 'todo';
    final type = _task['type'] ?? 'dev';
    final statusColor = _statusColors[status] ?? (isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub);
    final typeColor = _typeColors[type] ?? FlowlyTheme.blue;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(children: [
        _buildTopBar(status, statusColor, type, typeColor),
        Expanded(child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 800) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Expanded(flex: 3,
                  child: _buildDetails(type, typeColor)),
                Container(width: 0.5,
                  color: border),
                Expanded(flex: 2,
                  child: _buildComments()),
              ]);
            }
            return ListView(children: [
              _buildDetails(type, typeColor),
              Divider(color: border),
              _buildComments(),
            ]);
          },
        )),
      ]),
    );
  }

  Widget _buildTopBar(String status, Color statusColor,
      String type, Color typeColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;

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
        Expanded(child: Text(_task['title'] ?? '',
          style: TextStyle(fontSize: 16,
            fontWeight: FontWeight.w500,
            color: text),
          overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: _showStatusPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: statusColor.withOpacity(0.3)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min,
              children: [
              CircleAvatar(radius: 4,
                backgroundColor: statusColor),
              const SizedBox(width: 6),
              Text(_statusLabels[status] ?? status,
                style: TextStyle(fontSize: 12,
                  color: statusColor,
                  fontWeight: FontWeight.w500)),
              const SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down,
                size: 14, color: statusColor),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildDetails(String type, Color typeColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final card = Theme.of(context).cardColor;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Text('Détails',
          style: TextStyle(fontSize: 13,
            fontWeight: FontWeight.w500,
            color: sub)),
        const SizedBox(height: 20),
        _row(Icons.label_outline, 'Type',
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(type, style: TextStyle(
              fontSize: 12, color: typeColor,
              fontWeight: FontWeight.w500)),
          ), sub),
        const SizedBox(height: 16),
        _row(Icons.timer_outlined, 'Temps',
          IconButton(
            onPressed: () => Navigator.pushNamed(
              context, '/time-tracking', arguments: _task).then((_) => _loadComments()),
            icon: Icon(Icons.timer_outlined,
              size: 18, color: sub),
            tooltip: 'Time tracking',
          ), sub),
        const SizedBox(height: 16),
        _row(Icons.flag_outlined,'Statut',
          Text(_statusLabels[_task['status']] ?? '',
            style: TextStyle(fontSize: 13,
              color: text)), sub),
        const SizedBox(height: 16),
        _row(Icons.calendar_today_outlined, 'Deadline',
          Text(_task['deadline'] ?? 'Non définie',
            style: TextStyle(fontSize: 13,
              color: _task['deadline'] == null
                ? muted
                : text)), sub),
        const SizedBox(height: 16),
        _row(Icons.person_outline, 'Assigné à',
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: dim,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: light.withOpacity(0.2), width: 0.5),
            ),
            child: Text(
              supabase.auth.currentUser?.email ?? 'Moi',
              style: TextStyle(fontSize: 12,
                color: light)),
          ), sub),
        const SizedBox(height: 28),
        Divider(color: border),
        const SizedBox(height: 20),
        Text('Description',
          style: TextStyle(fontSize: 13,
            fontWeight: FontWeight.w500,
            color: sub)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: border, width: 0.5),
          ),
          child: Text(
            _task['description'] ??
              'Aucune description pour cette tâche.',
            style: TextStyle(fontSize: 13,
              color: sub, height: 1.6)),
        ),
      ]),
    );
  }

  Widget _row(IconData icon, String label, Widget child, Color sub) {
    return Row(children: [
      Icon(icon, size: 16, color: sub),
      const SizedBox(width: 10),
      SizedBox(width: 80, child: Text(label,
        style: TextStyle(fontSize: 13,
          color: sub))),
      Flexible(child: child),
    ]);
  }

  Widget _buildComments() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    return Column(children: [
      Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        child: Row(children: [
          Icon(Icons.chat_bubble_outline,
            size: 16, color: sub),
          const SizedBox(width: 8),
          Text('Commentaires',
            style: TextStyle(fontSize: 13,
              fontWeight: FontWeight.w500,
              color: sub)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: dim,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${_comments.length}',
              style: TextStyle(fontSize: 11,
                color: light)),
          ),
        ]),
      ),
      Divider(height: 1, color: border),
      _loadingComments
        ? Padding(
            padding: const EdgeInsets.all(24),
            child: CircularProgressIndicator(
              color: blue),
          )
        : _comments.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Icon(Icons.chat_bubble_outline,
                  size: 32,
                  color: muted),
                const SizedBox(height: 8),
                Text('Aucun commentaire',
                  style: TextStyle(fontSize: 13,
                    color: muted)),
              ]),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _comments.length,
              separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
              itemBuilder: (_, i) =>
                _commentCard(_comments[i]),
            ),
      Divider(height: 1, color: border),
      _buildCommentInput(),
    ]);
  }

  Widget _commentCard(Map<String, dynamic> comment) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Theme.of(context).cardColor;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;

    final createdAt = comment['created_at'] as String?;
    String timeAgo = '';
    if (createdAt != null) {
      final dt = DateTime.tryParse(createdAt);
      if (dt != null) {
        final diff = DateTime.now().difference(dt);
        if (diff.inMinutes < 1) timeAgo = "À l'instant";
        else if (diff.inMinutes < 60)
          timeAgo = 'Il y a ${diff.inMinutes}min';
        else if (diff.inHours < 24)
          timeAgo = 'Il y a ${diff.inHours}h';
        else timeAgo = 'Il y a ${diff.inDays}j';
      }
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(children: [
          Container(width: 28, height: 28,
            decoration: BoxDecoration(
              color: dim,
              shape: BoxShape.circle,
              border: Border.all(
                color: light.withOpacity(0.2), width: 0.5),
            ),
            child: Center(child: Text('M',
              style: TextStyle(fontSize: 12,
                color: light,
                fontWeight: FontWeight.w500)))),
          const SizedBox(width: 8),
          Expanded(child: Text('Moi',
            style: TextStyle(fontSize: 12,
              fontWeight: FontWeight.w500,
              color: text))),
          Text(timeAgo, style: TextStyle(
            fontSize: 11, color: sub)),
        ]),
        const SizedBox(height: 10),
        Text(comment['content'] ?? '',
          style: TextStyle(fontSize: 13,
            height: 1.5, color: text)),
      ]),
    );
  }

  Widget _buildCommentInput() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final text = Theme.of(context).colorScheme.onSurface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;

    return Container(
      padding: const EdgeInsets.all(16),
      color: surface,
      child: Row(children: [
        Container(width: 28, height: 28,
          decoration: BoxDecoration(
            color: dim,
            shape: BoxShape.circle,
            border: Border.all(
              color: light.withOpacity(0.2), width: 0.5),
          ),
          child: Center(child: Text('M',
            style: TextStyle(fontSize: 12,
              color: light,
              fontWeight: FontWeight.w500)))),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _commentCtrl,
            style: TextStyle(
              color: text),
            decoration: InputDecoration(
              hintText: 'Ajouter un commentaire...',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(
                  color: border)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide(
                  color: border)),
            ),
            onSubmitted: (_) => _sendComment(),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _sendingComment ? null : _sendComment,
          child: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: _sendingComment
                ? border
                : blue,
              shape: BoxShape.circle,
            ),
            child: _sendingComment
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.send_rounded,
                  size: 16, color: Colors.white),
          ),
        ),
      ]),
    );
  }
}