import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/session.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'account.dart';
import 'lists.dart';
import 'today.dart';

class _Tab {
  const _Tab(this.label, this.icon, this.selected, this.build, [this.permission]);
  final String label;
  final IconData icon;
  final IconData selected;
  final Widget Function() build;
  final String? permission;
}

final _tabs = [
  _Tab('Today', CupertinoIcons.sun_max, CupertinoIcons.sun_max_fill, () => const TodayScreen()),
  _Tab('Grievances', CupertinoIcons.exclamationmark_bubble, CupertinoIcons.exclamationmark_bubble_fill, () => const GrievanceList(), 'grievance.view'),
  _Tab('Stakeholders', CupertinoIcons.person_2, CupertinoIcons.person_2_fill, () => const StakeholderList(), 'stakeholder.view'),
  _Tab('Engagements', CupertinoIcons.chat_bubble_2, CupertinoIcons.chat_bubble_2_fill, () => const EngagementList(), 'engagement.view'),
  _Tab('Account', CupertinoIcons.person_crop_circle, CupertinoIcons.person_crop_circle_fill, () => const AccountScreen()),
];

/// The tabs, each with its own page stack, under a floating frosted bar.
/// A tab the person's role cannot use is not shown at all.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;
  final _keys = <String, GlobalKey<NavigatorState>>{};

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final visible = _tabs.where((t) => t.permission == null || session.can(t.permission!)).toList();
    if (_index >= visible.length) _index = 0;
    final p = context.palette;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final navigator = _keys[visible[_index].label]?.currentState;
        if (navigator != null && navigator.canPop()) navigator.pop();
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _index,
          children: [
            for (final tab in visible)
              Navigator(
                key: _keys.putIfAbsent(tab.label, GlobalKey<NavigatorState>.new),
                onGenerateRoute: (_) => CupertinoPageRoute(builder: (_) => tab.build()),
              ),
          ],
        ),
        bottomNavigationBar: Frosted(
          opacity: p.isDark ? 0.7 : 0.82,
          child: Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.separator.withValues(alpha: 0.7), width: 0.5))),
            padding: EdgeInsets.only(top: 8, bottom: MediaQuery.of(context).padding.bottom + 4),
            child: Row(children: [
              for (var i = 0; i < visible.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == _index,
                    button: true,
                    label: visible[i].label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        if (i == _index) {
                          // Tapping the current tab goes back to its first page.
                          _keys[visible[i].label]?.currentState?.popUntil((r) => r.isFirst);
                        }
                        setState(() => _index = i);
                      },
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        AnimatedScale(
                          scale: i == _index ? 1.08 : 1,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(i == _index ? visible[i].selected : visible[i].icon, size: 25, color: i == _index ? p.accent : p.tertiary),
                        ),
                        const SizedBox(height: 3),
                        Text(visible[i].label,
                            maxLines: 1,
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: i == _index ? p.accent : p.tertiary)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
