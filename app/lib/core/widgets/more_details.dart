import 'package:material_ui/material_ui.dart';

import 'app_text.dart';

import '../l10n.dart';
import '../tokens.dart';

/// The rest of a page, folded behind one button: what a simple rider does not want to read first, one tap away.
///
/// The open state is local to the visit, so every time the page is opened the simple view is what it shows, unless the
/// page keeps it itself: it passes [open] and hears the rider's choice in [onToggle]. In training the screen folds
/// nothing and passes an empty list, so nothing is drawn.
class MoreDetails extends StatefulWidget {
  const MoreDetails({
    super.key,
    required this.label,
    required this.children,
    this.closeLabel,
    this.open,
    this.onToggle,
  });

  /// "Show more analysis" or "Show all details", depending on what is behind it.
  final String label;

  /// The words once it is open; "Show less" when the page does not say.
  final String? closeLabel;

  /// Whether it is open, when the page remembers that; null keeps the state here, for the visit.
  final bool? open;

  /// Called with what the rider chose.
  final ValueChanged<bool>? onToggle;

  final List<Widget> children;

  @override
  State<MoreDetails> createState() => _MoreDetailsState();
}

class _MoreDetailsState extends State<MoreDetails> {
  bool _open = false;

  bool get _isOpen => widget.open ?? _open;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      if (_isOpen) ...widget.children,
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: const Key('more-details'),
          onPressed: () {
            widget.onToggle?.call(!_isOpen);
            setState(() => _open = !_isOpen);
          },
          icon: Icon(_isOpen ? Icons.expand_less : Icons.expand_more),
          // Folding again is the same button, so the way back is where the way in was.
          label: AppText(
            _isOpen ? widget.closeLabel ?? context.l10n.showLess : widget.label,
          ),
        ),
      ),
    ],
  );
}
