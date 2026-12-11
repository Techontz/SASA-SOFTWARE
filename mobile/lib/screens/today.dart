import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../state/session.dart';
import '../theme.dart';
import '../widgets/paged.dart';
import '../widgets/records.dart';
import '../widgets/ui.dart';
import 'forms.dart';
import 'lists.dart';

class _Attention {
  const _Attention(this.title, this.icon, this.tone, [this.open, this.permission]);
  final String title;
  final IconData icon;
  final Tone tone;
  final Widget Function()? open;
  final String? permission;
}

/// What each landing item is called here, and the list behind it.
final _attention = <String, _Attention>{
  'sla_breach': _Attention('Past the deadline', CupertinoIcons.clock_fill, Tone.danger,
      () => const GrievanceList(preset: 'overdue'), 'grievance.view'),
  'critical_case': _Attention('Level 5 cases', CupertinoIcons.exclamationmark_triangle_fill, Tone.danger,
      () => const GrievanceList(preset: 'critical'), 'grievance.view'),
  'unassigned': _Attention('No owner yet', CupertinoIcons.person_crop_circle_badge_xmark, Tone.warning,
      () => const GrievanceList(preset: 'unassigned'), 'grievance.view'),
  'unacknowledged': _Attention('Not acknowledged', CupertinoIcons.hourglass, Tone.warning,
      () => const GrievanceList(preset: 'unacknowledged'), 'grievance.view'),
  'overdue_commitment': _Attention('Overdue commitments', CupertinoIcons.hand_raised_fill, Tone.warning,
      () => const CommitmentList(), 'commitment.view'),
  'missed_engagement': const _Attention('Missed engagements', CupertinoIcons.calendar_badge_minus, Tone.info),
  'register_review': _Attention('Register to review', CupertinoIcons.person_2_square_stack, Tone.info,
      () => const StakeholderList(reviewOnly: true), 'stakeholder.view'),
};

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> with ReloadOnChange {
  Future<Landing?>? _landing;
  Future<List<Grievance>>? _cases;
  Future<List<Stakeholder>>? _people;
  Future<List<Engagement>>? _meetings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  @override
  void reload() {
    final session = context.read<Session>();
    setState(() {
      _landing = session.can('dashboard.view') ? Repo.landing() : Future.value(null);
      _cases = session.can('grievance.view')
          ? Repo.grievances({'status': 'open'}).then((p) => p.items.take(10).toList())
          : Future.value(const []);
      _people = session.can('stakeholder.view')
          ? Repo.stakeholders({'priority': 'high'}).then((p) => p.items.take(12).toList())
          : Future.value(const []);
      _meetings = session.can('engagement.view')
          ? Repo.engagements({}).then((p) => p.items.take(10).toList())
          : Future.value(const []);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final p = context.palette;
    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        CupertinoSliverRefreshControl(onRefresh: () async {
          reload();
          await _landing;
        }),
        SliverToBoxAdapter(child: _Header(session: session)),
        SliverToBoxAdapter(child: _QuickActions(session: session)),
        if (session.can('dashboard.view'))
          SliverToBoxAdapter(
            child: FutureBuilder<Landing?>(
              future: _landing,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) return const _LandingSkeleton();
                if (snap.hasError) return Message.error(snap.error!, reload);
                final landing = snap.data;
                if (landing == null) return const SizedBox.shrink();
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Figures(kpis: landing.kpis, session: session),
                  _AttentionShelf(actions: landing.actions.where((a) => a.count > 0).toList(), session: session),
                ]);
              },
            ),
          ),
        SliverToBoxAdapter(
          child: _FutureShelf<Grievance>(
            future: _cases,
            title: 'Open cases',
            height: 230,
            onSeeAll: () => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const GrievanceList(standalone: true))),
            builder: (g) => CasePoster(g),
            empty: 'No open cases. Everything raised has been dealt with.',
          ),
        ),
        SliverToBoxAdapter(
          child: _FutureShelf<Stakeholder>(
            future: _people,
            title: 'High-priority stakeholders',
            height: 168,
            onSeeAll: () => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const StakeholderList(standalone: true))),
            builder: (s) => PersonPoster(s),
            empty: 'No high-priority stakeholders yet.',
          ),
        ),
        SliverToBoxAdapter(
          child: _FutureShelf<Engagement>(
            future: _meetings,
            title: 'Recent engagements',
            height: 236,
            onSeeAll: () => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const EngagementList(standalone: true))),
            builder: (e) => EngagementPoster(e),
            empty: 'No engagements logged yet.',
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 36, gutter, 0),
            child: T('SASA Compliance · ${session.project?.name ?? ''}', style: Font.footnote, color: p.tertiary, align: TextAlign.center),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 130)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final top = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(gutter, top + 18, gutter, 26),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: p.isDark
              ? [const Color(0xFF3A1D0E), const Color(0xFF14131A), p.bg]
              : [const Color(0xFFFBE3D0), const Color(0xFFF8EEE7), p.bg],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          T(longDate().toUpperCase(), style: Font.caption, color: p.secondary),
          const Spacer(),
          Artwork(seed: session.user?.name ?? 'SASA', size: 34, circle: true),
        ]),
        const SizedBox(height: 6),
        T('${greeting()},', style: Font.largeTitle),
        T(session.user?.firstName ?? '', style: Font.largeTitle.copyWith(color: p.accent)),
        const SizedBox(height: 10),
        Row(children: [
          Icon(CupertinoIcons.map_pin_ellipse, size: 15, color: p.secondary),
          const SizedBox(width: 6),
          Expanded(child: T(session.project?.name ?? 'No project', style: Font.subhead, color: p.secondary, maxLines: 1)),
        ]),
      ]),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final actions = [
      if (session.can('grievance.create'))
        (CupertinoIcons.exclamationmark_bubble_fill, 'Log a\ngrievance', Tone.warning, () => showForm(context, const NewGrievanceForm())),
      if (session.can('engagement.log'))
        (CupertinoIcons.person_3_fill, 'Log an\nengagement', Tone.accent, () => showForm(context, const NewEngagementForm())),
      if (session.can('stakeholder.create'))
        (CupertinoIcons.person_badge_plus_fill, 'Add a\nstakeholder', Tone.info, () => showForm(context, const NewStakeholderForm())),
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: gutter),
      child: Row(
        spacing: 10,
        children: [
          for (final (icon, label, tone, onTap) in actions)
            Expanded(
              child: Padding(
                padding: EdgeInsets.zero,
                child: Tap(
                  onTap: onTap,
                  semanticLabel: label.replaceAll('\n', ' '),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                    decoration: BoxDecoration(color: context.palette.card, borderRadius: BorderRadius.circular(18)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      IconTile(icon, tone: tone, size: 36),
                      const SizedBox(height: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: T(label, style: Font.subhead, weight: FontWeight.w600, maxLines: 2),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Figures extends StatelessWidget {
  const _Figures({required this.kpis, required this.session});
  final List<Kpi> kpis;
  final Session session;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Kpi? pick(String key) => kpis.where((k) => k.key == key).firstOrNull;
    final figures = [
      if (session.can('grievance.view')) (pick('grievances_open'), 'Open cases'),
      if (session.can('engagement.view')) (pick('engagements_completed'), 'Engagements'),
      if (session.can('stakeholder.view')) (pick('total_stakeholders'), 'Stakeholders'),
    ].where((f) => f.$1 != null).toList();
    if (figures.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader('Last 90 days'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: gutter),
        child: Row(spacing: 10, children: [
          for (final (kpi, label) in figures)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: T('${kpi!.value ?? '0'}', style: Font.title1.copyWith(fontSize: 30), maxLines: 1),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: T(label, style: Font.footnote, color: p.secondary, maxLines: 1),
                  ),
                ]),
              ),
            ),
        ]),
      ),
    ]);
  }
}

