import 'package:flutter/material.dart';

@immutable
final class MettleColors extends ThemeExtension<MettleColors> {
  const MettleColors({
    required this.bgPage,
    required this.bgSidebar,
    required this.surfaceCard,
    required this.surfaceRaised,
    required this.surfaceDisabled,
    required this.borderSubtle,
    required this.borderDefault,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.accentHover,
    required this.accentPressed,
    required this.surfacePressed,
    required this.accentText,
    required this.accentTextHover,
    required this.onAccent,
    required this.accentTint12,
    required this.accentTint14,
    required this.accentTint8,
    required this.accentBorder28,
    required this.accentBorder40,
    required this.accentTint,
    required this.success,
    required this.warning,
    required this.danger,
    required this.codeType,
    required this.coding,
    required this.track,
    required this.textStrong,
    required this.textDisabled,
    required this.accentMuted,
    required this.heroBg,
    required this.heroBorder,
    required this.heroInset,
    required this.heroInsetBorder,
    required this.recommendBg,
    required this.recommendBorder,
  });

  const MettleColors.dark()
    : bgPage = const Color(0xFF0D0D10),
      bgSidebar = const Color(0xFF111115),
      surfaceCard = const Color(0xFF17171B),
      surfaceRaised = const Color(0xFF1C1C21),
      surfaceDisabled = const Color(0xFF23232A),
      borderSubtle = const Color(0xFF1F1F25),
      borderDefault = const Color(0xFF26262C),
      borderStrong = const Color(0xFF3F3F46),
      textPrimary = const Color(0xFFF4F4F5),
      textSecondary = const Color(0xFFB4B4BC),
      textTertiary = const Color(0xFFA1A1AA),
      accent = const Color(0xFFB98AF6),
      accentHover = const Color(0xFFC39AF8),
      accentPressed = const Color(0xFFA67CDD),
      surfacePressed = const Color(0xFF26262C),
      accentText = const Color(0xFFC9A8FA),
      accentTextHover = const Color(0xFFD4C2F7),
      onAccent = const Color(0xFF160B2A),
      accentTint12 = const Color(0x1FB98AF6),
      accentTint14 = const Color(0x24B98AF6),
      accentTint8 = const Color(0x14B98AF6),
      accentBorder28 = const Color(0x47B98AF6),
      accentBorder40 = const Color(0x66B98AF6),
      accentTint = const Color(0xFF2A2140),
      success = const Color(0xFF4ADE80),
      warning = const Color(0xFFFACC15),
      danger = const Color(0xFFFB923C),
      codeType = const Color(0xFF93C5FD),
      coding = const Color(0xFF93C5FD),
      track = const Color(0xFF2A2A31),
      textStrong = const Color(0xFFD4D4D8),
      textDisabled = const Color(0xFF71717A),
      accentMuted = const Color(0xFF8B7BA8),
      heroBg = const Color(0xFF16131D),
      heroBorder = const Color(0xFF33284A),
      heroInset = const Color(0xFF1B1824),
      heroInsetBorder = const Color(0xFF2E2840),
      recommendBg = const Color(0xFF1E1828),
      recommendBorder = const Color(0xFF3A2D52);

  final Color bgPage;
  final Color bgSidebar;
  final Color surfaceCard;
  final Color surfaceRaised;
  final Color surfaceDisabled;
  final Color borderSubtle;
  final Color borderDefault;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accent;
  final Color accentHover;
  final Color accentPressed;
  final Color surfacePressed;
  final Color accentText;
  final Color accentTextHover;
  final Color onAccent;
  final Color accentTint12;
  final Color accentTint14;
  final Color accentTint8;
  final Color accentBorder28;
  final Color accentBorder40;
  final Color accentTint;
  final Color success;
  final Color warning;
  final Color danger;
  final Color codeType;

  /// Marks coding rounds, the way [accent] marks interviews.
  final Color coding;

  final Color track;
  final Color textStrong;
  final Color textDisabled;
  final Color accentMuted;
  final Color heroBg;
  final Color heroBorder;
  final Color heroInset;
  final Color heroInsetBorder;
  final Color recommendBg;
  final Color recommendBorder;

