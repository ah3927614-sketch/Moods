import 'package:flutter/material.dart';
import '../data/ahadees_data.dart';
import '../models/mood_model.dart';
import '../theme/app_theme.dart';

class LogsScreen extends StatefulWidget {
  final List<MoodLogEntry> logs;
  final ValueChanged<MoodLogEntry> onAddLog;
  final ValueChanged<String> onDeleteLog;

  const LogsScreen({
    super.key,
    required this.logs,
    required this.onAddLog,
    required this.onDeleteLog,
  });

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final TextEditingController _noteController = TextEditingController();
  MoodInfo _selectedMood = appMoods.first;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _saveLog() {
    final text = _noteController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a short note first')),
      );
      return;
    }
    final entry = MoodLogEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      moodKey: _selectedMood.key,
      note: text,
      createdAt: DateTime.now(),
    );
    widget.onAddLog(entry);
    _noteController.clear();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daily log saved')),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $hour:$min $amPm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Daily Mood Logs', style: AppTheme.uiTitle(20)),
      ),
      body: Column(
        children: [
          // Composer Card
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: _selectedMood.accentColor.withOpacity(0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'How are you feeling today?',
                  style: AppTheme.uiTitle(15),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: appMoods.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final m = appMoods[index];
                      final selected = m.key == _selectedMood.key;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedMood = m),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? m.accentColor.withOpacity(0.25)
                                : Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected ? m.accentColor : Colors.white24,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(m.icon,
                                  size: 14,
                                  color: selected
                                      ? m.accentColor
                                      : Colors.white60),
                              const SizedBox(width: 5),
                              Text(
                                m.englishName,
                                style: AppTheme.uiTitle(
                                  12,
                                  color:
                                      selected ? Colors.white : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  minLines: 2,
                  style: AppTheme.uiBody(14, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Write your daily thoughts, gratitude, or dua...',
                    hintStyle: AppTheme.uiBody(13.5, color: Colors.white38),
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _saveLog,
                  icon: const Icon(Icons.add_task_rounded, size: 18),
                  label: Text('Save Entry',
                      style: AppTheme.uiTitle(14, color: Colors.black)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedMood.accentColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Logs List
          Expanded(
            child: widget.logs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_note_rounded,
                              size: 60, color: Colors.white.withOpacity(0.25)),
                          const SizedBox(height: 12),
                          Text(
                            'No daily logs yet',
                            style: AppTheme.uiTitle(16, color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Record how you feel each day to track your emotional & spiritual journey.',
                            textAlign: TextAlign.center,
                            style: AppTheme.uiBody(13.5, color: Colors.white54),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: widget.logs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final log = widget.logs[index];
                      final mood = appMoods.firstWhere(
                        (m) => m.key == log.moodKey,
                        orElse: () => appMoods.first,
                      );
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: mood.accentColor.withOpacity(0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: mood.accentColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(mood.icon,
                                          size: 13, color: mood.accentColor),
                                      const SizedBox(width: 5),
                                      Text(
                                        mood.englishName,
                                        style: AppTheme.uiTitle(
                                          12,
                                          color: mood.accentColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatDate(log.createdAt),
                                    style: AppTheme.uiBody(11.5,
                                        color: Colors.white54),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      size: 19, color: Colors.white54),
                                  onPressed: () => widget.onDeleteLog(log.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              log.note,
                              style: AppTheme.uiBody(14,
                                  color: Colors.white.withOpacity(0.9)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
