import 'package:flutter/material.dart';

import '../services/app_state_service.dart';

class TrustedContactScreen extends StatefulWidget {
  const TrustedContactScreen({super.key});

  @override
  State<TrustedContactScreen> createState() => _TrustedContactScreenState();
}

class _TrustedContactScreenState extends State<TrustedContactScreen> {
  final _appState = AppStateService();
  TrustedContact? _contact;
  bool _loading = true;
  bool _editing = false;

  final _nameController = TextEditingController();
  final _phoneOrEmailController = TextEditingController();
  String _relationship = 'Best Friend';

  static const _relationships = ['Best Friend', 'Family', 'Partner', 'Other'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneOrEmailController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final contact = await _appState.getTrustedContact();
    if (mounted) {
      setState(() {
        _contact = contact;
        _loading = false;
        if (contact != null && !_editing) {
          _nameController.text = contact.name;
          _phoneOrEmailController.text = contact.phoneOrEmail;
          _relationship = contact.relationship;
        }
      });
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await _appState.saveTrustedContact(TrustedContact(
      name: name,
      phoneOrEmail: _phoneOrEmailController.text.trim(),
      relationship: _relationship,
    ));
    if (mounted) {
      setState(() {
        _contact = TrustedContact(
          name: name,
          phoneOrEmail: _phoneOrEmailController.text.trim(),
          relationship: _relationship,
        );
        _editing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Support Person'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Someone you can reach out to when you need support.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 24),
                  if (_contact != null && !_editing) ...[
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: Text(
                                _contact!.initial,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _contact!.name,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _contact!.relationship,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            if (_contact!.phoneOrEmail.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                _contact!.phoneOrEmail,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => setState(() => _editing = true),
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Edit'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _phoneOrEmailController,
                      decoration: const InputDecoration(
                        labelText: 'Phone or Email',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _relationships.contains(_relationship)
                          ? _relationship
                          : _relationships.first,
                      decoration: const InputDecoration(
                        labelText: 'Relationship',
                        border: OutlineInputBorder(),
                      ),
                      items: _relationships
                          .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                          .toList(),
                      onChanged: (v) => setState(() => _relationship = v ?? _relationships.first),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _save,
                      child: const Text('Save'),
                    ),
                    if (_contact != null && _editing) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() => _editing = false),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ],
                ],
              ),
            ),
    );
  }
}
