import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette « Sidi Bou Saïd la nuit ».
///
/// Le bleu des portes de Sidi Bou Saïd, la chaux des murs, la nuit indigo
/// des festivals d'été à Carthage et le laiton des lanternes.
abstract final class SahraPalette {
  static const babBlue = Color(0xFF1F4FA3);
  static const babBlueOnNight = Color(0xFF8FB2FF);
  static const chaux = Color(0xFFF3F5F9);
  static const ink = Color(0xFF16203A);
  static const nuit = Color(0xFF0D1433);
  static const nuitSurface = Color(0xFF151D42);
  static const laiton = Color(0xFFC98A1B);
  static const laitonGlow = Color(0xFFF2B950);
  static const harissa = Color(0xFFB8322A);
  static const olive = Color(0xFF2F7D5B);
}

/// Couleurs propres à Sahra, accessibles via
/// `Theme.of(context).extension<SahraColors>()!`.
@immutable
class SahraColors extends ThemeExtension<SahraColors> {
  const SahraColors({
    required this.brass,
    required this.onBrass,
    required this.success,
    required this.perforation,
    required this.stub,
    required this.imageScrim,
  });

  /// Accent laiton : prix, éléments mis en avant.
  final Color brass;
  final Color onBrass;
  final Color success;

  /// Pointillés de découpe des billets.
  final Color perforation;

  /// Fond du talon de billet.
  final Color stub;

  /// Dégradé posé sur les photos pour lire le texte.
  final Color imageScrim;

  static const light = SahraColors(
    brass: SahraPalette.laiton,
    onBrass: Color(0xFF2B1B00),
    success: SahraPalette.olive,
    perforation: Color(0xFFC7CEDD),
    stub: Colors.white,
    imageScrim: Color(0xCC0D1433),
  );

  static const dark = SahraColors(
    brass: SahraPalette.laitonGlow,
    onBrass: Color(0xFF2E1E00),
    success: Color(0xFF7FD1A8),
    perforation: Color(0xFF34407A),
    stub: Color(0xFF1B244C),
    imageScrim: Color(0xE60D1433),
  );

  @override
  SahraColors copyWith({
    Color? brass,
    Color? onBrass,
    Color? success,
    Color? perforation,
    Color? stub,
    Color? imageScrim,
  }) {
    return SahraColors(
      brass: brass ?? this.brass,
      onBrass: onBrass ?? this.onBrass,
      success: success ?? this.success,
      perforation: perforation ?? this.perforation,
      stub: stub ?? this.stub,
      imageScrim: imageScrim ?? this.imageScrim,
    );
  }

  @override
  SahraColors lerp(SahraColors? other, double t) {
    if (other == null) return this;
    return SahraColors(
      brass: Color.lerp(brass, other.brass, t)!,
      onBrass: Color.lerp(onBrass, other.onBrass, t)!,
      success: Color.lerp(success, other.success, t)!,
      perforation: Color.lerp(perforation, other.perforation, t)!,
      stub: Color.lerp(stub, other.stub, t)!,
      imageScrim: Color.lerp(imageScrim, other.imageScrim, t)!,
    );
  }
}

