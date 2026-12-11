/// The parts of the SASA API the app reads. Field names follow the API
/// resources (backend/app/Http/Resources) exactly. Each model wraps the JSON
/// map and reads it through typed getters, so a missing key is simply null.
library;

typedef Json = Map<String, dynamic>;

abstract class Model {
  const Model(this.json);
  final Json json;

  String? s(String key) => json[key] is String ? json[key] as String : json[key]?.toString();
  int? i(String key) => json[key] is int ? json[key] as int : int.tryParse('${json[key] ?? ''}');
  bool b(String key) => json[key] == true;
  Json? m(String key) => json[key] is Map ? Map<String, dynamic>.from(json[key] as Map) : null;
  List<Json> l(String key) => json[key] is List
      ? (json[key] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : const [];
  DateTime? d(String key) => s(key) == null ? null : DateTime.tryParse(s(key)!)?.toLocal();
}

class Ref {
  const Ref(this.id, this.name, [this.reference]);
  final int id;
  final String name;
  final String? reference;

  static Ref? from(Json? json) {
    if (json == null || json['id'] == null) return null;
    return Ref(json['id'] as int, '${json['name'] ?? json['title'] ?? ''}', json['reference'] as String?);
  }
}

class Membership extends Model {
  const Membership(super.json);
  int get id => i('id')!;
  String get name => s('name') ?? '';
  String get code => s('code') ?? '';
  String? get country => s('country');
  bool get isDefault => b('is_default');
  String get roleName => m('role')?['name'] as String? ?? '';
  Set<String> get permissions => ((json['permissions'] as List?) ?? const []).map((e) => '$e').toSet();
}

class CurrentUser extends Model {
  const CurrentUser(super.json);
  int get id => i('id')!;
  String get name => s('name') ?? '';
  String get email => s('email') ?? '';
  String? get jobTitle => s('job_title');
  bool get isSystemAdmin => b('is_system_admin');
  String? get organisation => m('organisation')?['name'] as String?;
  List<Membership> get projects => l('projects').map(Membership.new).toList();
  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}

class PageOf<T> {
  const PageOf(this.items, this.currentPage, this.lastPage, this.total);
  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;
  bool get hasMore => currentPage < lastPage;

  static PageOf<T> from<T>(dynamic payload, T Function(Json) build) {
    final map = payload as Json;
    final meta = (map['meta'] as Map?) ?? const {};
    return PageOf(
      ((map['data'] as List?) ?? const []).whereType<Map>().map((e) => build(Map<String, dynamic>.from(e))).toList(),
      (meta['current_page'] as int?) ?? 1,
      (meta['last_page'] as int?) ?? 1,
      (meta['total'] as int?) ?? 0,
    );
  }
}

class Kpi extends Model {
  const Kpi(super.json);
  String get key => s('key') ?? '';
  String get label => s('label') ?? '';
  num? get value => json['value'] as num?;
}

class CriticalAction extends Model {
  const CriticalAction(super.json);
  String get kind => s('kind') ?? '';
  String get severity => s('severity') ?? 'info';
  String get label => s('label') ?? '';
  int get count => i('count') ?? 0;
}

class Landing extends Model {
  const Landing(super.json);
  String get question => s('question') ?? '';
  List<Kpi> get kpis => l('kpis').map(Kpi.new).toList();
  List<CriticalAction> get actions => l('critical_actions').map(CriticalAction.new).toList();
}

class Grievance extends Model {
  const Grievance(super.json);
  int get id => i('id')!;
  String get reference => s('reference') ?? '';
  String? get title => s('title');
  String get description => s('description') ?? '';
  String? get desiredResolution => s('desired_resolution');
  String get channelLabel => s('channel_label') ?? '';
  DateTime? get receivedAt => d('received_at');
  String get confidentiality => s('confidentiality') ?? 'normal';
  bool get isAnonymous => b('is_anonymous');
  bool get identityVisible => b('identity_visible');
  String? get identityWithheldReason => s('identity_withheld_reason');
  String get status => s('status') ?? '';
  String get statusLabel => s('status_label') ?? '';
  int? get severity => i('severity');
  String? get severityLabel => s('severity_label');
  String? get category => m('category')?['name'] as String?;
  String? get place => m('location')?['display'] as String? ?? m('location')?['path'] as String? ?? s('location_text');
  String? get locationText => s('location_text');
  String? get complainantType => s('complainant_type');
  String? get complainantLanguage => s('complainant_language');
  Ref? get assignedTo => Ref.from(m('assigned_to'));
  String? get assignedTeam => s('assigned_team');
  DateTime? get acknowledgedAt => d('acknowledged_at');
  String? get resolutionSummary => s('resolution_summary');
  int? get daysOpen => i('days_open');
  String? get resolutionState => m('sla')?['resolution_state'] as String?;
  DateTime? get resolutionDueAt {
    final raw = m('sla')?['resolution_due_at'] as String?;
    return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
  }

