import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/repository.dart';
import '../format.dart';
import '../theme.dart';
import 'ui.dart';

class Option {
  const Option(this.value, this.label, [this.subtitle]);
  final String value;
  final String label;
  final String? subtitle;
}

/// A titled card of fields, with an optional note under it.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.title, required this.children, this.footer});
  final String title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0) items.add(Padding(padding: const EdgeInsets.only(left: 16), child: Divider(height: 0.5, thickness: 0.5, color: p.separator)));
      items.add(children[index]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(gutter + 4, 26, gutter, 8),
        child: T(title.toUpperCase(), style: Font.caption, color: p.secondary),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: gutter),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: Column(children: items),
      ),
      if (footer != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(gutter + 4, 8, gutter + 4, 0),
          child: T(footer!, style: Font.footnote, color: p.secondary),
        ),
    ]);
  }
}

class _Label extends StatelessWidget {
  const _Label(this.label, this.required);
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(children: [
        TextSpan(text: label),
        if (required) TextSpan(text: ' *', style: TextStyle(color: context.palette.accent)),
      ]), style: Font.subhead.copyWith(color: context.palette.secondary, fontWeight: FontWeight.w500));
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.error);
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (error == null) return const SizedBox.shrink();
    final (fg, _) = context.palette.tone(Tone.danger);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(CupertinoIcons.exclamationmark_circle_fill, size: 14, color: fg),
        const SizedBox(width: 5),
        Expanded(child: Text(error!, style: Font.footnote.copyWith(color: fg))),
      ]),
    );
  }
}

/// A one-line or multi-line text field, label above.
class TextBox extends StatefulWidget {
  const TextBox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.error,
    this.placeholder,
    this.keyboard,
    this.lines = 1,
    this.enabled = true,
    this.capitalization = TextCapitalization.sentences,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool required;
  final String? error;
  final String? placeholder;
  final TextInputType? keyboard;
  final int lines;
  final bool enabled;
  final TextCapitalization capitalization;

  @override
  State<TextBox> createState() => _TextBoxState();
}

class _TextBoxState extends State<TextBox> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(TextBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Label(widget.label, widget.required),
        CupertinoTextField.borderless(
          controller: _controller,
          onChanged: widget.onChanged,
          enabled: widget.enabled,
          placeholder: widget.placeholder,
          keyboardType: widget.lines > 1 ? TextInputType.multiline : widget.keyboard,
          textCapitalization: widget.capitalization,
          minLines: widget.lines,
          maxLines: widget.lines > 1 ? 8 : 1,
          padding: const EdgeInsets.only(top: 6),
          style: Font.body.copyWith(color: widget.enabled ? p.ink : p.tertiary),
          placeholderStyle: Font.body.copyWith(color: p.tertiary),
          cursorColor: p.accent,
        ),
        _ErrorLine(widget.error),
      ]),
    );
  }
}

class NumberInput extends StatelessWidget {
  const NumberInput({super.key, required this.label, required this.value, required this.onChanged, this.required = false, this.error});
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool required;
  final String? error;

  @override
  Widget build(BuildContext context) => TextBox(
        label: label,
        value: value,
        onChanged: (v) => onChanged(v.replaceAll(RegExp(r'[^0-9]'), '')),
        required: required,
        error: error,
        placeholder: '0',
        keyboard: TextInputType.number,
      );
}

/// A row that opens a list to choose from.
class PickerInput extends StatelessWidget {
  const PickerInput({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.required = false,
    this.error,
    this.searchable = false,
    this.sheetTitle,
  });

  final String label;
  final String value;
  final List<Option> options;
  final ValueChanged<String> onChanged;
  final bool required;
  final String? error;
  final bool searchable;
  final String? sheetTitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final chosen = options.where((o) => o.value == value).firstOrNull;
    return Tap(
      scale: 0.99,
      semanticLabel: '$label, ${chosen?.label ?? 'not chosen'}',
      onTap: () async {
        final picked = await showModalBottomSheet<String>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => PaletteScope(
            palette: p,
            child: _ChoiceSheet(title: sheetTitle ?? label, options: options, selected: {value}, searchable: searchable || options.length > 12),
          ),
        );
        if (picked != null) onChanged(picked);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: _Label(label, required)),
            Icon(CupertinoIcons.chevron_up_chevron_down, size: 14, color: p.tertiary),
          ]),
          const SizedBox(height: 6),
          T(chosen?.label ?? 'Choose', style: Font.body, color: chosen == null ? p.tertiary : p.ink, maxLines: 2),
          _ErrorLine(error),
        ]),
      ),
    );
  }
}

