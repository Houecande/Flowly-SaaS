import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme.dart';

class TimeTrackingPage extends StatefulWidget {
  final Map<String, dynamic>? task;
  final Map<String, dynamic>? project;
  const TimeTrackingPage({super.key, this.task, this.project});

  @override
  State<TimeTrackingPage> createState() =>
    _TimeTrackingPageState();
}

class _TimeTrackingPageState extends State<TimeTrackingPage> {
  final supabase = Supabase.instance.client;

  bool _isRunning = false;
  int _elapsed = 0;
  DateTime? _startedAt;
  Timer? _timer;
  List<Map<String, dynamic>> _entries = [];
  bool _loading = true;

  // Fuseau horaire local automatique
  final _tz = DateTime.now().timeZoneOffset;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Convertit UTC → heure locale automatique
  DateTime _toLocal(String utcString) {
    final dt = DateTime.parse(utcString).toUtc();
    return dt.add(_tz);
  }

  String _formatDate(String utcString) {
    final local = _toLocal(utcString);
    final now = DateTime.now();
    final diff = now.difference(local);

    String prefix;
    if (diff.inDays == 0) prefix = "Aujourd'hui";
    else if (diff.inDays == 1) prefix = 'Hier';
    else prefix = DateFormat('dd/MM/yyyy').format(local);

    return '$prefix à ${DateFormat('HH:mm').format(local)}';
  }

  String _tzLabel() {
    final offset = _tz.inHours;
    final sign = offset >= 0 ? '+' : '-';
    return 'UTC$sign${offset.abs()} — ${DateTime.now().timeZoneName}';
  }

  Future<void> _loadEntries() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    var query = supabase
        .from('time_entries')
        .select('*, tasks(title), projects(name)')
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(50);

    if (widget.task != null) {
      query = supabase
          .from('time_entries')
          .select('*, tasks(title), projects(name)')
          .eq('user_id', user.id)
          .eq('task_id', widget.task!['id'])
          .order('created_at', ascending: false)
          .limit(50);
    } else if (widget.project != null) {
      query = supabase
          .from('time_entries')
          .select('*, tasks(title), projects(name)')
          .eq('user_id', user.id)
          .eq('project_id', widget.project!['id'])
          .order('created_at', ascending: false)
          .limit(50);
    }

