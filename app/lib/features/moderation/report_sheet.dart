import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_sheet.dart';

/// Says in a few words what is wrong with a route or a rider. It closes once the report is sent.
class ReportSheet extends StatefulWidget {
  const ReportSheet({
    super.key,
    required this.title,
    required this.help,
    required this.reasonLabel,
    required this.send,
  });

  final String title;

  /// Who reads the words.
  final String help;
  final String reasonLabel;
  final Future<bool> Function(String reason) send;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _reason = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final sent = await widget.send(_reason.text.trim());
    if (!mounted) return;
    if (sent) {
      Navigator.of(context).pop();
    } else {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _reason,
    builder: (context, _) => FormSheet(
      title: widget.title,
      saveKey: const Key('report-send'),
      saveLabel: context.l10n.routeReportSend,
      onSave: _sending || _reason.text.trim().isEmpty ? null : _send,
      children: [
        AppText(widget.help, token: TextToken.caption),
        AppTextField(
          fieldKey: const Key('report-reason'),
          controller: _reason,
          label: widget.reasonLabel,
          enabled: !_sending,
          maxLength: 300,
          maxLines: 3,
        ),
      ],
    ),
  );
}
