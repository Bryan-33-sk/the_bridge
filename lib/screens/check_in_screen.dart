import 'package:flutter/material.dart';

import '../models/support_engine.dart';
import '../services/app_state_service.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({
    super.key,
    this.onMoodSaved,
  });

  /// Called after mood is saved; e.g. switch back to Home tab.
  final VoidCallback? onMoodSaved;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _appState = AppStateService();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectMood(Mood mood) async {
    await _appState.saveMood(mood, note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mood saved')),
    );
    widget.onMoodSaved?.call();
  }

  String _moodLabel(Mood mood) {
    switch (mood) {
      case Mood.good:
        return 'Good';
      case Mood.okay:
        return 'Okay';
      case Mood.struggling:
        return 'Struggling';
      case Mood.urgent:
        return 'Need Support';
    }
  }

  String _moodEmoji(Mood mood) {
    switch (mood) {
      case Mood.good:
        return '😊';
      case Mood.okay:
        return '😐';
      case Mood.struggling:
        return '⚠️';
      case Mood.urgent:
        return '🚨';
    }
  }

  Color _moodColor(Mood mood) {
    switch (mood) {
      case Mood.good:
        return Colors.green.shade100;
      case Mood.okay:
        return Colors.amber.shade100;
      case Mood.struggling:
        return Colors.orange.shade200;
      case Mood.urgent:
        return Colors.red.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                'How are you feeling right now?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 24),
              ...Mood.values.map((mood) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _MoodButton(
                    mood: mood,
                    emoji: _moodEmoji(mood),
                    label: _moodLabel(mood),
                    color: _moodColor(mood),
                    onTap: () => _selectMood(mood),
                  ),
                );
              }),
              const SizedBox(height: 24),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Add a note (optional)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodButton extends StatefulWidget {
  const _MoodButton({
    required this.mood,
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final Mood mood;
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_MoodButton> createState() => _MoodButtonState();
}

class _MoodButtonState extends State<_MoodButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scale = Tween<double>(begin: 1, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    _controller.forward();
    await Future.delayed(const Duration(milliseconds: 80));
    if (mounted) _controller.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Material(
        color: widget.color,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: _onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Row(
              children: [
                Text(
                  widget.emoji,
                  style: const TextStyle(fontSize: 40),
                ),
                const SizedBox(width: 16),
                Text(
                  widget.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
