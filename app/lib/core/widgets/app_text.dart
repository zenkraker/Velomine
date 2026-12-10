import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Every piece of text in the app. It takes one of the 13 type tokens ([TextToken]) and, at most, a colour from the
/// theme; nothing else about its style can be set. Without a token it takes the style of the component it sits in
/// (a button's label, a chip, a list tile, a menu item), which the theme also sets from the tokens.
///
/// `app/test/text_style_literals_test.dart` fails on a `Text`, `Text.rich`, `SelectableText` or `RichText` outside
/// this file.
class AppText extends StatelessWidget {
  const AppText(
    String this.data, {
    super.key,
    this.token,
    this.color,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.softWrap,
    this.semanticsLabel,
    this.selectable = false,
    this.underline = false,
  }) : span = null;

  /// Words in more than one run (a bold name inside a sentence, a link). The spans carry no style of their own beyond
  /// what [AppSpan] gives them.
  const AppText.rich(
    InlineSpan this.span, {
    super.key,
    this.token,
    this.color,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.softWrap,
    this.semanticsLabel,
    this.selectable = false,
    this.underline = false,
  }) : data = null;

  final String? data;
  final InlineSpan? span;

  /// The type token; null takes the style of the surrounding component.
  final TextToken? token;

  /// A colour from the theme (`ColorScheme`, `VelomineColors`); null keeps the token's own, `ink`.
  final Color? color;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool? softWrap;
  final String? semanticsLabel;

  /// Lets the reader select and copy it, for a key or a code.
  final bool selectable;

  /// Underlined, for words that open a link.
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final style = appTextStyle(
      context,
      token,
      color: color,
      underline: underline,
    );
    if (selectable) {
      return span == null
          ? SelectableText(
              data!,
              style: style,
              maxLines: maxLines,
              textAlign: textAlign,
              semanticsLabel: semanticsLabel,
            )
          : SelectableText.rich(
              span! as TextSpan,
              style: style,
              maxLines: maxLines,
              textAlign: textAlign,
            );
    }
    return span == null
        ? Text(
            data!,
            style: style,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
            softWrap: softWrap,
            semanticsLabel: semanticsLabel,
          )
        : Text.rich(
            span!,
            style: style,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
            softWrap: softWrap,
            semanticsLabel: semanticsLabel,
          );
  }
}

/// A run inside [AppText.rich]: a token and a theme colour, like [AppText] itself.
class AppSpan extends TextSpan {
  AppSpan(
    BuildContext context, {
    super.text,
    super.children,
    super.recognizer,
    super.semanticsLabel,
    TextToken? token,
    Color? color,
  }) : super(style: appTextStyle(context, token, color: color));
}
