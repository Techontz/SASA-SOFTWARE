import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api.dart';
import '../format.dart';
import '../theme.dart';

/// A tap target that dims and shrinks a little when pressed, with a light tap.
class Tap extends StatefulWidget {
  const Tap({super.key, required this.child, this.onTap, this.scale = 0.97, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap!();
        },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: AnimatedOpacity(opacity: _down ? 0.75 : 1, duration: const Duration(milliseconds: 140), child: widget.child),
        ),
      ),
    );
  }
}

/// Text in the app's type scale, coloured from the palette.
class T extends StatelessWidget {
  const T(this.text, {super.key, this.style = Font.body, this.color, this.maxLines, this.align, this.weight});
  final String text;
  final TextStyle style;
  final Color? color;
  final int? maxLines;
  final TextAlign? align;
  final FontWeight? weight;

  @override
  Widget build(BuildContext context) => Text(
        text,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textAlign: align,
        style: style.copyWith(color: color ?? context.palette.ink, fontWeight: weight),
      );
}

/// A status badge. Always a word, never colour alone.
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.tone = Tone.neutral, this.icon});
  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = context.palette.tone(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 4)],
        Text(label, style: Font.footnote.copyWith(color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
      ]),
    );
  }
}

/// Two colours picked from a name, so every record gets its own "artwork",
/// the way albums and shows do.
List<Color> artworkFor(String seed) {
  const pairs = [
    [Color(0xFFEE8A45), Color(0xFF8E2C14)],
    [Color(0xFF3FA7B8), Color(0xFF123B5A)],
    [Color(0xFF8B7CF6), Color(0xFF2E1F6B)],
    [Color(0xFFE85D75), Color(0xFF5B1530)],
    [Color(0xFF4CC38A), Color(0xFF0F4A3A)],
    [Color(0xFFF2B84B), Color(0xFF7A3E10)],
    [Color(0xFF5B8DEF), Color(0xFF1B2D6B)],
    [Color(0xFFD46FD0), Color(0xFF4A1650)],
  ];
  var hash = 0;
  for (final unit in seed.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return pairs[hash % pairs.length];
}

class Artwork extends StatelessWidget {
  const Artwork({super.key, required this.seed, this.size = 48, this.radius = 12, this.icon, this.label, this.circle = false});
  final String seed;
  final double size;
  final double radius;
  final IconData? icon;
  final String? label;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final colors = artworkFor(seed);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: circle ? null : BorderRadius.circular(radius),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, color: Colors.white.withValues(alpha: 0.92), size: size * 0.42)
          : Text(label ?? initials(seed),
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.36, letterSpacing: -0.5)),
    );
  }
}

/// A screen with a big title that shrinks into a blurred bar as you scroll,
/// like the iPhone's own apps.
class LargeTitlePage extends StatelessWidget {
  const LargeTitlePage({
    super.key,
    required this.title,
    required this.slivers,
    this.trailing,
    this.onRefresh,
    this.controller,
    this.subtitle,
    this.showBack = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> slivers;
  final Widget? trailing;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return CustomScrollView(
      controller: controller,
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        CupertinoSliverNavigationBar(
          largeTitle: Text(title, style: Font.largeTitle.copyWith(color: p.ink)),
          middle: null,
          alwaysShowMiddle: false,
          backgroundColor: p.bg.withValues(alpha: 0.78),
          border: Border(bottom: BorderSide(color: p.separator.withValues(alpha: 0.6), width: 0.5)),
          automaticallyImplyLeading: showBack,
          previousPageTitle: showBack ? 'Back' : null,
          trailing: trailing,
          stretch: true,
        ),
        if (onRefresh != null) CupertinoSliverRefreshControl(onRefresh: onRefresh),
        if (subtitle != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
              child: T(subtitle!, style: Font.subhead, color: p.secondary),
            ),
          ),
        ...slivers,
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }
}

/// A heading over a shelf or group, with an optional "See all".
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.top = 28});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final double top;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, top, gutter - 4, 12),
      child: Row(children: [
        Expanded(child: T(title, style: Font.title2)),
        if (action != null && onAction != null)
          Tap(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(children: [
                T(action!, style: Font.subhead, color: p.accent, weight: FontWeight.w600),
                Icon(CupertinoIcons.chevron_right, size: 14, color: p.accent),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// A horizontally scrolling row of cards.
class Shelf extends StatelessWidget {
  const Shelf({super.key, required this.height, required this.children, this.spacing = 12});
  final double height;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: gutter),
          itemCount: children.length,
          separatorBuilder: (_, __) => SizedBox(width: spacing),
          itemBuilder: (_, index) => children[index],
        ),
      );
}

/// A rounded card holding rows, separated by hairlines.
class Group extends StatelessWidget {
  const Group({super.key, required this.children, this.margin = const EdgeInsets.symmetric(horizontal: gutter), this.inset = 16});
  final List<Widget> children;
  final EdgeInsets margin;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0) items.add(Padding(padding: EdgeInsets.only(left: inset), child: Divider(height: 0.5, thickness: 0.5, color: p.separator)));
      items.add(children[index]);
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: items),
    );
  }
}