extension SahraThemeX on BuildContext {
  SahraColors get sahra => Theme.of(this).extension<SahraColors>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

abstract final class AppTheme {
  /// Rayons choisis selon la hiérarchie : grands éléments (billets, cartes
  /// à l'affiche), champs et boutons, puces et vignettes.
  static const radiusLarge = 28.0;
  static const radiusMedium = 16.0;
  static const radiusSmall = 12.0;

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: SahraPalette.babBlue,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCE6FA),
      onPrimaryContainer: Color(0xFF0B2A63),
      secondary: SahraPalette.laiton,
      onSecondary: Color(0xFF2B1B00),
      secondaryContainer: Color(0xFFFBE8C4),
      onSecondaryContainer: Color(0xFF3D2800),
      tertiary: SahraPalette.olive,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFD3EEDF),
      onTertiaryContainer: Color(0xFF0B3A25),
      error: SahraPalette.harissa,
      onError: Colors.white,
      errorContainer: Color(0xFFFADAD6),
      onErrorContainer: Color(0xFF5C0F08),
      surface: Colors.white,
      onSurface: SahraPalette.ink,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFF8FAFD),
      surfaceContainer: Color(0xFFF0F3F8),
      surfaceContainerHigh: Color(0xFFE9EDF4),
      surfaceContainerHighest: Color(0xFFE1E6EF),
      onSurfaceVariant: Color(0xFF55607A),
      outline: Color(0xFF8A93A8),
      outlineVariant: Color(0xFFD5DBE6),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: SahraPalette.nuit,
      onInverseSurface: Color(0xFFE8ECF8),
      inversePrimary: SahraPalette.babBlueOnNight,
    );
    return _build(scheme, SahraPalette.chaux, SahraColors.light);
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: SahraPalette.babBlueOnNight,
      onPrimary: Color(0xFF07214F),
      primaryContainer: Color(0xFF213C7A),
      onPrimaryContainer: Color(0xFFDCE6FA),
      secondary: SahraPalette.laitonGlow,
      onSecondary: Color(0xFF2E1E00),
      secondaryContainer: Color(0xFF5A4110),
      onSecondaryContainer: Color(0xFFFBE8C4),
      tertiary: Color(0xFF7FD1A8),
      onTertiary: Color(0xFF003822),
      tertiaryContainer: Color(0xFF0F5236),
      onTertiaryContainer: Color(0xFFD3EEDF),
      error: Color(0xFFFF8A80),
      onError: Color(0xFF4A0B05),
      errorContainer: Color(0xFF7A1D14),
      onErrorContainer: Color(0xFFFADAD6),
      surface: SahraPalette.nuitSurface,
      onSurface: Color(0xFFE6EAF6),
      surfaceContainerLowest: Color(0xFF0A102A),
      surfaceContainerLow: Color(0xFF111938),
      surfaceContainer: Color(0xFF172046),
      surfaceContainerHigh: Color(0xFF1D274F),
      surfaceContainerHighest: Color(0xFF242F5B),
      onSurfaceVariant: Color(0xFFA9B2CC),
      outline: Color(0xFF6E7898),
      outlineVariant: Color(0xFF2C3660),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFE6EAF6),
      onInverseSurface: SahraPalette.nuit,
      inversePrimary: SahraPalette.babBlue,
    );
    return _build(scheme, SahraPalette.nuit, SahraColors.dark);
  }

  /// El Messiri pour les titres (une écriture chaleureuse, proche des
  /// enseignes arabes), Readex Pro pour le texte courant. Les deux familles
  /// couvrent le latin et l'arabe : aucune bascule de police selon la langue.
  static TextTheme _textTheme(Color color) {
    final base = GoogleFonts.readexProTextTheme();
    TextStyle display(double size, FontWeight weight, double height) =>
        GoogleFonts.elMessiri(
          fontSize: size,
          fontWeight: weight,
          height: height,
        );
    return base
        .copyWith(
          displayLarge: display(44, FontWeight.w700, 1.1),
          displayMedium: display(36, FontWeight.w700, 1.12),
          displaySmall: display(30, FontWeight.w700, 1.15),
          headlineLarge: display(28, FontWeight.w700, 1.2),
          headlineMedium: display(24, FontWeight.w700, 1.25),
          headlineSmall: display(21, FontWeight.w600, 1.25),
          titleLarge: display(20, FontWeight.w600, 1.3),
          titleMedium: base.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ),
          titleSmall: base.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
          bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 1.45),
          bodySmall: base.bodySmall?.copyWith(fontSize: 12.5, height: 1.4),
          labelLarge: base.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: base.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          labelSmall: base.labelSmall?.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        )
        .apply(bodyColor: color, displayColor: color);
  }

  static ThemeData _build(
    ColorScheme scheme,
    Color background,
    SahraColors sahra,
  ) {
    final textTheme = _textTheme(scheme.onSurface);
    final mediumShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMedium),
    );
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: textTheme,
      extensions: [sahra],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 22),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder(scheme.outlineVariant),
        enabledBorder: inputBorder(scheme.outlineVariant),
        focusedBorder: inputBorder(scheme.primary, 1.6),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error, 1.6),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        // onSurfaceVariant et non outline, réservé aux traits et aux icônes :
        // un texte demande un contraste d'au moins 4,5:1.
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        errorMaxLines: 3,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: mediumShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: mediumShape,
          side: BorderSide(color: scheme.outlineVariant),
          foregroundColor: scheme.onSurface,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: textTheme.labelMedium,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: scheme.surface,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
        selectedLabelStyle: textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: textTheme.labelSmall,
        showUnselectedLabels: true,
        elevation: 12,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.onPrimaryContainer,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
        splashBorderRadius: BorderRadius.circular(radiusSmall),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.only(
            topEnd: Radius.circular(radiusLarge),
            bottomEnd: Radius.circular(radiusLarge),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentTextStyle: textTheme.bodyMedium,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.headlineSmall,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSmall),
          ),
        ),
      ),
    );
  }
}
