import 'package:flutter/material.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/reminders/domain/date_reminder.dart';

class ReminderEditorSheet extends StatefulWidget {
  const ReminderEditorSheet({
    super.key,
    required this.l10n,
    this.existing,
    required this.onSave,
  });

  final AppLocalizations l10n;
  final DateReminder? existing;
  final void Function({
    required String title,
    required String relationship,
    required ReminderCategory category,
    required int month,
    required int day,
    int? startYear,
    required Set<int> notifyDaysBefore,
    required int reminderHour,
    required int reminderMinute,
    required bool speakAloudEnabled,
    required String customWish,
  }) onSave;

  @override
  State<ReminderEditorSheet> createState() => _ReminderEditorSheetState();
}

class _ReminderEditorSheetState extends State<ReminderEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _yearController;
  late final TextEditingController _wishController;
  late ReminderCategory _category;
  late String _relationship;
  late int _month;
  late int _day;
  late Set<int> _offsets;
  late TimeOfDay _alertTime;
  late bool _speakAloud;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    final DateReminder? item = widget.existing;
    _titleController = TextEditingController(text: item?.title ?? '');
    _yearController = TextEditingController(
      text: item?.startYear != null ? item!.startYear.toString() : '',
    );
    _wishController = TextEditingController(text: item?.customWish ?? '');
    _category = item?.category ?? ReminderCategory.birthday;
    _relationship = item?.relationship ?? 'Family';
    _month = item?.month ?? DateTime.now().month;
    _day = item?.day ?? DateTime.now().day;
    _offsets = Set<int>.from(item?.notifyDaysBefore ?? {0, 1});
    _alertTime = item?.reminderTimeOfDay ?? const TimeOfDay(hour: 9, minute: 0);
    _speakAloud = item?.speakAloudEnabled ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _wishController.dispose();
    super.dispose();
  }

  int _maxDaysForMonth(int month) {
    if (month == 2) return 29; // Allow Feb 29 leap-year birthdays/anniversaries
    if ({4, 6, 9, 11}.contains(month)) return 30;
    return 31;
  }

  void _submit() {
    final int? parsedYear = int.tryParse(_yearController.text.trim());
    final int? validYear =
        (parsedYear != null && parsedYear >= 1900 && parsedYear <= 2100)
            ? parsedYear
            : null;
    widget.onSave(
      title: _titleController.text.trim(),
      relationship: _relationship,
      category: _category,
      month: _month,
      day: _day.clamp(1, _maxDaysForMonth(_month)),
      startYear: validYear,
      notifyDaysBefore: _offsets.isEmpty ? {0} : _offsets,
      reminderHour: _alertTime.hour,
      reminderMinute: _alertTime.minute,
      speakAloudEnabled: _speakAloud,
      customWish: _wishController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final int maxDays = _maxDaysForMonth(_month);
    if (_day > maxDays) {
      _day = maxDays;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null
                  ? widget.l10n.text('add_reminder')
                  : widget.l10n.text('edit_reminder'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),

            // 1. Occasion Category
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReminderCategory.values.map((cat) {
                return ChoiceChip(
                  avatar: Icon(cat.icon, size: 18),
                  label: Text(cat.label),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),

            // 2. Name / Title
            TextField(
              key: const Key('reminder_title_input'),
              controller: _titleController,
              decoration: InputDecoration(
                labelText: widget.l10n.text('reminder_title_label'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Relationship Chips
            Text(
              widget.l10n.text('relationship_label'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: DateReminder.relationshipPresets.map((rel) {
                return ChoiceChip(
                  label: Text(rel),
                  selected: _relationship == rel,
                  onSelected: (_) => setState(() => _relationship = rel),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),

            // 4. Month & Day Selectors (supports Feb 29 Leap Year)
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<int>(
                    key: const Key('reminder_month_dropdown'),
                    initialValue: _month,
                    decoration: const InputDecoration(
                      labelText: 'Month',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(12, (idx) {
                      return DropdownMenuItem<int>(
                        value: idx + 1,
                        child: Text(_monthNames[idx]),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _month = value;
                          final int limit = _maxDaysForMonth(value);
                          if (_day > limit) _day = limit;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<int>(
                    key: const Key('reminder_day_dropdown'),
                    initialValue: _day,
                    decoration: const InputDecoration(
                      labelText: 'Day',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(maxDays, (idx) {
                      return DropdownMenuItem<int>(
                        value: idx + 1,
                        child: Text('${idx + 1}'),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _day = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            if (_month == 2 && _day == 29)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  widget.l10n.text('leap_year_note'),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),

            // 5. Optional Birth or Start Year
            TextField(
              key: const Key('reminder_year_input'),
              controller: _yearController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: widget.l10n.text('year_optional_label'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 6. Advance Spoken Alerts (On the Day, 1 Day Before, 7 Days Before)
            Text(
              widget.l10n.text('advance_alerts_label'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilterChip(
                  label: Text(widget.l10n.text('alert_on_day')),
                  selected: _offsets.contains(0),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _offsets.add(0);
                    } else if (_offsets.length > 1) {
                      _offsets.remove(0);
                    }
                  }),
                ),
                FilterChip(
                  label: Text(widget.l10n.text('alert_1_day')),
                  selected: _offsets.contains(1),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _offsets.add(1);
                    } else if (_offsets.length > 1) {
                      _offsets.remove(1);
                    }
                  }),
                ),
                FilterChip(
                  label: Text(widget.l10n.text('alert_7_days')),
                  selected: _offsets.contains(7),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _offsets.add(7);
                    } else if (_offsets.length > 1) {
                      _offsets.remove(7);
                    }
                  }),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // 7. Alert Time & Speak Aloud Switch
            OutlinedButton.icon(
              onPressed: () async {
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: _alertTime,
                );
                if (picked != null) {
                  setState(() => _alertTime = picked);
                }
              },
              icon: const Icon(Icons.access_time_rounded, size: 18),
              label: Text(
                '${widget.l10n.text('alert_time_label')}: ${_alertTime.format(context)}',
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.l10n.text('speak_aloud_label')),
              value: _speakAloud,
              onChanged: (v) => setState(() => _speakAloud = v),
            ),
            TextField(
              key: const Key('reminder_wish_input'),
              controller: _wishController,
              decoration: InputDecoration(
                labelText: widget.l10n.text('custom_wish_label'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              key: const Key('save_reminder_button'),
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: Text(widget.l10n.text('save')),
            ),
          ],
        ),
      ),
    );
  }
}