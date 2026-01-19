import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/hot_stocks_models.dart';
import '../home_page.dart' show HomeRegion;
import '../home_tokens.dart';

/// 热门股票横向滚动行
class HotStocksRow extends StatelessWidget {
  const HotStocksRow({
    super.key,
    required this.region,
    required this.stocks,
    required this.isLoading,
    required this.selectedCode,
    required this.onStockSelected,
  });

  final HomeRegion region;
  final List<HotStockItem> stocks;
  final bool isLoading;
  final String? selectedCode;
  final ValueChanged<String> onStockSelected;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        height: HomeTokens.hotStockHeight,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final regionCode = region == HomeRegion.hk ? 'HK' : 'US';
    final filteredStocks = stocks.where((s) => (s.region ?? '').toUpperCase() == regionCode).toList();

    if (filteredStocks.isEmpty) {
      return const SizedBox(height: HomeTokens.hotStockHeight);
    }

    return SizedBox(
      height: HomeTokens.hotStockHeight,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: HomeTokens.pageHorizontal),
        scrollDirection: Axis.horizontal,
        itemCount: filteredStocks.length,
        separatorBuilder: (_, __) => const SizedBox(width: HomeTokens.hotStockSpacing),
        itemBuilder: (context, index) {
          final stock = filteredStocks[index];
          final isSelected = stock.code == selectedCode;
          return _HotStockChip(
            item: stock,
            isSelected: isSelected,
            onTap: () => onStockSelected(stock.code ?? ''),
          );
        },
      ),
    );
  }
}

class _HotStockChip extends StatelessWidget {
  const _HotStockChip({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final HotStockItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayName = item.name ?? item.code ?? '';
    final iconUrl = item.icon;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: HomeTokens.hotStockHeight,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? HomeTokens.accent : HomeTokens.hotStockBg,
          borderRadius: BorderRadius.circular(HomeTokens.hotStockRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: HomeTokens.hotStockIconSize,
              height: HomeTokens.hotStockIconSize,
              decoration: const BoxDecoration(
                color: Color.fromRGBO(255, 255, 255, 0.10),
                shape: BoxShape.circle,
              ),
              child: iconUrl != null && iconUrl.isNotEmpty
                  ? ClipOval(
                      child: SvgPicture.network(
                        iconUrl,
                        width: HomeTokens.hotStockIconSize,
                        height: HomeTokens.hotStockIconSize,
                        fit: BoxFit.cover,
                        placeholderBuilder: (context) => _buildIconPlaceholder(),
                        errorBuilder: (context, error, stackTrace) {
                          // SVG加载失败时显示占位符
                          return _buildIconPlaceholder();
                        },
                      ),
                    )
                  : _buildIconPlaceholder(),
            ),
            const SizedBox(width: 8),
            Text(
              displayName,
              style: const TextStyle(
                fontSize: 14,
                color: HomeTokens.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconPlaceholder() {
    return Container(
      width: HomeTokens.hotStockIconSize,
      height: HomeTokens.hotStockIconSize,
      decoration: const BoxDecoration(
        color: Color.fromRGBO(255, 255, 255, 0.10),
        shape: BoxShape.circle,
      ),
    );
  }
}
