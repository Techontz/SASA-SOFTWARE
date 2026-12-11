import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../theme.dart';
import '../widgets/paged.dart';
import '../widgets/records.dart';
import '../widgets/ui.dart';

/// A record page: a big gradient "artwork" header that fades into the page,
/// then the details, like an album or a show.
class _DetailPage extends StatefulWidget {
  const _DetailPage({
    required this.seed,
    required this.icon,
    required this.kicker,
    required this.title,
    required this.badges,
    required this.children,
    this.circle = false,
    this.subtitle,
  });

  final String seed;
  final IconData? icon;
  final String kicker;
  final String title;
  final String? subtitle;
  final List<Widget> badges;
  final List<Widget> children;
  final bool circle;

  @override
  State<_DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<_DetailPage> {
  final _scroll = ScrollController();
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => setState(() => _offset = _scroll.offset));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final top = MediaQuery.of(context).padding.top;
    final colors = artworkFor(widget.seed);
    final barOpacity = ((_offset - 180) / 60).clamp(0.0, 1.0);

    return Scaffold(
      body: Stack(children: [
        CustomScrollView(
          controller: _scroll,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(gutter, top + 64, gutter, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors[1].withValues(alpha: p.isDark ? 0.95 : 0.35), p.bg],
                  ),
                ),
                child: Column(children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: widget.circle ? null : BorderRadius.circular(22),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 30, offset: const Offset(0, 14))],
                    ),
                    child: Artwork(seed: widget.seed, size: 168, radius: 22, icon: widget.icon, circle: widget.circle),
                  ),
                  const SizedBox(height: 20),
                  T(widget.kicker.toUpperCase(), style: Font.caption, color: p.accent, align: TextAlign.center),
                  const SizedBox(height: 6),
                  T(widget.title, style: Font.title1, align: TextAlign.center),
                  if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    T(widget.subtitle!, style: Font.subhead, color: p.secondary, align: TextAlign.center),
                  ],
                  const SizedBox(height: 14),
                  Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: widget.badges),
                ]),
              ),
            ),
            SliverList.list(children: widget.children),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Opacity(
            opacity: barOpacity,
            child: Frosted(
              opacity: 0.85,
              child: SizedBox(
                height: top + 50,
                child: Padding(
                  padding: EdgeInsets.only(top: top, left: 60, right: 60),
                  child: Center(child: T(widget.title, style: Font.headline, maxLines: 1)),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: top + 6,
          left: 12,
          child: Tap(
            onTap: () => Navigator.of(context).maybePop(),
            semanticLabel: 'Back',
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
              child: const Icon(CupertinoIcons.chevron_back, color: Colors.white, size: 20),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Loads a record and shows a spinner, an error or the page.
class _Loader<X> extends StatefulWidget {
  const _Loader({required this.load, required this.builder});
  final Future<X> Function() load;
  final Widget Function(X) builder;

  @override
  State<_Loader<X>> createState() => _LoaderState<X>();
}

class _LoaderState<X> extends State<_Loader<X>> with ReloadOnChange {
  late Future<X> _future = widget.load();

  @override
  void reload() => setState(() => _future = widget.load());

  @override
  Widget build(BuildContext context) => FutureBuilder<X>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(
              appBar: AppBar(backgroundColor: Colors.transparent, leading: const BackButton()),
              body: Message.error(snap.error!, reload),
            );
          }
          if (!snap.hasData) return const Scaffold(body: Center(child: CupertinoActivityIndicator(radius: 14)));
          return widget.builder(snap.data as X);
        },
      );
}

/// Labelled facts in a card.
class _Facts extends StatelessWidget {
  const _Facts(this.title, this.facts);
  final String title;
  final List<(String, String?)> facts;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shown = facts.where((f) => f.$2 != null && f.$2!.trim().isNotEmpty).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(title, top: 22),
      Group(children: [
        for (final (label, value) in shown)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 118, child: T(label, style: Font.subhead, color: p.secondary)),
              Expanded(child: T(value!, style: Font.subhead)),
            ]),
          ),
      ]),
    ]);
  }
}

