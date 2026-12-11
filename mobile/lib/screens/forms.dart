import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/api.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../state/session.dart';
import '../theme.dart';
import '../widgets/fields.dart';
import '../widgets/records.dart';
import '../widgets/ui.dart';

/// Opens a create form as a full-height sheet.
Future<void> showForm(BuildContext context, Widget form) {
  final palette = context.palette;
  final session = context.read<Session>();
  return Navigator.of(context, rootNavigator: true).push(
    CupertinoSheetRoute<void>(
      builder: (_) => ChangeNotifierProvider.value(
        value: session,
        child: PaletteScope(palette: palette, child: Theme(data: themeFor(palette), child: form)),
      ),
    ),
  );
}

const requiredMessage = 'This is needed before the record can be saved.';

String? _text(String value) => value.trim().isEmpty ? null : value.trim();
int? _number(String value) => value.trim().isEmpty ? null : int.tryParse(value.trim());

class Saved {
  const Saved(this.title, this.message, this.viewLabel, this.open);
  final String title;
  final String message;
  final String viewLabel;
  final void Function(BuildContext) open;
}

/// The frame every create form shares: a title bar with Cancel, the fields,
/// a Save button, and an honest result. It only says "Saved" when the server
/// has the record; otherwise it says "Not saved" and keeps everything typed.
class FormShell extends StatefulWidget {
  const FormShell({super.key, required this.title, required this.builder, required this.submit});
  final String title;
  final List<Widget> Function(Bootstrap? bootstrap) builder;

  /// Returns the saved record, or the number of fields still missing.
  final Future<Object> Function(Bootstrap? bootstrap) submit;

  @override
  State<FormShell> createState() => _FormShellState();
}

class _FormShellState extends State<FormShell> {
  Bootstrap? _bootstrap;
  bool _busy = false;
  String? _problem;
  Saved? _saved;

  @override
  void initState() {
    super.initState();
    Repo.bootstrap().then((b) {
      if (mounted) setState(() => _bootstrap = b);
    }).catchError((_) {});
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final result = await widget.submit(_bootstrap);
      if (!mounted) return;
      if (result is Saved) {
        HapticFeedback.mediumImpact();
        context.read<Session>().changed();
        setState(() => _saved = result);
      } else if (result is int) {
        HapticFeedback.heavyImpact();
        setState(() => _problem = result == 1 ? 'One field needs attention. It is marked below.' : '$result fields need attention. They are marked below.');
      }
    } on ApiError catch (error) {
      setState(() => _problem = error.isValidation
          ? 'Not saved. ${error.firstFieldErrors.length > 1 ? 'Some fields need' : 'A field needs'} attention.'
          : 'Not saved. ${error.message} Everything you typed is still here.');
    } catch (error) {
      setState(() => _problem = 'Not saved. $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (_saved != null) return _SavedView(saved: _saved!);
    return Scaffold(
      backgroundColor: p.bg,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 12, 6),
          child: Row(children: [
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: Font.body.copyWith(color: p.accent)),
            ),
            Expanded(child: T(widget.title, style: Font.headline, align: TextAlign.center)),
            const SizedBox(width: 74),
          ]),
        ),
        if (_bootstrap == null) const LinearProgressIndicator(minHeight: 1.5),
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 140),
            children: widget.builder(_bootstrap),
          ),
        ),
      ]),
      bottomSheet: Container(
        color: p.bg,
        padding: EdgeInsets.fromLTRB(gutter, 10, gutter, MediaQuery.of(context).padding.bottom + 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_problem != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: p.tone(Tone.danger).$2, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                Icon(CupertinoIcons.exclamationmark_triangle_fill, size: 16, color: p.tone(Tone.danger).$1),
                const SizedBox(width: 8),
                Expanded(child: T(_problem!, style: Font.subhead, color: p.tone(Tone.danger).$1)),
              ]),
            ),
          SizedBox(width: double.infinity, child: PillButton(label: 'Save to SASA', onTap: _save, busy: _busy)),
        ]),
      ),
    );
  }
}

