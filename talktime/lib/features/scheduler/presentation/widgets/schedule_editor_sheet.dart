import 'package:flutter/material.dart';
import 'package:talktime/core/constants/app_constants.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/theme/app_spacing.dart';
import 'package:talktime/features/scheduler/domain/announcement_schedule.dart';

class ScheduleEditorSheet extends StatefulWidget {
  const ScheduleEditorSheet({
    super.key,
    required this.l10n,
    this.existing,
    required this.onSave,
  });

  final AppLocalizations l10n;
  final AnnouncementSchedule? existing;
  final void Function({
    required String name,
    required int intervalMinutes,
    required int startMinutes,
    required int endMinutes,
    required Set<int> weekdays,
    required bool includeGreeting,
    required bool includeAmPm,
    required bool includeDate,
    required bool playChime,
    required String customMessage,
  }) onSave;

  @override
  State<ScheduleEditorSheet> createState() => _ScheduleEditorSheetState();
}

class _ScheduleEditorSheetState extends State<ScheduleEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _intervalController;
  late final TextEditingController _noteController;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late Set<int> _weekdays;
  late bool _includeGreeting;
  late bool _includeAmPm;
  late bool _includeDate;
  late bool _playChime;

  static const List<MapEntry<int, String>> _dayLabels = [
    MapEntry(DateTime.monday, 'Mon'),
    MapEntry(DateTime.tuesday, 'Tue'),
    MapEntry(DateTime.wednesday, 'Wed'),
    MapEntry(DateTime.thursday, 'Thu'),
    MapEntry(DateTime.friday, 'Fri'),
    MapEntry(DateTime.saturday, 'Sat'),
    MapEntry(DateTime.sunday, 'Sun'),
  ];

  @override
  void initState() {
    super.initState();
    final AnnouncementSchedule? item = widget.existing;
    _nameController = TextEditingController(
      text: item?.name ?? 'Custom Day Profile',
    );
    _intervalController = TextEditingController(
      text: (item?.intervalMinutes ?? 15).toString(),
    );
    _noteController = TextEditingController(
      text: item?.customMessage ?? '',
    );
    _startTime = item?.startTimeOfDay ?? const TimeOfDay(hour: 8, minute: 0);
    _endTime = item?.endTimeOfDay ?? const TimeOfDay(hour: 20, minute: 0);
    _weekdays = Set<int>.from(item?.weekdays ?? AnnouncementSchedule.allWeekdays);
    _includeGreeting = item?.includeGreeting ?? true;
    _includeAmPm = item?.includeAmPm ?? true;
    _includeDate = item?.includeDate ?? true;
    _playChime = item?.playChime ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _intervalController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final int parsedInterval =
        (int.tryParse(_intervalController.text.trim()) ?? 15).clamp(1, 720);
    widget.onSave(
      name: _nameController.text.trim(),
      intervalMinutes: parsedInterval,
      startMinutes: _startTime.hour * 60 + _startTime.minute,
      endMinutes: _endTime.hour * 60 + _endTime.minute,
      weekdays: _weekdays.isEmpty ? AnnouncementSchedule.allWeekdays : _weekdays,
      includeGreeting: _includeGreeting,
      includeAmPm: _includeAmPm,
      includeDate: _includeDate,
      playChime: _playChime,
      customMessage: _noteController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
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
                  ? widget.l10n.text('add_schedule')
                  : widget.l10n.text('edit_schedule'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('schedule_name_input'),
              controller: _nameController,
              decoration: InputDecoration(
                labelText: widget.l10n.text('schedule_name'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: _startTime,
                      );
                      if (picked != null) {
                        setState(() => _startTime = picked);
                      }
                    },
                    icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                    label: Text(
                      '${widget.l10n.text('start_time')}: ${_startTime.format(context)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: _endTime,
                      );
                      if (picked != null) {
                        setState(() => _endTime = picked);
                      }
                    },
                    icon: const Icon(Icons.stop_circle_outlined, size: 18),
                    label: Text(
                      '${widget.l10n.text('end_time')}: ${_endTime.format(context)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('schedule_interval_input'),
              controller: _intervalController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: widget.l10n.text('custom_interval'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 6,
              children: AppConstants.presetIntervalsMinutes.map((min) {
                return ActionChip(
                  label: Text('${min}m'),
                  onPressed: () {
                    setState(() {
                      _intervalController.text = min.toString();
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              widget.l10n.text('weekdays_label'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _dayLabels.map((entry) {
                final bool selected = _weekdays.contains(entry.key);
                return FilterChip(
                  label: Text(entry.value),
                  selected: selected,
                  selectedColor: colorScheme.primary.withValues(alpha: 0.2),
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        _weekdays.add(entry.key);
                      } else if (_weekdays.length > 1) {
                        _weekdays.remove(entry.key);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              widget.l10n.text('spoken_content'),
              style: theme.textTheme.titleMedium,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.l10n.text('include_greeting')),
              value: _includeGreeting,
              onChanged: (v) => setState(() => _includeGreeting = v),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.l10n.text('include_am_pm')),
              value: _includeAmPm,
              onChanged: (v) => setState(() => _includeAmPm = v),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.l10n.text('show_date')),
              value: _includeDate,
              onChanged: (v) => setState(() => _includeDate = v),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.l10n.text('hourly_chime')),
              value: _playChime,
              onChanged: (v) => setState(() => _playChime = v),
            ),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: widget.l10n.text('custom_note'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              key: const Key('save_schedule_button'),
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