/// One line in a group: an optional leading widget, a title, a value and a chevron.
class Row2 extends StatelessWidget {
  const Row2({super.key, required this.title, this.subtitle, this.leading, this.value, this.trailing, this.onTap, this.titleColor});
  final String title;
  final String? subtitle;
  final Widget? leading;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tap(
      onTap: onTap,
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              T(title, style: Font.body, color: titleColor, maxLines: 2),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                T(subtitle!, style: Font.footnote, color: p.secondary, maxLines: 3),
              ],
            ]),
          ),
          if (value != null) ...[const SizedBox(width: 10), T(value!, style: Font.body, color: p.secondary)],
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          if (onTap != null) ...[const SizedBox(width: 6), Icon(CupertinoIcons.chevron_right, size: 15, color: p.tertiary)],
        ]),
      ),
    );
  }
}

/// A small rounded icon tile, as in Settings.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.tone = Tone.accent, this.size = 30});
  final IconData icon;
  final Tone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = context.palette.tone(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.28)),
      child: Icon(icon, size: size * 0.55, color: fg),
    );
  }
}

/// Pill-shaped filters, like the chips across the top of a streaming app.
class FilterChips<V> extends StatelessWidget {
  const FilterChips({super.key, required this.options, required this.value, required this.onChanged});
  final List<(V, String)> options;
  final V value;
  final ValueChanged<V> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: gutter),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final (key, label) = options[index];
          final selected = key == value;
          return Tap(
            onTap: () => onChanged(key),
            semanticLabel: label,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? p.ink : p.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(label,
                  style: Font.subhead.copyWith(fontWeight: FontWeight.w600, color: selected ? p.bg : p.ink)),
            ),
          );
        },
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  const SearchBox({super.key, required this.onChanged, this.placeholder = 'Search'});
  final ValueChanged<String> onChanged;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(gutter, 4, gutter, 12),
      child: CupertinoSearchTextField(
        placeholder: placeholder,
        onChanged: onChanged,
        style: Font.body.copyWith(color: p.ink),
        backgroundColor: p.card,
        placeholderStyle: Font.body.copyWith(color: p.tertiary),
        itemColor: p.secondary,
        borderRadius: BorderRadius.circular(12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      ),
    );
  }
}

/// A grey block that gently pulses while a shape is loading.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 16, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: p.cardHigh, borderRadius: BorderRadius.circular(widget.radius)),
      ),
    );
  }
}

/// Placeholder rows while a list loads.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.rows = 6});
  final int rows;

  @override
  Widget build(BuildContext context) => Column(
        children: List.generate(
          rows,
          (_) => const Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 10),
            child: Row(children: [
              Skeleton(width: 52, height: 52, radius: 12),
              SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Skeleton(height: 15, width: 200),
                  SizedBox(height: 8),
                  Skeleton(height: 12, width: 140),
                ]),
              ),
            ]),
          ),
        ),
      );
}

/// A calm message in the middle of an empty or failed screen.
class Message extends StatelessWidget {
  const Message({super.key, required this.icon, required this.title, this.body, this.action, this.onAction});
  final IconData icon;
  final String title;
  final String? body;
  final String? action;
  final VoidCallback? onAction;

  factory Message.error(Object error, VoidCallback retry) {
    final offline = error is ApiError && error.isOffline;
    return Message(
      icon: offline ? CupertinoIcons.wifi_slash : CupertinoIcons.exclamationmark_triangle,
      title: offline ? 'You are offline' : 'Could not load this',
      body: error is ApiError ? error.message : 'Something went wrong. Please try again.',
      action: 'Try again',
      onAction: retry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 56),
      child: Column(children: [
        Icon(icon, size: 42, color: p.tertiary),
        const SizedBox(height: 14),
        T(title, style: Font.title3, align: TextAlign.center),
        if (body != null) ...[const SizedBox(height: 6), T(body!, style: Font.subhead, color: p.secondary, align: TextAlign.center)],
        if (action != null && onAction != null) ...[
          const SizedBox(height: 18),
          PillButton(label: action!, onTap: onAction, compact: true),
        ],
      ]),
    );
  }
}

/// The main button: a solid pill in the accent colour, or a quiet one.
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, this.onTap, this.icon, this.quiet = false, this.compact = false, this.busy = false});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool quiet;
  final bool compact;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = quiet ? p.ink : Colors.white;
    return Tap(
      onTap: busy ? null : onTap,
      semanticLabel: label,
      child: Container(
        height: compact ? 40 : 52,
        padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 24),
        decoration: BoxDecoration(
          color: quiet ? p.cardHigh : (p.isDark ? const Color(0xFFD9651F) : p.accent),
          borderRadius: BorderRadius.circular(compact ? 20 : 26),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (busy)
            SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: fg))
          else ...[
            if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 8)],
            Text(label, style: Font.headline.copyWith(color: fg)),
          ],
        ]),
      ),
    );
  }
}

/// Frosted glass, for bars that float over content.
class Frosted extends StatelessWidget {
  const Frosted({super.key, required this.child, this.radius = 0, this.opacity = 0.72});
  final Widget child;
  final double radius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(color: p.card.withValues(alpha: opacity), child: child),
      ),
    );
  }
}

/// A short toast at the bottom of the screen.
void toast(BuildContext context, String message) {
  final p = context.palette;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: Font.subhead.copyWith(color: p.ink)),
      backgroundColor: p.cardHigh,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ));
}
