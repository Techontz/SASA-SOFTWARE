import 'package:intl/intl.dart';

import 'api/models.dart';
import 'theme.dart';

const _labels = {
  'sw': 'Kiswahili',
  'en': 'English',
  'pap': 'Project-affected person',
  'cso': 'CSO or NGO',
  'sms': 'SMS',
  'whatsapp': 'WhatsApp',
  'in_person': 'In person',
  'through_leader': 'Through a local leader',
  'phone': 'Phone call',
  'email': 'Email',
  'prefer_not_to_say': 'Prefer not to say',
  'pre_construction': 'Pre-construction',
  'community_member': 'Community member',
  'worker': 'Project worker',
  'contractor': 'Contractor staff',
  'leader': 'Local or traditional leader',
  'government': 'Government',
  'suggestion_box': 'Suggestion box',
  'web': 'Website',
  'voice': 'Phone line',
};

/// A machine value as words: `community_meeting` becomes "Community meeting".
String humanise(String? value) {
  if (value == null || value.isEmpty) return '';
  final known = _labels[value];
  if (known != null) return known;
  final words = value.replaceAll(RegExp(r'[_-]+'), ' ').trim();
  return words.isEmpty ? '' : words[0].toUpperCase() + words.substring(1);
}

/// The API's labels may use a long dash; the app's copy does not.
String plain(String? label) => (label ?? '').replaceAll(RegExp(r'\s*[—–]\s*'), ', ');

String formatDate(DateTime? date, {bool withYear = false}) {
  if (date == null) return '';
  final sameYear = date.year == DateTime.now().year;
  return DateFormat(withYear || !sameYear ? 'd MMM y' : 'd MMM').format(date);
}

String formatDateTime(DateTime? date) => date == null ? '' : '${formatDate(date)}, ${DateFormat('HH:mm').format(date)}';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Today", "Yesterday", "3 days ago", then a date.
String relativeDay(DateTime? date) {
  if (date == null) return '';
  final days = _day(DateTime.now()).difference(_day(date)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  if (days > 1 && days < 7) return '$days days ago';
  if (days == -1) return 'Tomorrow';
  return formatDate(date);
}

String greeting([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String longDate([DateTime? now]) => DateFormat('EEEE d MMMM').format(now ?? DateTime.now());

const _closed = {'closed', 'rejected', 'withdrawn', 'resolved'};

/// The resolution clock in words: "4d left", "Due today", "Overdue".
(String, Tone)? slaLabel(Grievance g) {
  if (_closed.contains(g.status)) return null;
  final state = g.resolutionState;
  if (state == 'paused') return ('Clock paused', Tone.neutral);
  if (state == 'breached') return ('Overdue', Tone.danger);
  final due = g.resolutionDueAt;
  if (due == null) return null;
  final days = (due.difference(DateTime.now()).inHours / 24).ceil();
  if (days < 0) return ('Overdue', Tone.danger);
  if (days == 0) return ('Due today', Tone.warning);
  return ('${days}d left', days <= 2 || state == 'at_risk' ? Tone.warning : Tone.neutral);
}

Tone statusTone(String status) {
  switch (status) {
    case 'new':
    case 'reopened':
      return Tone.info;
    case 'resolved':
    case 'closed':
    case 'completed':
    case 'verified':
      return Tone.success;
    case 'awaiting_confirmation':
    case 'action_pending':
      return Tone.warning;
    case 'rejected':
    case 'withdrawn':
      return Tone.neutral;
    default:
      return Tone.accent;
  }
}

Tone severityTone(int? level) {
  if (level == null) return Tone.neutral;
  if (level >= 4) return Tone.danger;
  if (level == 3) return Tone.warning;
  return Tone.neutral;
}

Tone priorityTone(String? priority) {
  if (priority == 'high') return Tone.danger;
  if (priority == 'medium') return Tone.warning;
  return Tone.neutral;
}

String initials(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty && RegExp(r'^\p{L}', unicode: true).hasMatch(p)).toList();
  if (parts.isEmpty) return '';
  final first = parts.first[0];
  final last = parts.length > 1 ? parts.last[0] : '';
  return (first + last).toUpperCase();
}