  @override
  MettleColors copyWith({
    Color? bgPage,
    Color? bgSidebar,
    Color? surfaceCard,
    Color? surfaceRaised,
    Color? surfaceDisabled,
    Color? borderSubtle,
    Color? borderDefault,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? accent,
    Color? accentHover,
    Color? accentPressed,
    Color? surfacePressed,
    Color? accentText,
    Color? accentTextHover,
    Color? onAccent,
    Color? accentTint12,
    Color? accentTint14,
    Color? accentTint8,
    Color? accentBorder28,
    Color? accentBorder40,
    Color? accentTint,
    Color? success,
    Color? warning,
    Color? danger,
    Color? codeType,
    Color? coding,
    Color? track,
    Color? textStrong,
    Color? textDisabled,
    Color? accentMuted,
    Color? heroBg,
    Color? heroBorder,
    Color? heroInset,
    Color? heroInsetBorder,
    Color? recommendBg,
    Color? recommendBorder,
  }) {
    return MettleColors(
      bgPage: bgPage ?? this.bgPage,
      bgSidebar: bgSidebar ?? this.bgSidebar,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceDisabled: surfaceDisabled ?? this.surfaceDisabled,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderDefault: borderDefault ?? this.borderDefault,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      accentPressed: accentPressed ?? this.accentPressed,
      surfacePressed: surfacePressed ?? this.surfacePressed,
      accentText: accentText ?? this.accentText,
      accentTextHover: accentTextHover ?? this.accentTextHover,
      onAccent: onAccent ?? this.onAccent,
      accentTint12: accentTint12 ?? this.accentTint12,
      accentTint14: accentTint14 ?? this.accentTint14,
      accentTint8: accentTint8 ?? this.accentTint8,
      accentBorder28: accentBorder28 ?? this.accentBorder28,
      accentBorder40: accentBorder40 ?? this.accentBorder40,
      accentTint: accentTint ?? this.accentTint,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      codeType: codeType ?? this.codeType,
      coding: coding ?? this.coding,
      track: track ?? this.track,
      textStrong: textStrong ?? this.textStrong,
      textDisabled: textDisabled ?? this.textDisabled,
      accentMuted: accentMuted ?? this.accentMuted,
      heroBg: heroBg ?? this.heroBg,
      heroBorder: heroBorder ?? this.heroBorder,
      heroInset: heroInset ?? this.heroInset,
      heroInsetBorder: heroInsetBorder ?? this.heroInsetBorder,
      recommendBg: recommendBg ?? this.recommendBg,
      recommendBorder: recommendBorder ?? this.recommendBorder,
    );
  }

  @override
  MettleColors lerp(MettleColors? other, double t) {
    if (other == null) return this;
    return MettleColors(
      bgPage: Color.lerp(bgPage, other.bgPage, t)!,
      bgSidebar: Color.lerp(bgSidebar, other.bgSidebar, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceDisabled: Color.lerp(surfaceDisabled, other.surfaceDisabled, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentPressed: Color.lerp(accentPressed, other.accentPressed, t)!,
      surfacePressed: Color.lerp(surfacePressed, other.surfacePressed, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentTextHover: Color.lerp(accentTextHover, other.accentTextHover, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentTint12: Color.lerp(accentTint12, other.accentTint12, t)!,
      accentTint14: Color.lerp(accentTint14, other.accentTint14, t)!,
      accentTint8: Color.lerp(accentTint8, other.accentTint8, t)!,
      accentBorder28: Color.lerp(accentBorder28, other.accentBorder28, t)!,
      accentBorder40: Color.lerp(accentBorder40, other.accentBorder40, t)!,
      accentTint: Color.lerp(accentTint, other.accentTint, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      codeType: Color.lerp(codeType, other.codeType, t)!,
      coding: Color.lerp(coding, other.coding, t)!,
      track: Color.lerp(track, other.track, t)!,
      textStrong: Color.lerp(textStrong, other.textStrong, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      accentMuted: Color.lerp(accentMuted, other.accentMuted, t)!,
      heroBg: Color.lerp(heroBg, other.heroBg, t)!,
      heroBorder: Color.lerp(heroBorder, other.heroBorder, t)!,
      heroInset: Color.lerp(heroInset, other.heroInset, t)!,
      heroInsetBorder: Color.lerp(heroInsetBorder, other.heroInsetBorder, t)!,
      recommendBg: Color.lerp(recommendBg, other.recommendBg, t)!,
      recommendBorder: Color.lerp(recommendBorder, other.recommendBorder, t)!,
    );
  }
}

extension MettleColorsX on BuildContext {
  MettleColors get colors =>
      Theme.of(this).extension<MettleColors>() ?? const MettleColors.dark();
}