class _AttentionShelf extends StatelessWidget {
  const _AttentionShelf({required this.actions, required this.session});
  final List<CriticalAction> actions;
  final Session session;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (actions.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader('Needs attention'),
        Group(children: [
          Row2(
            leading: const IconTile(CupertinoIcons.checkmark_seal_fill, tone: Tone.success),
            title: 'Nothing needs you right now',
            subtitle: 'No overdue cases, missed engagements or overdue commitments.',
          ),
        ]),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader('Needs attention'),
      Shelf(
        height: 150,
        children: [
          for (final action in actions)
            Builder(builder: (context) {
              final known = _attention[action.kind];
              final allowed = known?.open != null && (known!.permission == null || session.can(known.permission!));
              final (fg, bg) = p.tone(known?.tone ?? Tone.warning);
              return Tap(
                onTap: allowed ? () => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => known.open!())) : null,
                semanticLabel: '${action.count} ${known?.title ?? action.label}',
                child: Container(
                  width: 168,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: bg, width: 1.2)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(known?.icon ?? CupertinoIcons.exclamationmark_circle_fill, color: fg, size: 20),
                      const Spacer(),
                      if (allowed) Icon(CupertinoIcons.chevron_right, size: 14, color: p.tertiary),
                    ]),
                    const Spacer(),
                    T('${action.count}', style: Font.title1.copyWith(fontSize: 34, color: fg)),
                    T(known?.title ?? plain(action.label), style: Font.subhead, weight: FontWeight.w600, maxLines: 2),
                  ]),
                ),
              );
            }),
        ],
      ),
    ]);
  }
}

class _FutureShelf<X> extends StatelessWidget {
  const _FutureShelf({
    required this.future,
    required this.title,
    required this.height,
    required this.builder,
    required this.empty,
    this.onSeeAll,
  });
  final Future<List<X>>? future;
  final String title;
  final double height;
  final Widget Function(X) builder;
  final String empty;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<X>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.done && !snap.hasError && (snap.data?.isEmpty ?? true)) {
          // A shelf the person's role cannot use, or with nothing in it, is a short note at most.
          if (future == null) return const SizedBox.shrink();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionHeader(title),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: gutter),
              child: T(empty, style: Font.subhead, color: context.palette.secondary),
            ),
          ]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(title, action: 'See all', onAction: onSeeAll),
          if (snap.hasError)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: gutter),
              child: T(snap.error.toString(), style: Font.subhead, color: context.palette.secondary),
            )
          else if (snap.connectionState != ConnectionState.done)
            Shelf(height: height, children: List.generate(3, (_) => Skeleton(width: 200, height: height - 20, radius: 18)))
          else
            Shelf(height: height, children: snap.data!.map(builder).toList()),
        ]);
      },
    );
  }
}

class _LandingSkeleton extends StatelessWidget {
  const _LandingSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(gutter, 28, gutter, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Skeleton(width: 140, height: 22),
          SizedBox(height: 14),
          Row(children: [
            Expanded(child: Skeleton(height: 84, radius: 18)),
            SizedBox(width: 10),
            Expanded(child: Skeleton(height: 84, radius: 18)),
            SizedBox(width: 10),
            Expanded(child: Skeleton(height: 84, radius: 18)),
          ]),
        ]),
      );
}