    final data = await query;
    setState(() {
      _entries = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
      _startedAt = DateTime.now().toUtc();
      _elapsed = 0;
    });
    _timer = Timer.periodic(
      const Duration(seconds: 1), (_) {
      setState(() => _elapsed++);
    });
  }

  Future<void> _stopTimer() async {
    _timer?.cancel();
    final stoppedAt = DateTime.now().toUtc();
    setState(() => _isRunning = false);

    final user = supabase.auth.currentUser;
    if (user == null || _startedAt == null) return;

    await supabase.from('time_entries').insert({
      'task_id': widget.task?['id'],
      'project_id': widget.project?['id'] ??
        widget.task?['project_id'],
      'user_id': user.id,
      'started_at': _startedAt!.toIso8601String(),
      'stopped_at': stoppedAt.toIso8601String(),
      'duration_seconds': _elapsed,
    });

    setState(() {
      _elapsed = 0;
      _startedAt = null;
    });
    _loadEntries();
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _elapsed = 0;
      _startedAt = null;
    });
  }

  Future<void> _deleteEntry(String id) async {
    await supabase.from('time_entries').delete().eq('id', id);
    _loadEntries();
  }

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:'
      '${s.toString().padLeft(2, '0')}';
  }

  int get _totalSeconds => _entries.fold(0,
    (sum, e) => sum + (e['duration_seconds'] as int? ?? 0));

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
                  constraints: const BoxConstraints(
                    maxWidth: 640),
                  child: Column(children: [
                    _buildTzBadge(),
                    const SizedBox(height: 20),
                    _buildChrono(),
                    const SizedBox(height: 20),
                    _buildTotalCard(),
                    const SizedBox(height: 20),
                    _buildEntriesList(),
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

    final title = widget.task != null
      ? 'Temps — ${widget.task!['title']}'
      : widget.project != null
        ? 'Temps — ${widget.project!['name']}'
        : 'Time tracking';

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
          child: Icon(Icons.timer_outlined,
            color: blue, size: 16)),
        const SizedBox(width: 12),
        Expanded(child: Text(title,
          style: TextStyle(fontSize: 15,
            fontWeight: FontWeight.w500, color: text),
          overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  Widget _buildTzBadge() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: dim,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: blue.withOpacity(0.2), width: 0.5)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.language, size: 12, color: light),
        const SizedBox(width: 6),
        Text(_tzLabel(), style: TextStyle(
          fontSize: 11, color: light)),
      ]),
    );
  }

  Widget _buildChrono() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isRunning ? blue : border,
          width: _isRunning ? 1 : 0.5)),
      child: Column(children: [
        if (widget.task != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: dim,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: blue.withOpacity(0.2), width: 0.5)),
            child: Text(widget.task!['title'] ?? '',
              style: TextStyle(
                fontSize: 12, color: light)),
          ),
          const SizedBox(height: 24),
        ],

        Text(
          _formatDuration(_elapsed),
          style: TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w300,
            color: _isRunning ? light : text,
            fontFeatures: const [FontFeature.tabularFigures()]),
        ),

        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center,
          children: [
          if (_isRunning) ...[
            Container(
              width: 6, height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFE24B4A),
                shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Text(
            _isRunning
              ? 'En cours — démarré à '
                '${_startedAt != null ? DateFormat('HH:mm').format(_toLocal(_startedAt!.toIso8601String())) : ''}'
              : 'Prêt à démarrer',
            style: TextStyle(fontSize: 12,
              color: _isRunning ? light : sub)),
        ]),

        const SizedBox(height: 32),

        Row(mainAxisAlignment: MainAxisAlignment.center,
          children: [
          if (_isRunning)
            ElevatedButton.icon(
              onPressed: _stopTimer,
              icon: const Icon(Icons.stop_rounded, size: 18),
              label: const Text('Arrêter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE24B4A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              ),
            )
          else ...[
            ElevatedButton.icon(
              onPressed: _startTimer,
              icon: const Icon(Icons.play_arrow_rounded,
                size: 18),
              label: const Text('Démarrer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              ),
            ),
            if (_elapsed > 0) ...[
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: sub,
                  side: BorderSide(
                    color: border, width: 0.5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ],
        ]),
      ]),
    );
  }

  Widget _buildTotalCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final blue = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.5)),
      child: Row(children: [
        Expanded(child: _totalStat(
          'Total', _formatDuration(_totalSeconds),
          Icons.timer_outlined, blue)),
        Container(width: 0.5, height: 40, color: border),
        Expanded(child: _totalStat(
          'Sessions', '${_entries.length}',
          Icons.repeat, Colors.green)),
        Container(width: 0.5, height: 40, color: border),
        Expanded(child: _totalStat(
          'Moyenne',
          _entries.isEmpty ? '--'
            : _formatDuration(
                _totalSeconds ~/ _entries.length),
          Icons.analytics_outlined,
          const Color(0xFFFF9800))),
      ]),
    );
  }

  Widget _totalStat(String label, String value,
      IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    return Column(children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(fontSize: 16,
        fontWeight: FontWeight.w500, color: color)),
      const SizedBox(height: 2),
      Text(label, textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11, color: sub)),
    ]);
  }

  Widget _buildEntriesList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
        Text('Sessions',
          style: TextStyle(fontSize: 15,
            fontWeight: FontWeight.w500, color: text)),
        Text('${_entries.length} enregistrée${_entries.length > 1 ? 's' : ''}',
          style: TextStyle(fontSize: 12, color: sub)),
      ]),
      const SizedBox(height: 16),
      if (_entries.isEmpty)
        _buildEmptyEntries()
      else
        ..._entries.map((e) => _entryCard(e)),
    ]);
  }

  Widget _buildEmptyEntries() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.5)),
      child: Column(children: [
        Icon(Icons.timer_off_outlined, size: 32,
          color: muted),
        const SizedBox(height: 8),
        Text('Aucune session enregistrée',
          style: TextStyle(fontSize: 13,
            color: muted)),
      ]),
    );
  }

  Widget _entryCard(Map<String, dynamic> entry) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Theme.of(context).cardColor;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;
    final blue = Theme.of(context).colorScheme.primary;
    final dim = isDark ? FlowlyTheme.blueDim : blue.withOpacity(0.08);
    final light = isDark ? FlowlyTheme.blueLight : blue;
    final muted = isDark ? FlowlyTheme.darkTextMuted : FlowlyTheme.lightTextMuted;

    final duration = entry['duration_seconds'] as int? ?? 0;
    final startedAt = entry['started_at'] as String?;
    final taskTitle = entry['tasks']?['title'] as String?;
    final projectName = entry['projects']?['name'] as String?;
    final dateStr = startedAt != null
      ? _formatDate(startedAt) : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 0.5)),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: dim,
            borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.timer_outlined,
            color: blue, size: 18)),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          if (taskTitle != null)
            Text(taskTitle, style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w500,
              color: text)),
          if (projectName != null)
            Text(projectName, style: TextStyle(
              fontSize: 11, color: sub)),
          const SizedBox(height: 4),
          Text(dateStr, style: TextStyle(
            fontSize: 11, color: muted)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end,
          children: [
          Text(_formatDuration(duration),
            style: TextStyle(fontSize: 16,
              fontWeight: FontWeight.w500, color: light)),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => _showDeleteConfirm(entry['id']),
            child: Icon(Icons.delete_outline,
              size: 16, color: muted)),
        ]),
      ]),
    );
  }

  void _showDeleteConfirm(String id) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final border = Theme.of(context).dividerTheme.color ?? (isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder);
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 0.5)),
        title: Text('Supprimer cette session ?',
          style: TextStyle(fontSize: 16,
            fontWeight: FontWeight.w500, color: text)),
        content: Text('Cette action est irréversible.',
          style: TextStyle(fontSize: 13, color: sub)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler',
              style: TextStyle(color: sub))),
          ElevatedButton(
            onPressed: () {
              _deleteEntry(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE24B4A),
              foregroundColor: Colors.white),
            child: const Text('Supprimer')),
        ],
      ),
    );
  }
}