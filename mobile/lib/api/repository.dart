import 'api.dart';
import 'models.dart';

/// Every call the app makes, in one place.
class Repo {
  static final _api = Api.instance;

  static Future<Landing> landing() async => Landing((await _api.request('/dashboard/landing') as Json)['data'] as Json);

  static Future<PageOf<Grievance>> grievances(Map<String, Object?> query, {int page = 1}) async =>
      PageOf.from(await _api.request('/grievances', query: {...query, 'page': page, 'per_page': 25}), Grievance.new);

  static Future<PageOf<Stakeholder>> stakeholders(Map<String, Object?> query, {int page = 1}) async =>
      PageOf.from(await _api.request('/stakeholders', query: {...query, 'page': page, 'per_page': 25}), Stakeholder.new);

  static Future<PageOf<Engagement>> engagements(Map<String, Object?> query, {int page = 1}) async =>
      PageOf.from(await _api.request('/engagements', query: {...query, 'page': page, 'per_page': 25}), Engagement.new);

  static Future<PageOf<Commitment>> commitments(Map<String, Object?> query, {int page = 1}) async =>
      PageOf.from(await _api.request('/commitments', query: {...query, 'page': page, 'per_page': 25}), Commitment.new);

  static Future<Json> _record(String path) async => (await _api.request(path) as Json)['data'] as Json;

  static Future<Grievance> grievance(int id) async => Grievance(await _record('/grievances/$id'));
  static Future<Stakeholder> stakeholder(int id) async => Stakeholder(await _record('/stakeholders/$id'));
  static Future<Engagement> engagement(int id) async => Engagement(await _record('/engagements/$id'));

  static Future<List<TimelineItem>> timeline(int stakeholderId) async {
    final data = (await _api.request('/stakeholders/$stakeholderId/timeline') as Json)['data'];
    return ((data as List?) ?? const []).whereType<Map>().map((e) => TimelineItem(Map<String, dynamic>.from(e))).toList();
  }

  static Future<List<Plan>> plannedEngagements() async {
    final page = PageOf.from(await _api.request('/engagement-plans', query: {'status': 'planned', 'per_page': 50}), Plan.new);
    return page.items;
  }

  static Bootstrap? _bootstrap;
  static int? _bootstrapProject;

  /// Option lists, places, members and each form's mandatory fields.
  static Future<Bootstrap> bootstrap() async {
    if (_bootstrap != null && _bootstrapProject == _api.projectId) return _bootstrap!;
    final result = Bootstrap((await _api.request('/sync/bootstrap') as Json)['data'] as Json);
    _bootstrap = result;
    _bootstrapProject = _api.projectId;
    return result;
  }

  static Future<Json> create(String path, Json body) async =>
      (await _api.request(path, method: 'POST', body: body) as Json)['data'] as Json;
}