class _ChoiceSheet extends StatefulWidget {
  const _ChoiceSheet({required this.title, required this.options, required this.selected, required this.searchable});
  final String title;
  final List<Option> options;
  final Set<String> selected;
  final bool searchable;

  @override
  State<_ChoiceSheet> createState() => _ChoiceSheetState();
}

class _ChoiceSheetState extends State<_ChoiceSheet> {
  String _term = '';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shown = widget.options
        .where((o) => _term.isEmpty || '${o.label} ${o.subtitle ?? ''}'.toLowerCase().contains(_term.toLowerCase()))
        .toList();
    return _SheetFrame(
      title: widget.title,
      child: Column(children: [
        if (widget.searchable) SearchBox(onChanged: (v) => setState(() => _term = v)),
        Expanded(
          child: shown.isEmpty
              ? const Message(icon: CupertinoIcons.search, title: 'Nothing matches')
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 40),
                  itemCount: shown.length,
                  separatorBuilder: (_, __) => Padding(padding: const EdgeInsets.only(left: gutter), child: Divider(height: 0.5, color: p.separator)),
                  itemBuilder: (_, index) {
                    final o = shown[index];
                    final on = widget.selected.contains(o.value);
                    return Tap(
                      scale: 0.99,
                      onTap: () => Navigator.of(context).pop(o.value),
                      semanticLabel: o.label,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 14),
                        child: Row(children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              T(o.label, style: Font.body, weight: on ? FontWeight.w600 : null),
                              if (o.subtitle != null && o.subtitle!.isNotEmpty) T(o.subtitle!, style: Font.footnote, color: p.secondary),
                            ]),
                          ),
                          if (on) Icon(CupertinoIcons.checkmark_alt, color: p.accent, size: 20),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

/// The rounded sheet every picker opens in.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(color: p.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
      child: Column(children: [
        const SizedBox(height: 8),
        Container(width: 38, height: 5, decoration: BoxDecoration(color: p.tertiary.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(3))),
        Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 14, 12, 10),
          child: Row(children: [
            Expanded(child: T(title, style: Font.title3)),
            if (trailing != null) trailing!,
            Tap(
              onTap: () => Navigator.of(context).pop(),
              semanticLabel: 'Close',
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: p.cardHigh, shape: BoxShape.circle),
                child: Icon(CupertinoIcons.xmark, size: 14, color: p.secondary),
              ),
            ),
          ]),
        ),
        Expanded(child: child),
      ]),
    );
  }
}

class ToggleInput extends StatelessWidget {
  const ToggleInput({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(children: [
          Expanded(child: T(label, style: Font.body)),
          CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: context.palette.accent),
        ]),
      );
}

/// High / medium / low, as a segmented control.
class SegmentInput extends StatelessWidget {
  const SegmentInput({super.key, required this.label, required this.value, required this.options, required this.onChanged, this.required = false, this.error});
  final String label;
  final String value;
  final List<Option> options;
  final ValueChanged<String> onChanged;
  final bool required;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Label(label, required),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlidingSegmentedControl<String>(
            groupValue: value.isEmpty ? null : value,
            backgroundColor: p.cardHigh,
            thumbColor: p.isDark ? const Color(0xFF3A4457) : Colors.white,
            children: {for (final o in options) o.value: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: T(o.label, style: Font.subhead, weight: FontWeight.w600))},
            onValueChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
        _ErrorLine(error),
      ]),
    );
  }
}

class DateInput extends StatelessWidget {
  const DateInput({super.key, required this.label, required this.value, required this.onChanged, this.required = false});
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tap(
      scale: 0.99,
      semanticLabel: '$label, ${formatDateTime(value)}',
      onTap: () async {
        var picked = value;
        await showCupertinoModalPopup<void>(
          context: context,
          builder: (_) => Container(
            height: 320,
            decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  child: Text('Done', style: Font.headline.copyWith(color: p.accent)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: CupertinoTheme(
                  data: CupertinoThemeData(brightness: p.brightness),
                  child: CupertinoDatePicker(
                    initialDateTime: value,
                    maximumDate: DateTime.now().add(const Duration(minutes: 5)),
                    use24hFormat: true,
                    onDateTimeChanged: (d) => picked = d,
                  ),
                ),
              ),
            ]),
          ),
        );
        onChanged(picked);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(children: [
          Expanded(child: _Label(label, required)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: p.cardHigh, borderRadius: BorderRadius.circular(8)),
            child: T(formatDateTime(value), style: Font.subhead, weight: FontWeight.w600),
          ),
        ]),
      ),
    );
  }
}

