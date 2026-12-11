import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/repository.dart';
import '../state/session.dart';
import '../theme.dart';
import '../widgets/paged.dart';
import '../widgets/records.dart';
import '../widgets/ui.dart';
import 'forms.dart';

/// The add button in a list's title bar.
Widget? addButton(BuildContext context, String permission, Widget form) {
  if (!context.read<Session>().can(permission)) return null;
  final p = context.palette;
  return Tap(
    onTap: () => showForm(context, form),
    semanticLabel: 'Add',
    child: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
      child: Icon(CupertinoIcons.add, size: 18, color: p.accent),
    ),
  );
}

/// The shared shape of a list screen: title, search, filters, count, rows.
class _ListScaffold<T> extends StatelessWidget {
  const _ListScaffold({
    required this.title,
    required this.controller,
    required this.itemBuilder,
    required this.empty,
    required this.noun,
    this.filters,
    this.onSearch,
    this.trailing,
    this.showBack = false,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final PagedController<T> controller;
  final Widget Function(BuildContext, T) itemBuilder;
  final Message empty;
  final String noun;
  final Widget? filters;
  final ValueChanged<String>? onSearch;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final body = LargeTitlePage(
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      showBack: showBack,
      onRefresh: controller.refresh,
      slivers: [
        if (onSearch != null) SliverToBoxAdapter(child: SearchBox(onChanged: onSearch!)),
        if (filters != null) SliverToBoxAdapter(child: filters!),
        SliverToBoxAdapter(child: CountLine(controller: controller, noun: noun)),
        PagedSliver<T>(controller: controller, itemBuilder: itemBuilder, empty: empty),
      ],
    );
    return showBack ? Scaffold(body: body) : body;
  }
}

/* ------------------------------------------------------------ grievances */

const _presets = <String, (String, Map<String, Object?>, String)>{
  'unassigned': ('No owner yet', {'status': 'open', 'assignee': 'none'}, 'Every open case has an owner.'),
  'unacknowledged': ('Not acknowledged', {'status': 'open', 'acknowledged': 0}, 'Every open case has been acknowledged.'),
  'critical': ('Level 5 cases', {'status': 'open', 'severity': 5}, 'No open case is at Level 5.'),
  'overdue': ('Overdue cases', {'status': 'open', 'sla': 'breached'}, 'No case is past its deadline.'),
};

class GrievanceList extends StatefulWidget {
  const GrievanceList({super.key, this.preset, this.standalone = false});
  final String? preset;
  final bool standalone;

  @override
  State<GrievanceList> createState() => _GrievanceListState();
}

class _GrievanceListState extends State<GrievanceList> with ReloadOnChange {
  String _scope = 'open';
  String _term = '';
  final _debounce = Debouncer();
  late final PagedController<Grievance> _list = PagedController((page) => Repo.grievances(_query, page: page))..refresh();

  Map<String, Object?> get _query {
    final preset = _presets[widget.preset];
    if (preset != null) return {...preset.$2, 'search': _term};
    if (_scope == 'open') return {'status': 'open', 'search': _term};
    if (_scope == 'overdue') return {'status': 'open', 'sla': 'breached', 'search': _term};
    if (_scope == 'confidential') return {'confidentiality': 'confidential', 'search': _term};
    return {'search': _term};
  }

  @override
  void reload() => _list.refresh();

  @override
  void dispose() {
    _debounce.dispose();
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preset = _presets[widget.preset];
    return _ListScaffold<Grievance>(
      title: preset?.$1 ?? 'Grievances',
      showBack: widget.preset != null || widget.standalone,
      controller: _list,
      noun: 'case',
      trailing: addButton(context, 'grievance.create', const NewGrievanceForm()),
      onSearch: (value) => _debounce.run(() {
        _term = value;
        _list.refresh();
      }),
      filters: preset != null
          ? null
          : FilterChips<String>(
              options: const [('open', 'Open'), ('overdue', 'Overdue'), ('confidential', 'Confidential'), ('all', 'All')],
              value: _scope,
              onChanged: (value) {
                setState(() => _scope = value);
                _list.refresh();
              },
            ),
      itemBuilder: (_, g) => GrievanceTile(g),
      empty: Message(
        icon: CupertinoIcons.checkmark_seal,
        title: preset?.$3 ?? (_term.isNotEmpty ? 'No case matches "$_term"' : 'No cases here'),
        body: preset == null && _term.isEmpty ? 'Cases logged on the project appear here.' : null,
      ),
    );
  }
}

/* ------------------------------------------------------------ stakeholders */

class StakeholderList extends StatefulWidget {
  const StakeholderList({super.key, this.reviewOnly = false, this.standalone = false});
  final bool reviewOnly;
  final bool standalone;