/// A block of free text, such as what the complainant said.
class _Prose extends StatelessWidget {
  const _Prose(this.title, this.text);
  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.trim().isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(title, top: 22),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: gutter),
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(color: context.palette.card, borderRadius: BorderRadius.circular(16)),
        child: T(text!, style: Font.body),
      ),
    ]);
  }
}

/* ------------------------------------------------------------ grievance */

class GrievanceDetail extends StatelessWidget {
  const GrievanceDetail({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) => _Loader<Grievance>(load: () => Repo.grievance(id), builder: (g) => _GrievanceView(g));
}

class _GrievanceView extends StatelessWidget {
  const _GrievanceView(this.g);
  final Grievance g;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sla = slaLabel(g);
    final who = g.complainant;
    return _DetailPage(
      seed: g.category ?? g.reference,
      icon: grievanceIcon(g),
      kicker: [g.reference, if (g.category != null) g.category!].join(' · '),
      title: g.headline,
      subtitle: [g.channelLabel, relativeDay(g.receivedAt)].where((x) => x.isNotEmpty).join(' · '),
      badges: [
        Tag(plain(g.statusLabel), tone: statusTone(g.status)),
        if (g.severity != null) Tag(plain(g.severityLabel ?? 'Level ${g.severity}'), tone: severityTone(g.severity)),
        if (sla != null) Tag(sla.$1, tone: sla.$2, icon: CupertinoIcons.clock),
        if (g.confidentiality != 'normal')
          Tag(humanise(g.confidentiality), tone: Tone.warning, icon: g.isAnonymous ? CupertinoIcons.eye_slash : CupertinoIcons.lock),
      ],
      children: [
        _Prose('Their account', g.description),
        _Prose('What they want done', g.desiredResolution),
        if (who != null)
          _Facts('Who raised it', [
            ('Name', who['name'] as String?),
            ('Phone', who['phone'] as String?),
            ('Email', who['email'] as String?),
            ('Address', who['address'] as String?),
            ('They are a', humanise(g.complainantType)),
            ('Language', humanise(g.complainantLanguage)),
          ])
        else
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHeader('Who raised it', top: 22),
            Group(children: [
              Row2(
                leading: const IconTile(CupertinoIcons.lock_shield_fill, tone: Tone.warning),
                title: g.isAnonymous ? 'Anonymous case' : 'Identity withheld',
                subtitle: plain(g.identityWithheldReason) .isNotEmpty
                    ? plain(g.identityWithheldReason)
                    : (g.isAnonymous ? 'No identity was recorded.' : 'Only the handling group can see who raised this case.'),
              ),
            ]),
          ]),
        if (g.stakeholder != null) ...[
          const SectionHeader('In the register', top: 22),
          Group(children: [
            Row2(
              leading: Artwork(seed: g.stakeholder!.name, size: 36, circle: true),
              title: g.stakeholder!.name,
              subtitle: g.stakeholder!.reference,
              onTap: () => openStakeholder(context, g.stakeholder!.id),
            ),
          ]),
        ],
        _Facts('Handling', [
          ('Owner', g.assignedTo?.name ?? g.assignedTeam ?? 'Not assigned yet'),
          ('Acknowledged', g.acknowledgedAt == null ? 'Not yet' : formatDateTime(g.acknowledgedAt)),
          ('Resolve by', g.resolutionDueAt == null ? null : formatDate(g.resolutionDueAt, withYear: true)),
          ('Days open', g.daysOpen?.toString()),
          ('Where', g.place),
          ('Place detail', g.locationText != g.place ? g.locationText : null),
        ]),
        _Prose('Resolution', g.resolutionSummary),
        if (g.followUps.isNotEmpty || g.escalations.isNotEmpty || g.assignments.isNotEmpty) ...[
          const SectionHeader('Timeline', top: 22),
          Group(children: [
            for (final item in [
              ...g.followUps.map((f) => (
                    DateTime.tryParse('${f['created_at']}')?.toLocal(),
                    humanise(f['type'] as String?).isEmpty ? 'Follow-up' : humanise(f['type'] as String?),
                    [f['body'], f['author']].whereType<String>().join(' · '),
                    CupertinoIcons.text_bubble_fill,
                  )),
              ...g.assignments.map((a) => (
                    DateTime.tryParse('${a['assigned_at']}')?.toLocal(),
                    'Assigned to ${a['assigned_to'] ?? a['assigned_team'] ?? 'someone'}',
                    [a['reason'], if (a['assigned_by'] != null) 'by ${a['assigned_by']}'].whereType<String>().join(' · '),
                    CupertinoIcons.person_crop_circle_badge_checkmark,
                  )),
              ...g.escalations.map((e) => (
                    DateTime.tryParse('${e['escalated_at']}')?.toLocal(),
                    'Escalated to level ${e['to_level']}',
                    [e['reason'], e['escalated_to']].whereType<String>().join(' · '),
                    CupertinoIcons.arrow_up_circle_fill,
                  )),
            ]..sort((a, b) => (b.$1 ?? DateTime(0)).compareTo(a.$1 ?? DateTime(0))))
              Row2(
                leading: IconTile(item.$4, tone: Tone.neutral),
                title: item.$2,
                subtitle: [item.$3, formatDateTime(item.$1)].where((x) => x.isNotEmpty).join('\n'),
              ),
          ]),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 24, gutter, 0),
          child: T('Investigation, findings and closure are recorded on the SASA website.',
              style: Font.footnote, color: p.tertiary, align: TextAlign.center),
        ),
      ],
    );
  }
}

