import 'package:material_ui/material_ui.dart';

/// Cores específicas do jogo, centralizadas para os temas claro e escuro.
///
/// Usa [ThemeExtension] para que a UI leia as cores do jogo a partir do tema
/// ativo, evitando constantes de cor espalhadas pelos widgets.
@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.pageBackground,
    required this.headerBackground,
    required this.headerLabel,
    required this.title,
    required this.accent,
    required this.sectionLabel,
    required this.cardBackground,
    required this.cardBorder,
    required this.boardBackground,
    required this.emptyCell,
    required this.textPrimary,
    required this.textMuted,
    required this.divider,
    required this.secondaryButtonBackground,
    required this.secondaryButtonForeground,
    required this.redDisc,
    required this.redDiscInner,
    required this.blueDisc,
    required this.blueDiscInner,
  });

  final Color pageBackground;
  final Color headerBackground;
  final Color headerLabel;
  final Color title;
  final Color accent;
  final Color sectionLabel;
  final Color cardBackground;
  final Color cardBorder;
  final Color boardBackground;
  final Color emptyCell;
  final Color textPrimary;
  final Color textMuted;
  final Color divider;
  final Color secondaryButtonBackground;
  final Color secondaryButtonForeground;
  final Color redDisc;
  final Color redDiscInner;
  final Color blueDisc;
  final Color blueDiscInner;

  /// Tema claro conforme a referência.
  static const GameColors light = GameColors(
    pageBackground: Color(0xFFF6F1E7),
    headerBackground: Color(0xFF0E1A26),
    headerLabel: Color(0xFFB9C6D2),
    title: Color(0xFFFFFFFF),
    accent: Color(0xFF0E7C86),
    sectionLabel: Color(0xFF0E7C86),
    cardBackground: Color(0xFFF3EAD7),
    cardBorder: Color(0xFFB23A2E),
    boardBackground: Color(0xFFD7D7D2),
    emptyCell: Color(0xFFFBFBF9),
    textPrimary: Color(0xFF10222F),
    textMuted: Color(0xFF5A6B77),
    divider: Color(0xFFCBBFA6),
    secondaryButtonBackground: Color(0xFFC9C9C4),
    secondaryButtonForeground: Color(0xFF10222F),
    redDisc: Color(0xFFC4372A),
    redDiscInner: Color(0xFFE0574A),
    blueDisc: Color(0xFF1F8FA3),
    blueDiscInner: Color(0xFF39B7C9),
  );

  /// Tema escuro conforme a referência.
  static const GameColors dark = GameColors(
    pageBackground: Color(0xFF0B1722),
    headerBackground: Color(0xFF0E1B28),
    headerLabel: Color(0xFF8CA0B0),
    title: Color(0xFFFFFFFF),
    accent: Color(0xFFD9B44A),
    sectionLabel: Color(0xFFD9B44A),
    cardBackground: Color(0xFF16283A),
    cardBorder: Color(0xFF2B4258),
    boardBackground: Color(0xFF3B4E60),
    emptyCell: Color(0xFF1C2C3D),
    textPrimary: Color(0xFFF3F6F9),
    textMuted: Color(0xFF9DB0C0),
    divider: Color(0xFF2B4258),
    secondaryButtonBackground: Color(0xFF16283A),
    secondaryButtonForeground: Color(0xFFD9B44A),
    redDisc: Color(0xFFD9483C),
    redDiscInner: Color(0xFFB02E24),
    blueDisc: Color(0xFF35B6C8),
    blueDiscInner: Color(0xFF147F90),
  );

  @override
  GameColors copyWith({
    Color? pageBackground,
    Color? headerBackground,
    Color? headerLabel,
    Color? title,
    Color? accent,
    Color? sectionLabel,
    Color? cardBackground,
    Color? cardBorder,
    Color? boardBackground,
    Color? emptyCell,
    Color? textPrimary,
    Color? textMuted,
    Color? divider,
    Color? secondaryButtonBackground,
    Color? secondaryButtonForeground,
    Color? redDisc,
    Color? redDiscInner,
    Color? blueDisc,
    Color? blueDiscInner,
  }) {
    return GameColors(
      pageBackground: pageBackground ?? this.pageBackground,
      headerBackground: headerBackground ?? this.headerBackground,
      headerLabel: headerLabel ?? this.headerLabel,
      title: title ?? this.title,
      accent: accent ?? this.accent,
      sectionLabel: sectionLabel ?? this.sectionLabel,
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      boardBackground: boardBackground ?? this.boardBackground,
      emptyCell: emptyCell ?? this.emptyCell,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
      secondaryButtonBackground:
          secondaryButtonBackground ?? this.secondaryButtonBackground,
      secondaryButtonForeground:
          secondaryButtonForeground ?? this.secondaryButtonForeground,
      redDisc: redDisc ?? this.redDisc,
      redDiscInner: redDiscInner ?? this.redDiscInner,
      blueDisc: blueDisc ?? this.blueDisc,
      blueDiscInner: blueDiscInner ?? this.blueDiscInner,
    );
  }

  @override
  GameColors lerp(ThemeExtension<GameColors>? other, double t) {
    if (other is! GameColors) return this;
    return GameColors(
      pageBackground: Color.lerp(pageBackground, other.pageBackground, t)!,
      headerBackground: Color.lerp(
        headerBackground,
        other.headerBackground,
        t,
      )!,
      headerLabel: Color.lerp(headerLabel, other.headerLabel, t)!,
      title: Color.lerp(title, other.title, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      sectionLabel: Color.lerp(sectionLabel, other.sectionLabel, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      boardBackground: Color.lerp(boardBackground, other.boardBackground, t)!,
      emptyCell: Color.lerp(emptyCell, other.emptyCell, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      secondaryButtonBackground: Color.lerp(
        secondaryButtonBackground,
        other.secondaryButtonBackground,
        t,
      )!,
      secondaryButtonForeground: Color.lerp(
        secondaryButtonForeground,
        other.secondaryButtonForeground,
        t,
      )!,
      redDisc: Color.lerp(redDisc, other.redDisc, t)!,
      redDiscInner: Color.lerp(redDiscInner, other.redDiscInner, t)!,
      blueDisc: Color.lerp(blueDisc, other.blueDisc, t)!,
      blueDiscInner: Color.lerp(blueDiscInner, other.blueDiscInner, t)!,
    );
  }
}

/// Acesso rápido às cores do jogo a partir de um [BuildContext].
extension GameColorsContext on BuildContext {
  GameColors get gameColors =>
      Theme.of(this).extension<GameColors>() ?? GameColors.light;
}

/// Constrói os temas claro e escuro do aplicativo.
abstract final class AppTheme {
  static ThemeData light() => _base(GameColors.light, Brightness.light);
  static ThemeData dark() => _base(GameColors.dark, Brightness.dark);

  static ThemeData _base(GameColors colors, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: colors.accent,
      brightness: brightness,
    ).copyWith(surface: colors.pageBackground, primary: colors.accent);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.pageBackground,
      fontFamily: 'Roboto',
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
      splashFactory: InkRipple.splashFactory,
      dividerColor: colors.divider,
      iconTheme: IconThemeData(color: colors.textPrimary),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? colors.cardBackground
            : colors.headerBackground,
        contentTextStyle: TextStyle(
          color: isDark ? colors.textPrimary : colors.title,
        ),
      ),
    );
  }
}