  @override
  State<StakeholderList> createState() => _StakeholderListState();
}

class _StakeholderListState extends State<StakeholderList> with ReloadOnChange {
  String _scope = 'all';
  String _term = '';
  final _debounce = Debouncer();
  late final PagedController<Stakeholder> _list = PagedController((page) => Repo.stakeholders(_query, page: page))..refresh();

  Map<String, Object?> get _query {
    if (widget.reviewOnly) return {'review': 'due', 'search': _term};
    if (_scope == 'high') return {'priority': 'high', 'search': _term};
    if (_scope == 'vulnerable') return {'is_vulnerable': 1, 'search': _term};
    return {'search': _term};
  }

  @override
  void reload() => _list.refresh();

  @override
  void dispose() {
    _debounce.dispose();
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ListScaffold<Stakeholder>(
      title: widget.reviewOnly ? 'Due for review' : 'Stakeholders',
      showBack: widget.reviewOnly || widget.standalone,
      controller: _list,
      noun: 'stakeholder',
      trailing: addButton(context, 'stakeholder.create', const NewStakeholderForm()),
      onSearch: (value) => _debounce.run(() {
        _term = value;
        _list.refresh();
      }),
      filters: widget.reviewOnly
          ? null
          : FilterChips<String>(
              options: const [('all', 'Everyone'), ('high', 'High priority'), ('vulnerable', 'Vulnerable')],
              value: _scope,
              onChanged: (value) {
                setState(() => _scope = value);
                _list.refresh();
              },
            ),
      itemBuilder: (_, s) => StakeholderTile(s),
      empty: Message(
        icon: CupertinoIcons.person_2,
        title: _term.isNotEmpty ? 'Nobody matches "$_term"' : (widget.reviewOnly ? 'Nothing is due for review' : 'No stakeholders yet'),
      ),
    );
  }
}

/* ------------------------------------------------------------ engagements */

class EngagementList extends StatefulWidget {
  const EngagementList({super.key, this.standalone = false});
  final bool standalone;

  @override
  State<EngagementList> createState() => _EngagementListState();
}

class _EngagementListState extends State<EngagementList> with ReloadOnChange {
  String _scope = 'all';
  String _term = '';
  final _debounce = Debouncer();
  late final PagedController<Engagement> _list = PagedController((page) => Repo.engagements(_query, page: page))..refresh();

  Map<String, Object?> get _query {
    if (_scope == 'unplanned') return {'unplanned': 1, 'search': _term};
    if (_scope == 'month') {
      final now = DateTime.now();
      return {'from': '${now.year}-${now.month.toString().padLeft(2, '0')}-01', 'search': _term};
    }
    return {'search': _term};
  }

  @override
  void reload() => _list.refresh();

  @override
  void dispose() {
    _debounce.dispose();
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ListScaffold<Engagement>(
      title: 'Engagements',
      showBack: widget.standalone,
      controller: _list,
      noun: 'engagement',
      trailing: addButton(context, 'engagement.log', const NewEngagementForm()),
      onSearch: (value) => _debounce.run(() {
        _term = value;
        _list.refresh();
      }),
      filters: FilterChips<String>(
        options: const [('all', 'All'), ('month', 'This month'), ('unplanned', 'Unplanned')],
        value: _scope,
        onChanged: (value) {
          setState(() => _scope = value);
          _list.refresh();
        },
      ),
      itemBuilder: (_, e) => EngagementTile(e),
      empty: Message(icon: CupertinoIcons.person_3, title: _term.isNotEmpty ? 'Nothing matches "$_term"' : 'No engagements here'),
    );
  }
}

/* ------------------------------------------------------------ commitments */

class CommitmentList extends StatefulWidget {
  const CommitmentList({super.key, this.overdueOnly = true});
  final bool overdueOnly;

  @override
  State<CommitmentList> createState() => _CommitmentListState();
}

class _CommitmentListState extends State<CommitmentList> with ReloadOnChange {
  late bool _overdue = widget.overdueOnly;
  late final PagedController<Commitment> _list =
      PagedController((page) => Repo.commitments(_overdue ? {'overdue': 1} : {}, page: page))..refresh();

  @override
  void reload() => _list.refresh();

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ListScaffold<Commitment>(
      title: 'Commitments',
      showBack: true,
      controller: _list,
      noun: 'commitment',
      filters: FilterChips<bool>(
        options: const [(true, 'Overdue'), (false, 'All')],
        value: _overdue,
        onChanged: (value) {
          setState(() => _overdue = value);
          _list.refresh();
        },
      ),
      itemBuilder: (_, c) => CommitmentTile(c),
      empty: Message(
        icon: CupertinoIcons.checkmark_seal,
        title: _overdue ? 'No commitment is overdue' : 'No commitments yet',
        body: _overdue ? 'Every promise made is on time.' : null,
      ),
    );
  }
}
