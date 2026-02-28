import 'package:flutter/material.dart';

import '../models/support_engine.dart';
import '../services/app_state_service.dart';
import 'trusted_contact_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    this.onNavigateToTab,
  });

  /// Called with tab index: 1 = Check-In, 2 = Support.
  final ValueChanged<int>? onNavigateToTab;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final _appState = AppStateService();
  Mood? _lastMood;
  DateTime? _lastMoodAt;
  TrustedContact? _contact;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mood = await _appState.getLastMood();
    final moodAt = await _appState.getLastMoodAt();
    final contact = await _appState.getTrustedContact();
    if (mounted) {
      setState(() {
        _lastMood = mood;
        _lastMoodAt = moodAt;
        _contact = contact;
      });
    }
  }

  String _formatLastUpdated(DateTime at) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final atDate = DateTime(at.year, at.month, at.day);
    if (atDate == today) {
      return 'Today at ${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    }
    final yesterday = today.subtract(const Duration(days: 1));
    if (atDate == yesterday) {
      return 'Yesterday at ${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    }
    return '${at.month}/${at.day} at ${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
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
        return '😔';
      case Mood.urgent:
        return '🆘';
    }
  }

  /// Fake weekly data for demo (7 bars).
  static const _weeklyHeights = [0.4, 0.6, 0.3, 0.8, 0.5, 0.7, 0.5];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How are you feeling today?',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your wellness dashboard',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildMoodCard(context),
                const SizedBox(height: 16),
                _buildWeeklyTrendCard(context),
                const SizedBox(height: 16),
                _buildTrustedContactCard(context),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => widget.onNavigateToTab?.call(1),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Check In'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => widget.onNavigateToTab?.call(2),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Get Support Message'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMoodCard(BuildContext context) {
    final hasMood = _lastMood != null && _lastMoodAt != null;
    final color = hasMood ? _moodColor(_lastMood!) : Colors.grey.shade200;
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: color,
      child: InkWell(
        onTap: () => widget.onNavigateToTab?.call(1),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: hasMood
              ? Row(
                  children: [
                    Text(
                      _moodEmoji(_lastMood!),
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current mood: ${_moodLabel(_lastMood!)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Last updated ${_formatLastUpdated(_lastMoodAt!)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                )
              : Column(
                  children: [
                    Text(
                      'Tap below to check in',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Share how you\'re feeling',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildWeeklyTrendCard(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This Week',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final h = _weeklyHeights[i];
                  return Container(
                    width: 24,
                    height: 60 * h,
                    decoration: BoxDecoration(
                      color: [
                        Colors.blue.shade300,
                        Colors.green.shade300,
                        Colors.amber.shade300,
                        Colors.orange.shade300,
                        Colors.teal.shade300,
                        Colors.indigo.shade300,
                        Colors.cyan.shade300,
                      ][i],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrustedContactCard(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const TrustedContactScreen(),
            ),
          );
          _load();
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _contact == null
              ? Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.person_add),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Add someone you trust'),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                )
              : Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        _contact!.initial,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _contact!.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _contact!.relationship,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
        ),
      ),
    );
  }
}
