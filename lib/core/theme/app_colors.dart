import 'package:flutter/material.dart';

/// Raw brand color tokens — the single source of hex values (plan.md §3.1).
///
/// Palette: **"Ink & Cobalt"** — warm ink/paper neutrals, one cobalt *action*
/// accent (buttons, links, focus, primary text accents) and one apricot
/// *signal* accent (highlight markers, mono code text). Two accents, each with
/// one job; everything else is warm neutral so the 44 colourful app icons pop.
///
/// Contrast (WCAG): every text-bearing token below clears 4.5:1 on its canvas;
/// `onPrimary`/`onMarker` clear 4.5:1 on their fills.
///
/// Widgets must NOT reference these directly: they consume `colorScheme` and
/// the token ThemeExtensions (`BrandColors`, `CategoryColors`) built from these.
/// The theme layer is the only place raw hex is allowed.
abstract final class AppColors {
  const AppColors._();

  // ───────────────────────── Light — "Paper" (#F3F1EA) ─────────────────────
  static const Color lBackground = Color(0xFFF3F1EA);
  static const Color lOnBackground = Color(0xFF15140F);
  static const Color lSurface = Color(0xFFFBFAF6);
  static const Color lOnSurface = Color(0xFF1D1C17);
  static const Color lSurfaceVariant = Color(0xFFECE9E0);
  static const Color lSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lMuted = Color(0xFF66635A); // 5.3:1 on paper
  static const Color lOutline = Color(0xFFDEDAD0);
  static const Color lOutlineStrong = Color(0xFFC9C4B6);
  static const Color lPrimary = Color(0xFF2B3FE0); // cobalt, 6.4:1 on paper
  static const Color lPrimaryHover = Color(0xFF2333C2);
  static const Color lPrimaryPressed = Color(0xFF1C29A3);
  static const Color lOnPrimary = Color(0xFFFFFFFF);
  static const Color lSecondary = Color(0xFFA84A18); // burnt apricot, 5.3:1
  static const Color lAccent = Color(0xFF2B3FE0);
  static const Color lAccentSoft = Color(0xFFE2E5FF); // periwinkle wash
  static const Color lFocusRing = Color(0xFF2B3FE0);
  static const Color lSuccess = Color(0xFF1F7A4D);
  static const Color lWarning = Color(0xFFB7791F);
  static const Color lDanger = Color(0xFFC13C37);
  static const Color lGlassTint = Color(0xE6F3F1EA); // paper @ 90%
  static const Color lGlow = Color(0x00000000); // no glow in light
  static const Color lCodeText = Color(0xFFA84A18);
  static const Color lFolio = Color(0xFFA29E92);
  static const Color lMarker = Color(0xFFFFC9A6); // apricot highlighter
  static const Color lOnMarker = Color(0xFF15140F);

  // ───────────────────────── Dark — "Ink" (#0E0E0C, default) ───────────────
  static const Color dBackground = Color(0xFF0E0E0C);
  static const Color dOnBackground = Color(0xFFF2EFE6);
  static const Color dSurface = Color(0xFF161613);
  static const Color dOnSurface = Color(0xFFDCD8CC);
  static const Color dSurfaceVariant = Color(0xFF1E1E1A);
  static const Color dSurfaceElevated = Color(0xFF24241F);
  static const Color dMuted = Color(0xFF9C988C); // 6.7:1 on ink
  static const Color dOutline = Color(0xFF2A2924);
  static const Color dOutlineStrong = Color(0xFF3B3A33);
  static const Color dPrimary = Color(0xFF7F90FF); // electric periwinkle, 6.7:1
  static const Color dPrimaryHover = Color(0xFF98A6FF);
  static const Color dPrimaryPressed = Color(0xFF6A7CF5);
  static const Color dOnPrimary = Color(0xFF0E0E0C);
  static const Color dSecondary = Color(0xFFFFA877); // apricot
  static const Color dAccent = Color(0xFF7F90FF);
  static const Color dAccentSoft = Color(0xFF1C2040); // deep indigo wash
  static const Color dFocusRing = Color(0xFF7F90FF);
  static const Color dSuccess = Color(0xFF5BD69A);
  static const Color dWarning = Color(0xFFE3B341);
  static const Color dDanger = Color(0xFFFF6B6B);
  static const Color dGlassTint = Color(0xD90E0E0C); // ink @ 85%
  static const Color dGlow = Color(0x407F90FF);
  static const Color dCodeText = Color(0xFFF4B087);
  static const Color dFolio = Color(0xFF5E5B52);
  static const Color dMarker = Color(0xFFFFA877); // apricot highlighter
  static const Color dOnMarker = Color(0xFF0E0E0C);

  // ───────────────────────── Category hues (light, ~4.5:1 on #FBFAF6) ───────
  static const Color lCatEcommerce = Color(0xFF0E7F62);
  static const Color lCatGames = Color(0xFFC2410C);
  static const Color lCatBooking = Color(0xFF0E7490);
  static const Color lCatBusiness = Color(0xFF2B3FE0);
  static const Color lCatFood = Color(0xFFB45309);
  static const Color lCatServices = Color(0xFF4F46E5);
  static const Color lCatMedical = Color(0xFF0D9488);
  static const Color lCatEducation = Color(0xFF7C3AED);
  static const Color lCatTravel = Color(0xFF0369A1);

  // ───────────────────────── Category hues (dark, on #161613) ───────────────
  static const Color dCatEcommerce = Color(0xFF6EE7B7);
  static const Color dCatGames = Color(0xFFFB923C);
  static const Color dCatBooking = Color(0xFF67E8F9);
  static const Color dCatBusiness = Color(0xFF7F90FF);
  static const Color dCatFood = Color(0xFFFCD34D);
  static const Color dCatServices = Color(0xFFA5B4FC);
  static const Color dCatMedical = Color(0xFF5EEAD4);
  static const Color dCatEducation = Color(0xFFC4B5FD);
  static const Color dCatTravel = Color(0xFF7DD3FC);
}
