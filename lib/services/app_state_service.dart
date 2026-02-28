import 'package:shared_preferences/shared_preferences.dart';

import '../models/support_engine.dart';

const _keyLastMood = 'last_mood';
const _keyLastMoodAt = 'last_mood_at';
const _keyMoodNote = 'mood_note';
const _keyContactName = 'trusted_contact_name';
const _keyContactPhoneOrEmail = 'trusted_contact_phone_or_email';
const _keyContactRelationship = 'trusted_contact_relationship';

/// Trusted contact model (single contact, local only).
class TrustedContact {
  const TrustedContact({
    required this.name,
    required this.phoneOrEmail,
    required this.relationship,
  });

  final String name;
  final String phoneOrEmail;
  final String relationship;

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}

/// Persists and loads last mood, timestamp, optional note, and trusted contact.
class AppStateService {
  static final AppStateService _instance = AppStateService._();
  factory AppStateService() => _instance;

  AppStateService._();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _storage async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> saveMood(Mood mood, {String? note}) async {
    final prefs = await _storage;
    await prefs.setString(_keyLastMood, mood.name);
    await prefs.setString(_keyLastMoodAt, DateTime.now().toIso8601String());
    if (note != null) {
      await prefs.setString(_keyMoodNote, note);
    } else {
      await prefs.remove(_keyMoodNote);
    }
  }

  Future<Mood?> getLastMood() async {
    final prefs = await _storage;
    final name = prefs.getString(_keyLastMood);
    if (name == null) return null;
    for (final m in Mood.values) {
      if (m.name == name) return m;
    }
    return null;
  }

  Future<DateTime?> getLastMoodAt() async {
    final prefs = await _storage;
    final s = prefs.getString(_keyLastMoodAt);
    if (s == null) return null;
    return DateTime.tryParse(s);
  }

  Future<String?> getMoodNote() async {
    final prefs = await _storage;
    return prefs.getString(_keyMoodNote);
  }

  Future<void> saveTrustedContact(TrustedContact contact) async {
    final prefs = await _storage;
    await prefs.setString(_keyContactName, contact.name);
    await prefs.setString(_keyContactPhoneOrEmail, contact.phoneOrEmail);
    await prefs.setString(_keyContactRelationship, contact.relationship);
  }

  Future<TrustedContact?> getTrustedContact() async {
    final prefs = await _storage;
    final name = prefs.getString(_keyContactName);
    if (name == null || name.isEmpty) return null;
    return TrustedContact(
      name: name,
      phoneOrEmail: prefs.getString(_keyContactPhoneOrEmail) ?? '',
      relationship: prefs.getString(_keyContactRelationship) ?? '',
    );
  }

  Future<void> clearTrustedContact() async {
    final prefs = await _storage;
    await prefs.remove(_keyContactName);
    await prefs.remove(_keyContactPhoneOrEmail);
    await prefs.remove(_keyContactRelationship);
  }
}
