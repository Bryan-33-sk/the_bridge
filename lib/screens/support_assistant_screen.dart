import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/support_engine.dart';
import '../services/app_state_service.dart';
import '../services/support_message_service.dart';

class SupportAssistantScreen extends StatefulWidget {
  const SupportAssistantScreen({super.key});

  @override
  State<SupportAssistantScreen> createState() => _SupportAssistantScreenState();
}

class _SupportAssistantScreenState extends State<SupportAssistantScreen> {
  final _appState = AppStateService();
  final _supportService = SupportMessageService();
  final _situationController = TextEditingController();

  Mood? _lastMood;
  Tone _tone = Tone.caring;
  String? _message;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadMood();
  }

  @override
  void dispose() {
    _situationController.dispose();
    super.dispose();
  }

  Future<void> _loadMood() async {
    final mood = await _appState.getLastMood();
    if (mounted) {
      setState(() => _lastMood = mood);
      _generateMessage();
    }
  }

  Future<void> _generateMessage() async {
    final mood = _lastMood ?? Mood.okay;
    setState(() => _loading = true);
    final contact = await _appState.getTrustedContact();
    final message = await _supportService.generateSupportMessage(
      mood,
      _tone,
      userName: contact?.name,
      aiEnabled: false,
    );
    if (mounted) {
      setState(() {
        _message = message;
        _loading = false;
      });
    }
  }

  void _copyMessage() {
    if (_message == null) return;
    Clipboard.setData(ClipboardData(text: _message!));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Message copied')),
    );
  }

  Future<void> _shareMessage() async {
    if (_message == null) return;
    await Share.share(_message!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Helper'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _situationController,
              decoration: const InputDecoration(
                hintText: 'Describe your situation…',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_message != null) ...[
              Card(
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
                        'Suggested message',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _message!,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Tone.values.map((tone) {
                  final isSelected = _tone == tone;
                  return ChoiceChip(
                    label: Text(_toneLabel(tone)),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _tone = tone);
                        _generateMessage();
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _copyMessage,
                      icon: const Icon(Icons.copy, size: 20),
                      label: const Text('Copy Message'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _shareMessage,
                      icon: const Icon(Icons.share, size: 20),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
            ] else
              FilledButton(
                onPressed: _generateMessage,
                child: const Text('Generate message'),
              ),
          ],
        ),
      ),
    );
  }

  String _toneLabel(Tone tone) {
    switch (tone) {
      case Tone.friendly:
        return 'Friendly';
      case Tone.caring:
        return 'Caring';
      case Tone.direct:
        return 'Direct';
    }
  }
}
