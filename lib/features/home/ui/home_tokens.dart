import 'package:flutter/material.dart';

/// Pixel-aligned design tokens for Home (mirrors iOS HomeViewController).
abstract final class HomeTokens {
  static const double pageHorizontal = 24;
  static const double sectionTop = 24;
  static const double sectionSpacing = 24;

  static const double regionHeight = 48;
  static const double regionWidth = 220;
  static const double regionRadius = 24;

  static const double hotStockHeight = 44;
  static const double hotStockRadius = 24;
  static const double hotStockSpacing = 12;
  static const double hotStockIconSize = 22;

  static const double messageSpacing = 12;

  static const double bubbleRadius = 16;
  static const double bubblePaddingV = 18;
  static const double bubblePaddingH = 22;
  static const double bubbleMaxWidthFactor = 0.75;

  static const double inputRadius = 24;
  static const double inputBorderWidth = 1;
  static const double inputHeight = 96;
  static const double inputSendW = 52;
  static const double inputSendH = 36;

  static const Color accent = Color(0xFF007AFF); // iOS systemBlue
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color.fromRGBO(255, 255, 255, 0.85);
  static const Color textTertiary = Color.fromRGBO(255, 255, 255, 0.60);

  static const Color regionBg = Color.fromRGBO(255, 255, 255, 0.12);
  static const Color hotStockBg = Color.fromRGBO(255, 255, 255, 0.08);
  static const Color assistantBubbleBg = Color.fromRGBO(255, 255, 255, 0.08);

  static const Color inputCardBg = Color.fromRGBO(0, 0, 0, 0.18);
  static const Color inputBorder = Color.fromRGBO(255, 255, 255, 0.20);

  static const Color purpleBorder = Color(0xFFAF52DE); // iOS systemPurple

  static const Color darkCardBg = Color(0xFF161616);
  static const Color chartCardBg = Color.fromRGBO(255, 255, 255, 0.06);
  static const Color buttonUnselectedBg = Color.fromRGBO(255, 255, 255, 0.08);
  static const double chartRadius = 16;
  static const double chartIntervalHeight = 32;
  static const double chartHeight = 220;
}
