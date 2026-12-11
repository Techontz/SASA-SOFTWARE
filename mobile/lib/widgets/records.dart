import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../api/models.dart';
import '../format.dart';
import '../screens/details.dart';
import '../theme.dart';
import 'ui.dart';

void openGrievance(BuildContext context, int id) =>
    Navigator.of(context).push(CupertinoPageRoute(builder: (_) => GrievanceDetail(id: id)));
void openStakeholder(BuildContext context, int id) =>
    Navigator.of(context).push(CupertinoPageRoute(builder: (_) => StakeholderDetail(id: id)));
void openEngagement(BuildContext context, int id) =>
    Navigator.of(context).push(CupertinoPageRoute(builder: (_) => EngagementDetail(id: id)));

IconData grievanceIcon(Grievance g) {
  if (g.isAnonymous) return CupertinoIcons.eye_slash_fill;
  if (g.confidentiality == 'confidential') return CupertinoIcons.lock_fill;
  return CupertinoIcons.exclamationmark_bubble_fill;
}

/// A case in a list.
class GrievanceTile extends StatelessWidget {
  const GrievanceTile(this.g, {super.key});
  final Grievance g;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sla = slaLabel(g);
    return Tap(
      onTap: () => openGrievance(context, g.id),
      scale: 0.985,
      semanticLabel: '${g.reference}, ${g.headline}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Artwork(seed: g.category ?? g.reference, size: 52, icon: grievanceIcon(g)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                T(g.reference, style: Font.footnote, color: p.secondary, weight: FontWeight.w600),
                const Spacer(),
                T(relativeDay(g.receivedAt), style: Font.footnote, color: p.tertiary),
              ]),
              const SizedBox(height: 3),
              T(g.headline, style: Font.headline, maxLines: 2),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                Tag(plain(g.statusLabel), tone: statusTone(g.status)),
                if (g.severity != null) Tag('Level ${g.severity}', tone: severityTone(g.severity)),
                if (sla != null) Tag(sla.$1, tone: sla.$2, icon: CupertinoIcons.clock),
                if (g.confidentiality != 'normal') Tag(humanise(g.confidentiality), tone: Tone.warning),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A person or group in a list, with a round portrait like an artist.
class StakeholderTile extends StatelessWidget {
  const StakeholderTile(this.s, {super.key});
  final Stakeholder s;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tap(
      onTap: () => openStakeholder(context, s.id),
      scale: 0.985,
      semanticLabel: s.name,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 10),
        child: Row(children: [
          Artwork(seed: s.name, size: 52, circle: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              T(s.name, style: Font.headline, maxLines: 1),
              const SizedBox(height: 2),
              T([s.typeLabel, s.place].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
                  style: Font.footnote, color: p.secondary, maxLines: 1),
            ]),
          ),
          if (s.priority != null) Tag(humanise(s.priority), tone: priorityTone(s.priority)),
          if (s.isVulnerable) ...[const SizedBox(width: 6), const Tag('Vulnerable', tone: Tone.info)],
        ]),
      ),
    );
  }
}

class EngagementTile extends StatelessWidget {
  const EngagementTile(this.e, {super.key});
  final Engagement e;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final total = e.attendance['total'];
    return Tap(
      onTap: () => openEngagement(context, e.id),
      scale: 0.985,
      semanticLabel: e.topic,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 12),
        child: Row(children: [
          _DateBlock(date: e.heldAt),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              T(e.topic, style: Font.headline, maxLines: 2),
              const SizedBox(height: 3),
              T([humanise(e.method), e.place, if (total != null) '$total attended'].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
                  style: Font.footnote, color: p.secondary, maxLines: 2),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.date});
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(12)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(date == null ? '' : months[date!.month - 1], style: Font.caption.copyWith(color: p.accent, fontSize: 10.5)),
        Text(date == null ? '?' : '${date!.day}', style: Font.title3.copyWith(color: p.ink, height: 1.05)),
      ]),
    );
  }
}

