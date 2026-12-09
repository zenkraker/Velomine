import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';
import 'app_text.dart';

/// The Velomine wordmark: the V mark followed by "elomine", read as "Velomine". [hero] is the sign-in page's size;
/// otherwise the sidebar's.
class VelomineLogo extends StatelessWidget {
  const VelomineLogo({super.key, this.hero = false});

  final bool hero;

  @override
  Widget build(BuildContext context) {
    final night = Theme.of(context).brightness == Brightness.dark;
    final mark = hero ? AppBrand.markHero : AppBrand.markSidebar;
    return Semantics(
      label: 'Velomine',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            night
                ? 'assets/brand/velomine-mark-dark.svg'
                : 'assets/brand/velomine-mark-light.svg',
            width: mark.width,
            height: mark.height,
          ),
          Flexible(
            child: Transform.translate(
              offset: const Offset(-AppBrand.markOverlap, 0),
              child: AppText(
                'elomine',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                token: hero ? TextToken.pageTitle : TextToken.brand,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
