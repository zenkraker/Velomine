import 'package:material_ui/material_ui.dart';

import 'app_text.dart';

/// The one select of every form: the theme's field style with its label inside, as wide as its column, each
/// option one line that ends in an ellipsis, and a problem under itself like [AppTextField].
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    this.fieldKey,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helper,
    this.errorText,
  });

  /// The key a test or a finder looks the field up by; it lands on the `DropdownButtonFormField` itself.
  final Key? fieldKey;
  final String label;

  /// The option chosen when the field is first built.
  final T value;

  /// Each option's value and the words shown for it, in the order shown.
  final List<(T, String)> options;

  /// Null makes the field read-only.
  final ValueChanged<T?>? onChanged;
  final String? helper;
  final String? errorText;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    key: fieldKey,
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 3,
      errorText: errorText,
      errorMaxLines: 2,
    ),
    items: [
      for (final (option, text) in options)
        DropdownMenuItem<T>(
          value: option,
          child: AppText(text, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: onChanged,
  );
}