class _SavedView extends StatelessWidget {
  const _SavedView({required this.saved});
  final Saved saved;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            const Spacer(),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.elasticOut,
              builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(color: p.tone(Tone.success).$2, shape: BoxShape.circle),
                child: Icon(CupertinoIcons.checkmark_alt, size: 50, color: p.tone(Tone.success).$1),
              ),
            ),
            const SizedBox(height: 22),
            T(saved.title, style: Font.title2, align: TextAlign.center),
            const SizedBox(height: 8),
            T(saved.message, style: Font.body, color: p.secondary, align: TextAlign.center),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: PillButton(
                label: saved.viewLabel,
                onTap: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  saved.open(navigator.context);
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: PillButton(label: 'Done', quiet: true, onTap: () => Navigator.of(context).pop())),
          ]),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------ shared options */

const levels = [Option('high', 'High'), Option('medium', 'Medium'), Option('low', 'Low')];

const contactMethods = [
  Option('in_person', 'In person'),
  Option('phone', 'Phone call'),
  Option('sms', 'SMS'),
  Option('whatsapp', 'WhatsApp'),
  Option('email', 'Email'),
  Option('through_leader', 'Through a local leader'),
];

const complainantTypes = [
  Option('community_member', 'Community member'),
  Option('worker', 'Project worker'),
  Option('contractor', 'Contractor staff'),
  Option('leader', 'Local or traditional leader'),
  Option('cso', 'CSO or NGO'),
  Option('government', 'Government'),
  Option('other', 'Other'),
];

const genders = [
  Option('female', 'Female'),
  Option('male', 'Male'),
  Option('other', 'Other'),
  Option('prefer_not_to_say', 'Prefer not to say'),
];

List<Option> locationOptions(Bootstrap? b) => (b?.locations ?? const []).map((l) {
      final path = '${l['path'] ?? ''}'.split(' / ');
      return Option('${l['id']}', '${l['name']}', path.length > 1 ? path.sublist(0, path.length - 1).join(' / ') : humanise('${l['level']}'));
    }).toList();

List<Option> listOptions(Bootstrap? b, String key) => (b?.list(key) ?? const []).map((v) => Option(v, humanise(v))).toList();

const _languageNames = {
  'sw': 'Kiswahili',
  'en': 'English',
  'fr': 'French',
  'pt': 'Portuguese',
  'ar': 'Arabic',
  'am': 'Amharic',
  'so': 'Somali',
  'ha': 'Hausa',
  'yo': 'Yoruba',
  'ig': 'Igbo',
  'zu': 'Zulu',
  'xh': 'Xhosa',
  'rw': 'Kinyarwanda',
  'lg': 'Luganda',
  'om': 'Oromo',
  'mg': 'Malagasy',
  'ny': 'Chichewa',
  'sn': 'Shona',
};

List<Option> languageOptions(Bootstrap? b) {
  final list = b?.list('languages') ?? const [];
  return (list.isEmpty ? ['sw', 'en'] : list).map((v) => Option(v, _languageNames[v.toLowerCase()] ?? humanise(v))).toList();
}

List<Option> memberOptions(Bootstrap? b) =>
    (b?.members ?? const []).map((m) => Option('${m['id']}', '${m['name']}', humanise('${m['role'] ?? ''}'))).toList();

/* ------------------------------------------------------------ grievance */

class NewGrievanceForm extends StatefulWidget {
  const NewGrievanceForm({super.key});

  @override
  State<NewGrievanceForm> createState() => _NewGrievanceFormState();
}

class _NewGrievanceFormState extends State<NewGrievanceForm> {
  static const _identity = {'complainant_name', 'complainant_phone', 'complainant_email', 'preferred_contact_method', 'stakeholder_id'};

  String confidentiality = 'normal';
  String channel = 'in_person';
  DateTime receivedAt = DateTime.now();
  String name = '', phone = '', email = '';
  bool noEmail = false;
  String complainantType = 'community_member', language = '', contactBy = '', inRegister = '', gender = '';
  List<Option> stakeholder = [];
  String title = '', description = '', desired = '', locationId = '', locationText = '';
  Map<String, String> errors = {};

  bool get anonymous => confidentiality == 'anonymous';