/* ------------------------------------------------------------ stakeholder */

class StakeholderDetail extends StatelessWidget {
  const StakeholderDetail({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) => _Loader<(Stakeholder, List<TimelineItem>)>(
        load: () async => (await Repo.stakeholder(id), await Repo.timeline(id).catchError((_) => <TimelineItem>[])),
        builder: (data) => _StakeholderView(data.$1, data.$2),
      );
}

class _StakeholderView extends StatelessWidget {
  const _StakeholderView(this.s, this.timeline);
  final Stakeholder s;
  final List<TimelineItem> timeline;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final a = s.assessment;
    final counts = s.counts;
    return _DetailPage(
      seed: s.name,
      icon: null,
      circle: true,
      kicker: [s.reference, s.typeLabel].where((x) => x.isNotEmpty).join(' · '),
      title: s.name,
      subtitle: [s.organisation, s.place].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
      badges: [
        if (s.priority != null) Tag('${humanise(s.priority)} priority', tone: priorityTone(s.priority)),
        if (s.isVulnerable) const Tag('Vulnerable', tone: Tone.info),
        if (s.reviewDue) const Tag('Review due', tone: Tone.warning, icon: CupertinoIcons.clock),
      ],
      children: [
        if (counts != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 0),
            child: Row(children: [
              for (final (key, label) in [('engagements', 'Engagements'), ('grievances', 'Cases'), ('commitments', 'Commitments')])
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      T('${counts[key] ?? 0}', style: Font.title2),
                      T(label, style: Font.footnote, color: p.secondary),
                    ]),
                  ),
                ),
            ]),
          ),
        _Facts('Contact', [
          ('Phone', s.phone),
          ('Email', s.email),
          ('Language', humanise(s.language)),
          ('Contact by', humanise(s.contactMethod)),
          ('Address', s.address),
          ('Owner', s.owner?.name),
        ]),
        if (a != null)
          _Facts('Assessment', [
            ('Influence', humanise(a['influence'] as String?)),
            ('Interest', humanise(a['interest'] as String?)),
            ('Power', humanise(a['power'] as String?)),
            ('Impact', humanise(a['impact'] as String?)),
            ('Score', a['score']?.toString()),
          ]),
        _Prose('Concerns and expectations', s.concerns),
        _Prose('Notes', s.notes),
        if (timeline.isNotEmpty) ...[
          const SectionHeader('History', top: 22),
          Group(inset: 60, children: [
            for (final item in timeline.take(30))
              Row2(
                leading: IconTile(
                  item.type.contains('grievance')
                      ? CupertinoIcons.exclamationmark_bubble_fill
                      : item.type.contains('commitment')
                          ? CupertinoIcons.hand_raised_fill
                          : CupertinoIcons.person_3_fill,
                  tone: item.type.contains('grievance') ? Tone.warning : Tone.accent,
                ),
                title: item.title,
                subtitle: [item.reference, item.subtitle, relativeDay(item.at)].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
                onTap: item.type.contains('grievance')
                    ? () => openGrievance(context, item.id)
                    : item.type.contains('engagement')
                        ? () => openEngagement(context, item.id)
                        : null,
              ),
          ]),
        ],
      ],
    );
  }
}

