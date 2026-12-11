import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/session.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'lists.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final user = session.user;
    final p = context.palette;
    return LargeTitlePage(
      title: 'Account',
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, 0),
            child: Row(children: [
              Artwork(seed: user?.name ?? 'SASA', size: 72, circle: true),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  T(user?.name ?? '', style: Font.title2),
                  T(user?.email ?? '', style: Font.subhead, color: p.secondary),
                  if (session.project != null) ...[
                    const SizedBox(height: 6),
                    Tag(session.project!.roleName, tone: Tone.accent),
                  ],
                ]),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHeader('Project'),
            Group(inset: 60, children: [
              for (final project in session.projects)
                Row2(
                  leading: Artwork(seed: project.name, size: 32, radius: 8, label: project.code.isEmpty ? null : project.code.substring(0, project.code.length.clamp(0, 2))),
                  title: project.name,
                  subtitle: [project.code, project.country].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
                  trailing: project.id == session.project?.id ? Icon(CupertinoIcons.checkmark_alt, color: p.accent, size: 20) : null,
                  onTap: project.id == session.project?.id
                      ? null
                      : () async {
                          await session.switchProject(project.id);
                          if (context.mounted) toast(context, 'Now working on ${project.name}');
                        },
                ),
            ]),
            if (session.can('commitment.view')) ...[
              const SectionHeader('Shortcuts'),
              Group(inset: 60, children: [
                Row2(
                  leading: const IconTile(CupertinoIcons.hand_raised_fill, tone: Tone.warning),
                  title: 'Overdue commitments',
                  onTap: () => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const CommitmentList())),
                ),
                if (session.can('stakeholder.view'))
                  Row2(
                    leading: const IconTile(CupertinoIcons.person_2_square_stack, tone: Tone.info),
                    title: 'Register entries to review',
                    onTap: () => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const StakeholderList(reviewOnly: true))),
                  ),
              ]),
            ],
            const SectionHeader('Appearance'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: gutter),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<Appearance>(
                  groupValue: session.appearance,
                  backgroundColor: p.card,
                  thumbColor: p.isDark ? const Color(0xFF3A4457) : Colors.white,
                  children: {
                    for (final (value, label) in [(Appearance.dark, 'Dark'), (Appearance.light, 'Light'), (Appearance.system, 'Match phone')])
                      value: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: T(label, style: Font.subhead, weight: FontWeight.w600)),
                  },
                  onValueChanged: (value) {
                    if (value != null) session.setAppearance(value);
                  },
                ),
              ),
            ),
            const SectionHeader('Signed in'),
            Group(children: [
              if (user?.organisation != null) Row2(title: 'Organisation', value: user!.organisation),
              if (user?.jobTitle != null) Row2(title: 'Job title', value: user!.jobTitle),
              Row2(
                title: 'Sign out',
                titleColor: p.tone(Tone.danger).$1,
                onTap: () async {
                  final confirmed = await showCupertinoDialog<bool>(
                    context: context,
                    builder: (dialogContext) => CupertinoAlertDialog(
                      title: const Text('Sign out of SASA?'),
                      content: const Text('You will need your email and password to sign in again.'),
                      actions: [
                        CupertinoDialogAction(child: const Text('Cancel'), onPressed: () => Navigator.of(dialogContext).pop(false)),
                        CupertinoDialogAction(isDestructiveAction: true, child: const Text('Sign out'), onPressed: () => Navigator.of(dialogContext).pop(true)),
                      ],
                    ),
                  );
                  if (confirmed == true) await session.signOut();
                },
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Center(child: T('SASA Compliance · version 1.0', style: Font.footnote, color: p.tertiary)),
            ),
          ]),
        ),
      ],
    );
  }
}