/// Searches the register as you type, for one or several stakeholders.
class StakeholderPicker extends StatelessWidget {
  const StakeholderPicker({super.key, required this.label, required this.value, required this.onChanged, this.multiple = false, this.required = false, this.error});
  final String label;
  final List<Option> value;
  final ValueChanged<List<Option>> onChanged;
  final bool multiple;
  final bool required;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tap(
      scale: 0.99,
      semanticLabel: label,
      onTap: () async {
        final picked = await showModalBottomSheet<List<Option>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => PaletteScope(palette: p, child: _StakeholderSheet(initial: value, multiple: multiple)),
        );
        if (picked != null) onChanged(picked);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: _Label(label, required)),
            Icon(CupertinoIcons.search, size: 15, color: p.tertiary),
          ]),
          const SizedBox(height: 8),
          if (value.isEmpty)
            T(multiple ? 'Choose who was there' : 'Choose their record', style: Font.body, color: p.tertiary)
          else
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final o in value)
                Container(
                  padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                  decoration: BoxDecoration(color: p.cardHigh, borderRadius: BorderRadius.circular(16)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Artwork(seed: o.label, size: 22, circle: true),
                    const SizedBox(width: 6),
                    T(o.label, style: Font.subhead, weight: FontWeight.w600),
                  ]),
                ),
            ]),
          _ErrorLine(error),
        ]),
      ),
    );
  }
}

class _StakeholderSheet extends StatefulWidget {
  const _StakeholderSheet({required this.initial, required this.multiple});
  final List<Option> initial;
  final bool multiple;

  @override
  State<_StakeholderSheet> createState() => _StakeholderSheetState();
}

class _StakeholderSheetState extends State<_StakeholderSheet> {
  late final List<Option> _chosen = [...widget.initial];
  List<Option> _results = [];
  bool _loading = true;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  Future<void> _search(String term) async {
    final request = ++_request;
    setState(() => _loading = true);
    try {
      final page = await Repo.stakeholders({'search': term});
      if (request != _request || !mounted) return;
      setState(() {
        _results = page.items.map((s) => Option('${s.id}', s.name, [s.reference, s.typeLabel].join(' · '))).toList();
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (request != _request || !mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _SheetFrame(
      title: widget.multiple ? 'Who was there' : 'Their record',
      trailing: widget.multiple
          ? Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Tap(
                onTap: () => Navigator.of(context).pop(_chosen),
                child: T('Done (${_chosen.length})', style: Font.headline, color: p.accent),
              ),
            )
          : null,
      child: Column(children: [
        SearchBox(onChanged: _search, placeholder: 'Search by name, phone or reference'),
        Expanded(
          child: _loading && _results.isEmpty
              ? const ListSkeleton(rows: 5)
              : _error != null
                  ? Message(icon: CupertinoIcons.exclamationmark_triangle, title: 'Could not search', body: _error)
                  : _results.isEmpty
                      ? const Message(icon: CupertinoIcons.person_2, title: 'Nobody matches')
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 40),
                          itemCount: _results.length,
                          itemBuilder: (_, index) {
                            final o = _results[index];
                            final on = _chosen.any((c) => c.value == o.value);
                            return Tap(
                              scale: 0.99,
                              semanticLabel: o.label,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                if (!widget.multiple) {
                                  Navigator.of(context).pop([o]);
                                  return;
                                }
                                setState(() => on ? _chosen.removeWhere((c) => c.value == o.value) : _chosen.add(o));
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: gutter, vertical: 9),
                                child: Row(children: [
                                  Artwork(seed: o.label, size: 42, circle: true),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      T(o.label, style: Font.body, weight: FontWeight.w600),
                                      if (o.subtitle != null) T(o.subtitle!, style: Font.footnote, color: p.secondary),
                                    ]),
                                  ),
                                  if (on) Icon(CupertinoIcons.checkmark_circle_fill, color: p.accent, size: 22),
                                ]),
                              ),
                            );
                          },
                        ),
        ),
      ]),
    );
  }
}