class CommitmentTile extends StatelessWidget {
  const CommitmentTile(this.c, {super.key});
  final Commitment c;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final days = c.daysUntilDue;
    final due = c.isOverdue
        ? ('Overdue${days != null ? ' by ${-days}d' : ''}', Tone.danger)
        : (days == null ? ('No due date', Tone.neutral) : (days == 0 ? ('Due today', Tone.warning) : ('Due in ${days}d', Tone.neutral)));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconTile(CupertinoIcons.hand_raised_fill, tone: c.isOverdue ? Tone.danger : Tone.accent, size: 40),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            T(c.reference, style: Font.footnote, color: p.secondary, weight: FontWeight.w600),
            const SizedBox(height: 2),
            T(c.text, style: Font.body, maxLines: 3),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              Tag(due.$1, tone: due.$2, icon: CupertinoIcons.calendar),
              if (c.statusLabel.isNotEmpty) Tag(plain(c.statusLabel), tone: Tone.neutral),
              if (c.owner != null) Tag(c.owner!.name, tone: Tone.neutral, icon: CupertinoIcons.person_fill),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// A tall poster card for a case, for the shelves on Today.
class CasePoster extends StatelessWidget {
  const CasePoster(this.g, {super.key, this.width = 220});
  final Grievance g;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = artworkFor(g.category ?? g.reference);
    final sla = slaLabel(g);
    return Tap(
      onTap: () => openGrievance(context, g.id),
      semanticLabel: '${g.reference}, ${g.headline}',
      child: Container(
        width: width,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(colors: [colors[0], colors[1]], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(grievanceIcon(g), color: Colors.white.withValues(alpha: 0.9), size: 18),
            const SizedBox(width: 6),
            Text(g.reference, style: Font.footnote.copyWith(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w700)),
          ]),
          const Spacer(),
          Text(g.headline,
              maxLines: 3, overflow: TextOverflow.ellipsis, style: Font.title3.copyWith(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 10),
          _GlassLabel(text: [plain(g.statusLabel), if (sla != null) sla.$1].join(' · ')),
        ]),
      ),
    );
  }
}

class _GlassLabel extends StatelessWidget {
  const _GlassLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.28), borderRadius: BorderRadius.circular(8)),
        child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: Font.footnote.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
      );
}

/// A round portrait with the name below, like an artist on a music shelf.
class PersonPoster extends StatelessWidget {
  const PersonPoster(this.s, {super.key});
  final Stakeholder s;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tap(
      onTap: () => openStakeholder(context, s.id),
      semanticLabel: s.name,
      child: SizedBox(
        width: 112,
        child: Column(children: [
          Artwork(seed: s.name, size: 104, circle: true),
          const SizedBox(height: 8),
          T(s.name, style: Font.subhead, weight: FontWeight.w600, maxLines: 1, align: TextAlign.center),
          T(s.typeLabel, style: Font.footnote, color: p.secondary, maxLines: 1, align: TextAlign.center),
        ]),
      ),
    );
  }
}

/// A wide card for an engagement, like a show's landscape still.
class EngagementPoster extends StatelessWidget {
  const EngagementPoster(this.e, {super.key});
  final Engagement e;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final colors = artworkFor(e.method ?? e.topic);
    return Tap(
      onTap: () => openEngagement(context, e.id),
      semanticLabel: e.topic,
      child: SizedBox(
        width: 260,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 146,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(colors: colors, begin: Alignment.bottomLeft, end: Alignment.topRight),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(CupertinoIcons.person_3_fill, color: Colors.white.withValues(alpha: 0.9), size: 22),
              const Spacer(),
              Text(formatDate(e.heldAt).toUpperCase(), style: Font.caption.copyWith(color: Colors.white.withValues(alpha: 0.85))),
              const SizedBox(height: 2),
              Text(humanise(e.method), maxLines: 1, style: Font.headline.copyWith(color: Colors.white)),
            ]),
          ),
          const SizedBox(height: 8),
          T(e.topic, style: Font.subhead, weight: FontWeight.w600, maxLines: 2),
          if (e.place != null) T(e.place!, style: Font.footnote, color: p.secondary, maxLines: 1),
        ]),
      ),
    );
  }
}
