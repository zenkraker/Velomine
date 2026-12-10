import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../theme.dart';
import '../tokens.dart';
import 'app_text.dart';

/// A day in a form: the theme's field style with its label inside and the day as `dateOnly` writes it;
/// a tap opens Flutter's date picker between [firstDate] and [lastDate]. A problem sits under it like
/// every other field's.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.emptyText = '',
    this.helper,
    this.errorText,
    this.onClear,
    this.clearKey,
    this.clearTooltip,
  });

  final String label;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;

  /// The picked day, at local midnight.
  final ValueChanged<DateTime> onChanged;

  /// What the field says while no day is set.
  final String emptyText;
  final String? helper;
  final String? errorText;

  /// Empties the field; with it, the field ends in a close button instead of the calendar glyph.
  final VoidCallback? onClear;
  final Key? clearKey;
  final String? clearTooltip;

  Future<void> _pick(BuildContext context) async {
    final start = value ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      // The picker refuses a first day outside its range, such as a ride planned before today.
      initialDate: start.isBefore(firstDate)
          ? firstDate
          : start.isAfter(lastDate)
          ? lastDate
          : start,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged(DateUtils.dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) => PickerField(
    label: label,
    text: value == null ? emptyText : dateOnly(value),
    icon: Icons.calendar_today_outlined,
    onTap: () => _pick(context),
    helper: helper,
    errorText: errorText,
    onClear: value == null ? null : onClear,
    clearKey: clearKey,
    clearTooltip: clearTooltip,
  );
}

/// A time of day in a form, as [DateField] is a day: a tap opens Flutter's time picker.
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) => PickerField(
    label: label,
    text: value.format(context),
    icon: Icons.schedule,
    errorText: errorText,
    onTap: () async {
      final picked = await showTimePicker(context: context, initialTime: value);
      if (picked != null) onChanged(picked);
    },
  );
}

/// A field that is chosen, not typed: it looks like [AppTextField] and opens a picker when tapped.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.text,
    required this.icon,
    required this.onTap,
    this.helper,
    this.errorText,
    this.onClear,
    this.clearKey,
    this.clearTooltip,
  });

  final String label;
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  final String? helper;
  final String? errorText;
  final VoidCallback? onClear;
  final Key? clearKey;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final clear = onClear;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            helperMaxLines: 3,
            errorText: errorText,
            errorMaxLines: 2,
            suffixIcon: clear == null
                ? Icon(icon)
                : IconButton(
                    key: clearKey,
                    tooltip: clearTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: clear,
                  ),
          ),
          child: AppText(text, token: TextToken.body, maxLines: 1),
        ),
      ),
    );
  }
}