  void _set(VoidCallback change, [String? field]) => setState(() {
        change();
        if (field != null) errors.remove(field);
      });

  Future<Object> _submit(Bootstrap? b) async {
    final required = b?.required('grievance') ?? defaultRequired['grievance']!.toSet();
    final values = <String, Object>{
      'complainant_name': name,
      'complainant_phone': phone,
      'complainant_email': email,
      'complainant_type': complainantType,
      'complainant_language': language,
      'preferred_contact_method': contactBy,
      'stakeholder_id': inRegister,
      'title': title,
      'desired_resolution': desired,
      'location_id': locationId,
      'location_text': locationText,
      'demographics.gender': gender,
    };
    final fieldKey = {'stakeholder_id': 'in_register', 'demographics.gender': 'gender'};
    final missing = <String, String>{};
    for (final field in required) {
      if (anonymous && _identity.contains(field)) continue;
      if (field == 'complainant_email' && noEmail) continue;
      final value = values[field];
      if (value is String && value.trim().isEmpty) {
        missing[fieldKey[field] ?? field] = field == 'complainant_email'
            ? 'Add their email, or say they have none.'
            : field == 'stakeholder_id'
                ? 'Say whether they are already in the register.'
                : requiredMessage;
      }
    }
    if (!anonymous && inRegister == 'yes' && stakeholder.isEmpty) missing['stakeholder'] = 'Choose their record.';
    if (description.trim().length < 20) missing['description'] = 'Write down what they told you: at least a sentence or two.';
    if (missing.isNotEmpty) {
      setState(() => errors = missing);
      return missing.length;
    }

    try {
      final data = await Repo.create('/grievances', {
        'client_uuid': Api.newUuid(),
        'channel': channel,
        'confidentiality': confidentiality,
        'received_at': receivedAt.toUtc().toIso8601String(),
        'complainant_type': _text(complainantType),
        'complainant_language': _text(language),
        'location_id': _number(locationId),
        'location_text': _text(locationText),
        'title': _text(title),
        'description': description.trim(),
        'desired_resolution': _text(desired),
        'demographics': gender.isEmpty ? <String, String>{} : {'gender': gender},
        'captured_at': DateTime.now().toUtc().toIso8601String(),
        // The anonymous promise is kept on the phone too: identity is not even sent.
        if (!anonymous) ...{
          'complainant_name': _text(name),
          'complainant_phone': _text(phone),
          'complainant_email': noEmail ? null : _text(email),
          'complainant_has_no_email': noEmail,
          'preferred_contact_method': _text(contactBy),
          'stakeholder_id': inRegister == 'yes' && stakeholder.isNotEmpty ? int.parse(stakeholder.first.value) : null,
        },
      });
      final g = Grievance(data);
      return Saved('Case ${g.reference} opened', 'Saved to SASA. The acknowledgement and resolution clocks have started.',
          'View case', (context) => openGrievance(context, g.id));
    } on ApiError catch (error) {
      final fields = error.firstFieldErrors;
      if (fields.isNotEmpty) {
        setState(() => errors = {
              for (final entry in fields.entries)
                (entry.key == 'stakeholder_id' ? 'stakeholder' : entry.key == 'demographics' ? 'gender' : entry.key): entry.value,
            });
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return FormShell(
      title: 'Log a grievance',
      submit: _submit,
      builder: (b) {
        final required = b?.required('grievance') ?? defaultRequired['grievance']!.toSet();
        bool need(String field) => required.contains(field) && !(anonymous && _identity.contains(field));
        final channels = (b?.channels ?? const ['in_person']).map((c) => Option(c, humanise(c))).toList();
        return [
          FormSection(
            title: 'Who may know about it',
            footer: 'Choose this first. It decides what SASA may store and who can ever see it.',
            children: [
              for (final (value, label, body, icon, tone) in [
                ('normal', 'Standard', 'Anyone on the project who can see cases can see this one, including who raised it.', CupertinoIcons.doc_text_fill, Tone.accent),
                ('confidential', 'Confidential', "The case is visible, but the complainant's name, contact and exact location go only to the handling group.", CupertinoIcons.lock_fill, Tone.warning),
                ('anonymous', 'Anonymous', 'No identity is recorded at all, not even for administrators. Nobody can contact them back.', CupertinoIcons.eye_slash_fill, Tone.danger),
              ])
                Tap(
                  scale: 0.99,
                  semanticLabel: '$label. $body',
                  onTap: () => _set(() {
                    confidentiality = value;
                    if (value == 'anonymous') {
                      name = phone = email = inRegister = '';
                      stakeholder = [];
                    }
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      IconTile(icon, tone: tone, size: 34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          T(label, style: Font.headline),
                          const SizedBox(height: 2),
                          T(body, style: Font.footnote, color: p.secondary),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      Icon(confidentiality == value ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                          color: confidentiality == value ? p.accent : p.tertiary, size: 22),
                    ]),
                  ),
                ),
            ],
          ),
          FormSection(title: 'How it arrived', children: [
            PickerInput(label: 'Received via', required: true, value: channel, options: channels, onChanged: (v) => _set(() => channel = v)),
            DateInput(label: 'Received', required: true, value: receivedAt, onChanged: (v) => _set(() => receivedAt = v)),
          ]),
          if (!anonymous)
            FormSection(
              title: 'Who raised it',
              footer: confidentiality == 'confidential' ? 'On a confidential case this goes only to the handling group.' : null,
              children: [
                TextBox(label: 'Name', required: need('complainant_name'), value: name, error: errors['complainant_name'],
                    capitalization: TextCapitalization.words, onChanged: (v) => _set(() => name = v, 'complainant_name')),
                TextBox(label: 'Phone', required: need('complainant_phone'), value: phone, error: errors['complainant_phone'],
                    keyboard: TextInputType.phone, onChanged: (v) => _set(() => phone = v, 'complainant_phone')),
                TextBox(label: 'Email', required: need('complainant_email') && !noEmail, value: email, enabled: !noEmail,
                    placeholder: noEmail ? 'None' : null, error: errors['complainant_email'], keyboard: TextInputType.emailAddress,
                    capitalization: TextCapitalization.none, onChanged: (v) => _set(() => email = v, 'complainant_email')),
                ToggleInput(label: 'They have no email', value: noEmail, onChanged: (v) => _set(() {
                      noEmail = v;
                      if (v) email = '';
                    }, 'complainant_email')),
                PickerInput(label: 'Contact by', required: need('preferred_contact_method'), value: contactBy, error: errors['preferred_contact_method'],
                    options: contactMethods.where((o) => o.value != 'email' || !noEmail).toList(), sheetTitle: 'Best way to contact them',
                    onChanged: (v) => _set(() => contactBy = v, 'preferred_contact_method')),
                PickerInput(label: 'In the register', required: need('stakeholder_id'), value: inRegister, error: errors['in_register'],
                    sheetTitle: 'Already in the register?',
                    options: const [Option('yes', 'Yes, link their record'), Option('no', 'No, not in the register')],
                    onChanged: (v) => _set(() => inRegister = v, 'in_register')),
                if (inRegister == 'yes')
                  StakeholderPicker(label: 'Their record', required: true, value: stakeholder, error: errors['stakeholder'],
                      onChanged: (v) => _set(() => stakeholder = v, 'stakeholder')),
              ],
            ),
          FormSection(title: 'About them', children: [
            PickerInput(label: 'They are a', required: need('complainant_type'), value: complainantType, options: complainantTypes,
                error: errors['complainant_type'], onChanged: (v) => _set(() => complainantType = v, 'complainant_type')),
            PickerInput(label: 'Language used', required: need('complainant_language'), value: language, options: languageOptions(b),
                error: errors['complainant_language'], onChanged: (v) => _set(() => language = v, 'complainant_language')),
            PickerInput(label: 'Gender', required: need('demographics.gender'), value: gender, options: genders, error: errors['gender'],
                onChanged: (v) => _set(() => gender = v, 'gender')),
          ]),
          FormSection(
            title: 'What happened',
            footer: 'In their own words wherever you can. A grievance officer confirms the category and severity afterwards.',
            children: [
              TextBox(label: 'Summary', required: need('title'), value: title, placeholder: 'One line', error: errors['title'],
                  onChanged: (v) => _set(() => title = v, 'title')),
              TextBox(label: 'Their account', required: true, value: description, lines: 4, error: errors['description'],
                  placeholder: 'Trucks pass every few minutes from early morning, and the dust settles on the houses.',
                  onChanged: (v) => _set(() => description = v, 'description')),
              TextBox(label: 'What they want done', required: need('desired_resolution'), value: desired, lines: 3,
                  error: errors['desired_resolution'], placeholder: 'Water the road, or move the haulage route.',
                  onChanged: (v) => _set(() => desired = v, 'desired_resolution')),
            ],
          ),
          FormSection(title: 'Where', children: [
            PickerInput(label: 'Place', required: need('location_id'), value: locationId, options: locationOptions(b), searchable: true,
                sheetTitle: 'Where it happened', error: errors['location_id'], onChanged: (v) => _set(() => locationId = v, 'location_id')),
            TextBox(label: 'Describe it', required: need('location_text'), value: locationText, placeholder: 'Near tower 142',
                error: errors['location_text'], onChanged: (v) => _set(() => locationText = v, 'location_text')),
          ]),
        ];
      },
    );
  }
}

/* ------------------------------------------------------------ engagement */

class NewEngagementForm extends StatefulWidget {
  const NewEngagementForm({super.key});

  @override
  State<NewEngagementForm> createState() => _NewEngagementFormState();
}

class _NewEngagementFormState extends State<NewEngagementForm> {
  static const notPlanned = 'none';

  List<Plan> plans = [];
  String plan = '', topic = '', method = '', phase = '', facilitatorId = '', locationId = '', venue = '', organisedBy = '';
  DateTime heldAt = DateTime.now();
  List<Option> stakeholders = [];
  String total = '', female = '', male = '', youth = '', elderly = '', disability = '';
  String aim = '', discussion = '', outcomes = '';
  Map<String, String> errors = {};

  @override
  void initState() {
    super.initState();
    Repo.plannedEngagements().then((list) {
      if (mounted) setState(() => plans = list);
    }).catchError((_) {});
  }

  void _set(VoidCallback change, [String? field]) => setState(() {
        change();
        if (field != null) errors.remove(field);
      });

  void _choosePlan(String value) => _set(() {
        plan = value;
        final chosen = plans.where((p) => '${p.id}' == value).firstOrNull;
        if (chosen == null) return;
        // A planned engagement already knows most of its own details.
        if (topic.isEmpty) topic = chosen.title;
        if (method.isEmpty && chosen.method != null) method = chosen.method!;
        if (phase.isEmpty && chosen.phase != null) phase = chosen.phase!;
        if (locationId.isEmpty && chosen.locationId != null) locationId = '${chosen.locationId}';
      }, 'plan');

  Future<Object> _submit(Bootstrap? b) async {
    final required = b?.required('engagement') ?? defaultRequired['engagement']!.toSet();
    final values = <String, Object>{
      'engagement_plan_id': plan,
      'method': method,
      'project_phase': phase,
      'facilitator_id': facilitatorId,
      'location_id': locationId,
      'venue': venue,
      'organised_by': organisedBy,
      'stakeholder_ids': stakeholders,
      'attendance_total': total,
      'attendance_female': female,
      'attendance_male': male,
      'attendance_youth': youth,
      'attendance_elderly': elderly,
      'attendance_disability': disability,
      'aim': aim,
      'discussion_points': discussion,
      'outcomes': outcomes,
    };
    final fieldKey = {'engagement_plan_id': 'plan', 'stakeholder_ids': 'stakeholders'};
    final missing = <String, String>{};
    if (topic.trim().isEmpty) missing['topic'] = 'What was this engagement about?';
    for (final field in required) {
      final value = values[field];
      final blank = value is String ? value.trim().isEmpty : (value is List && value.isEmpty);
      if (value != null && blank) {
        missing[fieldKey[field] ?? field] = field == 'stakeholder_ids'
            ? 'Choose at least one stakeholder who was there.'
            : field == 'engagement_plan_id'
                ? 'Say whether this was planned.'
                : requiredMessage;
      }
    }
    final count = _number(total);
    if (count != null && (_number(female) ?? 0) + (_number(male) ?? 0) > count) {
      missing['attendance_total'] = 'Women and men together cannot be more than the total.';
    }
    if (missing.isNotEmpty) {
      setState(() => errors = missing);
      return missing.length;
    }

    try {
      final data = await Repo.create('/engagements', {
        'client_uuid': Api.newUuid(),
        'engagement_plan_id': plan.isNotEmpty && plan != notPlanned ? int.parse(plan) : null,
        'topic': topic.trim(),
        'held_at': heldAt.toUtc().toIso8601String(),
        'method': _text(method),
        'project_phase': _text(phase),
        'facilitator_id': _number(facilitatorId),
        'location_id': _number(locationId),
        'venue': _text(venue),
        'organised_by': _text(organisedBy),
        'stakeholder_ids': stakeholders.map((o) => int.parse(o.value)).toList(),
        'attendance_total': count,
        'attendance_female': _number(female),
        'attendance_male': _number(male),
        'attendance_youth': _number(youth),
        'attendance_elderly': _number(elderly),
        'attendance_disability': _number(disability),
        'aim': _text(aim),
        'discussion_points': _text(discussion),
        'outcomes': _text(outcomes),
        'status': 'logged',
        'captured_at': DateTime.now().toUtc().toIso8601String(),
      });
      final e = Engagement(data);
      return Saved('Engagement logged', 'Saved to SASA as ${e.reference}.', 'View engagement', (context) => openEngagement(context, e.id));
    } on ApiError catch (error) {
      final fields = error.firstFieldErrors;
      if (fields.isNotEmpty) {
        setState(() => errors = {
              for (final entry in fields.entries)
                (entry.key == 'engagement_plan_id' ? 'plan' : entry.key == 'stakeholder_ids' ? 'stakeholders' : entry.key): entry.value,
            });
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormShell(
      title: 'Log an engagement',
      submit: _submit,
      builder: (b) {
        final required = b?.required('engagement') ?? defaultRequired['engagement']!.toSet();
        bool need(String field) => required.contains(field);
        final planOptions = [
          const Option(notPlanned, 'Not planned', 'This was unscheduled'),
          ...plans.map((p) => Option('${p.id}', p.title, [p.reference, if (p.targetDate != null) 'for ${formatDate(DateTime.tryParse(p.targetDate!))}'].join(' · '))),
        ];
        return [
          FormSection(title: 'The meeting', children: [
            PickerInput(label: 'Planned', required: need('engagement_plan_id'), value: plan, options: planOptions, error: errors['plan'],
                sheetTitle: 'Was this planned?', onChanged: _choosePlan),
            TextBox(label: 'Topic', required: true, value: topic, error: errors['topic'], onChanged: (v) => _set(() => topic = v, 'topic')),
            DateInput(label: 'When', required: true, value: heldAt, onChanged: (v) => _set(() => heldAt = v)),
            PickerInput(label: 'How', required: need('method'), value: method, options: listOptions(b, 'engagement_methods'),
                error: errors['method'], sheetTitle: 'How it was done', onChanged: (v) => _set(() => method = v, 'method')),
            PickerInput(label: 'Phase', required: need('project_phase'), value: phase, options: listOptions(b, 'project_phases'),
                error: errors['project_phase'], sheetTitle: 'Project phase', onChanged: (v) => _set(() => phase = v, 'project_phase')),
            PickerInput(label: 'Facilitator', required: need('facilitator_id'), value: facilitatorId, options: memberOptions(b),
                searchable: true, error: errors['facilitator_id'], sheetTitle: 'Facilitated by',
                onChanged: (v) => _set(() => facilitatorId = v, 'facilitator_id')),
          ]),
          FormSection(title: 'Where', children: [
            PickerInput(label: 'Place', required: need('location_id'), value: locationId, options: locationOptions(b), searchable: true,
                error: errors['location_id'], sheetTitle: 'Location', onChanged: (v) => _set(() => locationId = v, 'location_id')),
            TextBox(label: 'Venue', required: need('venue'), value: venue, placeholder: 'Village office', error: errors['venue'],
                onChanged: (v) => _set(() => venue = v, 'venue')),
            TextBox(label: 'Organised by', required: need('organised_by'), value: organisedBy, error: errors['organised_by'],
                onChanged: (v) => _set(() => organisedBy = v, 'organised_by')),
          ]),
          FormSection(
            title: 'Who came',
            footer: 'Count everyone, then the groups the project reports on. One person can be in several groups.',
            children: [
              StakeholderPicker(label: 'Stakeholders', multiple: true, required: need('stakeholder_ids'), value: stakeholders,
                  error: errors['stakeholders'], onChanged: (v) => _set(() => stakeholders = v, 'stakeholders')),
              NumberInput(label: 'Total attending', required: need('attendance_total'), value: total, error: errors['attendance_total'],
                  onChanged: (v) => _set(() => total = v, 'attendance_total')),
              NumberInput(label: 'Women', required: need('attendance_female'), value: female, error: errors['attendance_female'],
                  onChanged: (v) => _set(() => female = v, 'attendance_female')),
              NumberInput(label: 'Men', required: need('attendance_male'), value: male, error: errors['attendance_male'],
                  onChanged: (v) => _set(() => male = v, 'attendance_male')),
              NumberInput(label: 'Young people', required: need('attendance_youth'), value: youth, error: errors['attendance_youth'],
                  onChanged: (v) => _set(() => youth = v, 'attendance_youth')),
              NumberInput(label: 'Elderly', required: need('attendance_elderly'), value: elderly, error: errors['attendance_elderly'],
                  onChanged: (v) => _set(() => elderly = v, 'attendance_elderly')),
              NumberInput(label: 'With a disability', required: need('attendance_disability'), value: disability,
                  error: errors['attendance_disability'], onChanged: (v) => _set(() => disability = v, 'attendance_disability')),
            ],
          ),
          FormSection(title: 'What was said', children: [
            TextBox(label: 'Aim', required: need('aim'), value: aim, lines: 2, placeholder: 'Why the meeting was held', error: errors['aim'],
                onChanged: (v) => _set(() => aim = v, 'aim')),
            TextBox(label: 'Discussion points', required: need('discussion_points'), value: discussion, lines: 3,
                placeholder: 'What was raised, and by whom', error: errors['discussion_points'],
                onChanged: (v) => _set(() => discussion = v, 'discussion_points')),
            TextBox(label: 'Outcomes', required: need('outcomes'), value: outcomes, lines: 3,
                placeholder: 'What was agreed, and what happens next', error: errors['outcomes'],
                onChanged: (v) => _set(() => outcomes = v, 'outcomes')),
          ]),
        ];
      },
    );
  }
}

/* ------------------------------------------------------------ stakeholder */

class NewStakeholderForm extends StatefulWidget {
  const NewStakeholderForm({super.key});

  @override
  State<NewStakeholderForm> createState() => _NewStakeholderFormState();
}

class _NewStakeholderFormState extends State<NewStakeholderForm> {
  final values = <String, String>{
    'name': '', 'type': '', 'organisation_name': '', 'phone': '', 'email': '', 'preferred_language': '',
    'preferred_contact_method': '', 'primary_location_id': '', 'physical_address': '', 'influence': '', 'interest': '',
    'power': '', 'impact': '', 'concerns_expectations': '', 'notes': '',
  };
  bool vulnerable = false;
  Map<String, String> errors = {};

  void _set(String field, String value) => setState(() {
        values[field] = value;
        errors.remove(field);
      });

  Future<Object> _submit(Bootstrap? b) async {
    final required = b?.required('stakeholder') ?? defaultRequired['stakeholder']!.toSet();
    final missing = <String, String>{};
    if (values['name']!.trim().isEmpty) missing['name'] = 'A stakeholder needs a name.';
    if (values['type']!.isEmpty) missing['type'] = 'Choose what kind of stakeholder this is.';
    for (final field in required) {
      if (values.containsKey(field) && values[field]!.trim().isEmpty) missing[field] = requiredMessage;
    }
    if (missing.isNotEmpty) {
      setState(() => errors = missing);
      return missing.length;
    }
    try {
      final data = await Repo.create('/stakeholders', {
        'client_uuid': Api.newUuid(),
        for (final entry in values.entries)
          entry.key: entry.key == 'primary_location_id' ? _number(entry.value) : _text(entry.value),
        'is_vulnerable': vulnerable,
        'captured_at': DateTime.now().toUtc().toIso8601String(),
      });
      final s = Stakeholder(data);
      return Saved('${s.name} is in the register', 'Saved to SASA as ${s.reference}.', 'View stakeholder',
          (context) => openStakeholder(context, s.id));
    } on ApiError catch (error) {
      if (error.firstFieldErrors.isNotEmpty) setState(() => errors = error.firstFieldErrors);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormShell(
      title: 'Add a stakeholder',
      submit: _submit,
      builder: (b) {
        final required = b?.required('stakeholder') ?? defaultRequired['stakeholder']!.toSet();
        bool need(String field) => required.contains(field);
        Widget text(String field, String label, {TextInputType? keyboard, int lines = 1, String? placeholder, TextCapitalization? caps}) =>
            TextBox(
              label: label,
              required: need(field),
              value: values[field]!,
              error: errors[field],
              keyboard: keyboard,
              lines: lines,
              placeholder: placeholder,
              capitalization: caps ?? TextCapitalization.sentences,
              onChanged: (v) => _set(field, v),
            );
        Widget segment(String field, String label) =>
            SegmentInput(label: label, required: need(field), value: values[field]!, options: levels, error: errors[field], onChanged: (v) => _set(field, v));
        return [
          FormSection(title: 'Who they are', children: [
            TextBox(label: 'Name', required: true, value: values['name']!, error: errors['name'],
                capitalization: TextCapitalization.words, onChanged: (v) => _set('name', v)),
            PickerInput(label: 'Type', required: true, value: values['type']!, options: listOptions(b, 'stakeholder_types'),
                error: errors['type'], onChanged: (v) => _set('type', v)),
            text('organisation_name', 'Organisation', caps: TextCapitalization.words),
            ToggleInput(label: 'In a vulnerable situation', value: vulnerable, onChanged: (v) => setState(() => vulnerable = v)),
          ]),
          FormSection(title: 'How to reach them', footer: 'The phone number is also used to spot duplicate records.', children: [
            text('phone', 'Phone', keyboard: TextInputType.phone, placeholder: '+255 754 000 000'),
            text('email', 'Email', keyboard: TextInputType.emailAddress, caps: TextCapitalization.none),
            PickerInput(label: 'Language', required: need('preferred_language'), value: values['preferred_language']!,
                options: languageOptions(b), error: errors['preferred_language'], onChanged: (v) => _set('preferred_language', v)),
            PickerInput(label: 'Contact by', required: need('preferred_contact_method'), value: values['preferred_contact_method']!,
                options: contactMethods, error: errors['preferred_contact_method'], sheetTitle: 'Best way to contact them',
                onChanged: (v) => _set('preferred_contact_method', v)),
          ]),
          FormSection(title: 'Where they are', children: [
            PickerInput(label: 'Place', required: need('primary_location_id'), value: values['primary_location_id']!,
                options: locationOptions(b), searchable: true, error: errors['primary_location_id'], sheetTitle: 'Village, ward or district',
                onChanged: (v) => _set('primary_location_id', v)),
            text('physical_address', 'Physical address', lines: 2, placeholder: 'House, street or landmark'),
          ]),
          FormSection(
            title: 'Assessment',
            footer: "Together these set the stakeholder's priority, and the way the project should engage them.",
            children: [segment('influence', 'Influence'), segment('interest', 'Interest'), segment('power', 'Power'), segment('impact', 'Impact')],
          ),
          FormSection(title: 'Notes', children: [
            text('concerns_expectations', 'Concerns and expectations', lines: 3, placeholder: 'What they worry about, and what they expect'),
            text('notes', 'Internal notes', lines: 3, placeholder: 'Seen by project members, not by the stakeholder'),
          ]),
        ];
      },
    );
  }
}