  Json? get complainant => m('complainant');
  Ref? get stakeholder => Ref.from(m('stakeholder'));
  List<Json> get followUps => l('follow_ups');
  List<Json> get assignments => l('assignments');
  List<Json> get escalations => l('escalations');
  String get headline => (title?.trim().isNotEmpty ?? false) ? title! : description;
}

class Stakeholder extends Model {
  const Stakeholder(super.json);
  int get id => i('id')!;
  String get reference => s('reference') ?? '';
  String get name => s('name') ?? '';
  String get typeLabel => s('type_label') ?? '';
  String? get organisation => s('organisation_name');
  String? get position => s('position');
  String? get phone => s('phone');
  String? get email => s('email');
  String? get language => s('preferred_language');
  String? get contactMethod => s('preferred_contact_method');
  String? get address => s('physical_address');
  String? get place => m('location')?['display'] as String? ?? m('location')?['path'] as String?;
  Json? get assessment => m('assessment');
  String? get priority =>
      (assessment?['calculated_priority'] as String?) ?? (assessment?['stored_priority'] as String?);
  String? get concerns => s('concerns_expectations');
  String? get notes => s('notes');
  bool get isVulnerable => b('is_vulnerable');
  bool get reviewDue => b('review_due');
  String? get lastEngagedOn => s('last_engaged_on');
  Ref? get owner => Ref.from(m('owner'));
  Json? get counts => m('counts');
}

class Engagement extends Model {
  const Engagement(super.json);
  int get id => i('id')!;
  String get reference => s('reference') ?? '';
  String get topic => s('topic') ?? '';
  DateTime? get heldAt => d('held_at');
  String? get method => s('method');
  String? get venue => s('venue');
  String? get organisedBy => s('organised_by');
  String? get aim => s('aim');
  String? get discussion => s('discussion_points');
  String? get outcomes => s('outcomes');
  String? get phase => s('project_phase');
  String get status => s('status') ?? '';
  String? get place => m('location')?['display'] as String? ?? m('location')?['path'] as String?;
  Json get attendance => m('attendance') ?? const {};
  String? get plannedLabel => s('planned_vs_actual_label');
  Ref? get facilitator => Ref.from(m('facilitator'));
  List<Ref> get stakeholders => l('stakeholders').map(Ref.from).whereType<Ref>().toList();
  Json? get counts => m('counts');
}

class Commitment extends Model {
  const Commitment(super.json);
  int get id => i('id')!;
  String get reference => s('reference') ?? '';
  String get text => s('commitment_text') ?? '';
  DateTime? get dueDate => d('due_date');
  int? get daysUntilDue => i('days_until_due');
  bool get isOverdue => b('is_overdue');
  String? get risk => s('risk_level');
  String get statusLabel => s('status_label') ?? '';
  Ref? get owner => Ref.from(m('owner'));
  List<Ref> get stakeholders => l('stakeholders').map(Ref.from).whereType<Ref>().toList();
}

class TimelineItem extends Model {
  const TimelineItem(super.json);
  String get type => s('type') ?? '';
  int get id => i('id') ?? 0;
  String get reference => s('reference') ?? '';
  String get title => s('title') ?? '';
  String? get subtitle => s('subtitle');
  String get status => s('status') ?? '';
  DateTime? get at => d('at');
}

class Plan extends Model {
  const Plan(super.json);
  int get id => i('id')!;
  String get reference => s('reference') ?? '';
  String get title => s('title') ?? '';
  String? get targetDate => s('target_date');
  String? get method => s('method');
  String? get phase => s('project_phase');
  int? get locationId => m('location')?['id'] as int?;
}

class Bootstrap extends Model {
  const Bootstrap(super.json);
  List<Json> get locations => l('locations');
  List<Json> get members => l('members');
  Json get lists => m('lists') ?? const {};
  List<String> list(String key) => ((lists[key] as List?) ?? const []).map((e) => '$e').toList();
  List<String> get channels => ((json['channels'] as List?) ?? const ['in_person']).map((e) => '$e').toList();
  Set<String> required(String form) =>
      ((m('required_fields')?[form] as List?) ?? defaultRequired[form] ?? const []).map((e) => '$e').toSet();
}

/// The defaults from config/sasa.php, used until the project's own list arrives.
const Map<String, List<String>> defaultRequired = {
  'grievance': [
    'complainant_name', 'complainant_phone', 'complainant_email', 'complainant_type', 'complainant_language',
    'preferred_contact_method', 'stakeholder_id', 'title', 'desired_resolution', 'location_id', 'location_text',
    'demographics.gender',
  ],
  'engagement': [
    'engagement_plan_id', 'method', 'project_phase', 'facilitator_id', 'location_id', 'venue', 'organised_by',
    'stakeholder_ids', 'attendance_total', 'attendance_female', 'attendance_male', 'attendance_youth',
    'attendance_elderly', 'attendance_disability', 'aim', 'discussion_points', 'outcomes',
  ],
  'stakeholder': [
    'phone', 'preferred_language', 'preferred_contact_method', 'primary_location_id', 'physical_address',
    'influence', 'interest', 'power', 'impact', 'concerns_expectations', 'notes',
  ],
};
