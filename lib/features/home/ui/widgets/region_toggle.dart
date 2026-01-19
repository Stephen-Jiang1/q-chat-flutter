import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../home_page.dart' show HomeRegion;
import '../home_tokens.dart';

/// 区域切换组件
class RegionToggle extends StatelessWidget {
  const RegionToggle({
    super.key,
    required this.region,
    required this.onChanged,
  });

  final HomeRegion region;
  final ValueChanged<HomeRegion> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: HomeTokens.regionWidth,
      height: HomeTokens.regionHeight,
      decoration: BoxDecoration(
        color: HomeTokens.regionBg,
        borderRadius: BorderRadius.circular(HomeTokens.regionRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: _RegionButton(
              title: l10n.homeRegionHk,
              asset: 'assets/images/ic_hk.png',
              selected: region == HomeRegion.hk,
              onTap: () => onChanged(HomeRegion.hk),
            ),
          ),
          Expanded(
            child: _RegionButton(
              title: l10n.homeRegionUs,
              asset: 'assets/images/ic_us.png',
              selected: region == HomeRegion.us,
              onTap: () => onChanged(HomeRegion.us),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionButton extends StatelessWidget {
  const _RegionButton({
    required this.title,
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? HomeTokens.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(HomeTokens.regionRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(HomeTokens.regionRadius),
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(asset, width: 18, height: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : HomeTokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