/* ------------------------------------------------------------ engagement */

class EngagementDetail extends StatelessWidget {
  const EngagementDetail({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) => _Loader<Engagement>(load: () => Repo.engagement(id), builder: (e) => _EngagementView(e));
}

class _EngagementView extends StatelessWidget {
  const _EngagementView(this.e);
  final Engagement e;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final at = e.attendance;
    final groups = [
      ('Women', at['female']),
      ('Men', at['male']),
      ('Young people', at['youth']),
      ('Elderly', at['elderly']),
      ('Disability', at['disability']),
      ('Vulnerable', at['vulnerable']),
    ].where((g) => g.$2 != null).toList();
    return _DetailPage(
      seed: e.method ?? e.topic,
      icon: CupertinoIcons.person_3_fill,
      kicker: [e.reference, humanise(e.method)].where((x) => x.isNotEmpty).join(' · '),
      title: e.topic,
      subtitle: [formatDateTime(e.heldAt), e.place].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
      badges: [
        Tag(humanise(e.status), tone: statusTone(e.status)),
        if (e.plannedLabel != null) Tag(plain(e.plannedLabel), tone: Tone.neutral),
        if (e.phase != null) Tag(humanise(e.phase), tone: Tone.neutral),
      ],
      children: [
        if (at['total'] != null) ...[
          const SectionHeader('Who came', top: 22),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: gutter),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                T('${at['total']}', style: Font.title1.copyWith(fontSize: 40)),
                const SizedBox(width: 8),
                Padding(padding: const EdgeInsets.only(bottom: 7), child: T('attended', style: Font.subhead, color: p.secondary)),
              ]),
              if (groups.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final (label, n) in groups) Tag('$n $label', tone: Tone.neutral)]),
              ],
            ]),
          ),
        ],
        _Facts('Details', [
          ('Facilitator', e.facilitator?.name),
          ('Venue', e.venue),
          ('Organised by', e.organisedBy),
          ('Phase', humanise(e.phase)),
        ]),
        _Prose('Aim', e.aim),
        _Prose('Discussion', e.discussion),
        _Prose('Outcomes', e.outcomes),
        if (e.stakeholders.isNotEmpty) ...[
          const SectionHeader('Stakeholders present', top: 22),
          Shelf(height: 132, children: [
            for (final s in e.stakeholders)
              Tap(
                onTap: () => openStakeholder(context, s.id),
                semanticLabel: s.name,
                child: SizedBox(
                  width: 86,
                  child: Column(children: [
                    Artwork(seed: s.name, size: 76, circle: true),
                    const SizedBox(height: 8),
                    T(s.name, style: Font.footnote, weight: FontWeight.w600, maxLines: 2, align: TextAlign.center),
                  ]),
                ),
              ),
          ]),
        ],
      ],
    );
  }
}
