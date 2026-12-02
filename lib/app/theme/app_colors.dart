import 'package:flutter/material.dart';

/// Semantic colors synced with RikiPath.Web (`src/styles/tokens.css`, Sakura V3.1).
///
/// Sakura stays a purposeful accent on neutral surfaces: large areas remain
/// neutral (`backgroundPrimary`, `surfacePrimary`), while Sakura marks primary
/// actions, selections, and active learning states.
abstract final class AppColors {
  // Brand — Harmonized with Login Soft Sakura Rose Design Reference
  static const Color brandPrimary = Color(0xFFE05A7A);

  // Semantic Material & System Aliases
  static const Color primary = brandPrimary;
  static const Color primaryContainer = brandTint;
  static const Color textTertiary = textMuted;

  static const Color brandPrimaryPressed = Color(0xFFCC4B6B);
  static const Color brandStrong = Color(0xFFB53D5C);
  static const Color brandDeep = Color(0xFF9E3350);
  @Deprecated('Use brandPrimaryPressed instead.')
  static const Color mentorAction = brandPrimaryPressed;
  @Deprecated('Use brandStrong instead.')
  static const Color mentorActionPressed = brandStrong;
  static const Color brandPrimaryDisabled = Color(0xFFEAE0E2);
  static const Color brandSecondary = Color(0xFFF8BBD0);
  static const Color brandSecondaryPressed = Color(0xFFFCEAEF);
  static const Color brandTint = Color(0xFFFFF4F7);
  static const Color brandSoft = Color(0xFFFCEAEF);
  static const Color brandBorder = Color(0xFFF2CCD7);
  static const Color brandSelectedTint = brandTint;
  static const Color brandSelectedBorder = brandPrimary;
  static const Color brandShadowSoft = Color(0x14E05A7A);
  static const Color brandShadow = Color(0x3DCC4B6B);
  static const Color brandShadowStrong = Color(0x59CC4B6B);
  static const Color neutralShadowSoft = Color(0x08192337);
  static const Color neutralShadow = Color(0x12192337);

  // Neutral foundations — Warm Ivory & Crisp White (`tokens.css`)
  static const Color backgroundPrimary = Color(0xFFFAF8F6);
  static const Color backgroundSecondary = Color(0xFFFCFBFA);
  static const Color surfacePrimary = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF5F2F3);
  static const Color surfaceMutedStrong = Color(0xFFEDE8EA);

  static const Color authBackground = backgroundSecondary;

  static const Color background = backgroundPrimary;
  static const Color profileBackground = backgroundPrimary;
  static const Color profileNeutralSurface = surfacePrimary;
  static const Color profileAccentSurface = brandTint;
  static const Color surface = surfacePrimary;
  static const Color surfaceSubtle = surfaceMuted;
  static const Color surfaceContainer = brandSoft;
  static const Color surfaceContainerHigh = Color(0xFFFCEAEF);
  static const Color input = surfacePrimary;
  static const Color inputProcessing = surfaceMuted;

  // Text — WCAG AA Contrast (`tokens.css`)
  static const Color textPrimary = Color(0xFF2D282A);
  static const Color textBody = Color(0xFF2D282A);
  static const Color textSecondary = Color(0xFF5F5559);
  static const Color textMuted = Color(0xFF776C70);
  static const Color textDisabled = Color(0xFF9E9397);

  static const Color border = Color(0xFFE8E8ED);
  static const Color borderStrong = Color(0xFFD9D5DC);
  static const Color borderFocused = brandPrimary;

  // Status (`tokens.css` & `STATUS_COLOR_MATRIX.md`)
  static const Color error = Color(0xFFC22A2A);
  static const Color errorText = Color(0xFFC22A2A);
  static const Color errorBackground = Color(0xFFFEF1F1);
  static const Color errorBorder = Color(0xFFF3C4C4);

  static const Color success = Color(0xFF0D7A42);
  static const Color successAccent = Color(0xFF0D7A42);
  static const Color successBackground = Color(0xFFECF8F0);
  static const Color successBackgroundSoft = Color(0xFFECF8F0);
  static const Color successBorder = Color(0xFFBBE5C8);
  static const Color successBorderSoft = Color(0xFFBBE5C8);

  static const Color warning = Color(0xFF8C4D0C);
  static const Color warningAccent = Color(0xFFD97706);
  static const Color warningBackground = Color(0xFFFFF9EB);
  static const Color warningBorder = Color(0xFFF5DC9C);
  static const Color warningText = Color(0xFF8C4D0C);

  static const Color orangeText = Color(0xFF9A3F0F);
  static const Color orangeBackground = Color(0xFFFFF2E8);
  static const Color orangeBorder = Color(0xFFFBC9A3);

  static const Color info = Color(0xFF2563A6);
  static const Color infoBackground = Color(0xFFEAF5FF);
  static const Color infoBorder = Color(0xFFBFDEFA);

  // Semantic Streak & CountBadge tokens
  static const Color streakFire = Color(0xFFE05324);
  static const Color streakFirePressed = Color(0xFFC24816);
  static const Color streakFireBackground = Color(0xFFFFF2ED);
  static const Color streakFireBorder = Color(0xFFFBC9A3);
  static const Color countBadge = Color(0xFFD63F30);

  // Learner Visual System V2 — Pastel Semantic Surface Family (`tokens.css`)
  static const Color navy = Color(0xFF25304D);
  static const Color navyBackground = Color(0xFFF1F4FA);
  static const Color navyBorder = Color(0xFFD4DCF0);

  static const Color mint = Color(0xFF167C53);
  static const Color mintBackground = Color(0xFFECF9F2);
  static const Color mintBorder = Color(0xFFBEE8D2);

  static const Color lavender = Color(0xFF6638B5);
  static const Color lavenderBackground = Color(0xFFF5F0FD);
  static const Color lavenderBorder = Color(0xFFDDD0F7);

  static const Color peach = Color(0xFFB65A06);
  static const Color peachBackground = Color(0xFFFFF5EA);
  static const Color peachBorder = Color(0xFFF5D5AE);

  static const Color sky = Color(0xFF1D62AB);
  static const Color skyBackground = Color(0xFFEEF6FD);
  static const Color skyBorder = Color(0xFFC8E0F8);

  // Unified Calendar & SRS Category Tokens (`tokens.css`)
  static const Color calSrs = Color(0xFFD5A12F);
  static const Color calSrsBackground = Color(0xFFFFF8E7);
  static const Color calSrsBorder = Color(0xFFF1D992);
  static const Color calSrsText = Color(0xFF7A560E);

  static const Color calHomework = Color(0xFFDC6977);
  static const Color calHomeworkBackground = Color(0xFFFFF1F3);
  static const Color calHomeworkBorder = Color(0xFFF5C6CD);
  static const Color calHomeworkText = Color(0xFF8F2D3A);

  static const Color calClass = Color(0xFF2F9B6B);
  static const Color calClassBackground = Color(0xFFEAF8F0);
  static const Color calClassBorder = Color(0xFFB8E5CE);
  static const Color calClassText = Color(0xFF16593B);

  static const Color calReminder = Color(0xFF477FDC);
  static const Color calReminderBackground = Color(0xFFEDF4FF);
  static const Color calReminderBorder = Color(0xFFC3D9FA);
  static const Color calReminderText = Color(0xFF1E4994);

  // Calm feature accents keep cards neutral while giving each learning tool
  // a stable visual meaning.
  static const Color featureBlue = Color(0xFF4F6F99);
  static const Color featureBluePressed = Color(0xFF3D587B);
  static const Color featureBlueBackground = Color(0xFFEEF3F8);
  static const Color featureBlueBorder = Color(0xFFD6E0EA);

  static const Color featureViolet = Color(0xFF74558A);
  static const Color featureVioletPressed = Color(0xFF5B426D);
  static const Color featureVioletBackground = Color(0xFFF4EFF7);
  static const Color featureVioletBorder = Color(0xFFDDD1E5);

  static const Color featureIndigo = Color(0xFF4F628C);
  static const Color featureIndigoPressed = Color(0xFF3E4F73);
  static const Color featureIndigoBackground = Color(0xFFEFF1F7);
  static const Color featureIndigoBorder = Color(0xFFD4DAE7);

  static const Color featureTeal = Color(0xFF2E7872);
  static const Color featureTealPressed = Color(0xFF245F5A);
  static const Color featureTealBackground = Color(0xFFEDF7F5);
  static const Color featureTealBorder = Color(0xFFCBE4DF);

  static const Color featureAmber = Color(0xFF956119);
  static const Color featureAmberPressed = Color(0xFF754B12);
  static const Color featureAmberBackground = Color(0xFFFFF5E7);
  static const Color featureAmberBorder = Color(0xFFEED9B8);

  // Compatibility roles used throughout existing learner presentation.
  static const Color learnerBackground = background;
  static const Color learnerSurfaceLow = backgroundSecondary;
  static const Color learnerSurface = surfacePrimary;
  static const Color learnerSurfaceHigh = surfaceMuted;
  static const Color learnerSurfaceHighest = surfaceMutedStrong;
  static const Color learnerTextPrimary = textPrimary;
  static const Color learnerTextSecondary = textSecondary;
  static const Color learnerOutline = border;
  static const Color learnerPrimaryFixed = surfaceContainer;
  static const Color learnerTertiary = peach;
  static const Color learnerTertiaryBackground = peachBackground;

  // Sakura Pink Tone JLPT Badges (N5..N1)
  static const Color jlptN5Foreground = brandStrong;
  static const Color jlptN5Background = brandTint;
  static const Color jlptN4Foreground = brandStrong;
  static const Color jlptN4Background = brandTint;
  static const Color jlptN3Foreground = brandStrong;
  static const Color jlptN3Background = brandTint;
  static const Color jlptBadgeBorder = brandBorder;

  static const Color progressTrack = surfaceContainer;

  // Skill accents
  static const Color skillGrammar = Color(0xFFB65A06);
  static const Color skillListening = Color(0xFF7A35C7);
  static const Color skillListeningBackground = Color(0xFFF6F1FD);

  static const Color danger = errorText;

  // Sakura Tonal Scale
  static const Color sakura50 = brandTint;
  static const Color sakura100 = brandSoft;
  static const Color sakura200 = Color(0xFFFDC8D3);
  static const Color sakura300 = Color(0xFFF99CB0);
  static const Color sakura400 = Color(0xFFEE6F8E);
  static const Color sakura500 = brandPrimary;
  static const Color sakura600 = brandPrimaryPressed;
  @Deprecated('Use brandStrong instead — dark wine palette deprecated in V3.1.')
  static const Color sakura700 = Color(0xFFA1334E);
  @Deprecated('Use brandDeep instead — dark wine palette deprecated in V3.1.')
  static const Color sakura800 = Color(0xFF82273D);
  @Deprecated('Use brandDeep instead — dark wine palette deprecated in V3.1.')
  static const Color sakura900 = Color(0xFF651E2F);
  @Deprecated('Use brandStrong or brandDeep instead — dark wine palette deprecated in V3.1.')
  static const Color sakuraDeep = Color(0xFF8C2340);

  // Surfaces
  static const Color cardWarmWhite = surfacePrimary;
  static const Color cardWarmPorcelain = backgroundSecondary;
  static const Color cardBorderSubtle = Color(0xFFF3E7EA);
  static const Color cardBorderMuted = Color(0xFFEFE8EA);
  static const Color borderSubtlePink = brandBorder;

  // Category Pastel Tones
  static const Color pastelGreenBg = Color(0xFFEBF8F0);
  static const Color pastelGreenFg = Color(0xFF1E824C);
  static const Color pastelGreenBorder = successBorder;

  static const Color pastelBlueBg = Color(0xFFEDF4FD);
  static const Color pastelBlueFg = Color(0xFF1F64B5);
  static const Color pastelBlueBorder = infoBorder;

  static const Color pastelOrangeBg = Color(0xFFFFF4E8);
  static const Color pastelOrangeFg = Color(0xFFB65A06);
  static const Color pastelOrangeBorder = peachBorder;

  static const Color pastelPurpleBg = Color(0xFFF5F0F8);
  static const Color pastelPurpleFg = Color(0xFF74558A);
  static const Color pastelPurpleBorder = lavenderBorder;

  // Gradients for Hero surfaces and banners
  static const LinearGradient sakuraHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[brandTint, brandSoft, backgroundSecondary],
  );

  static const LinearGradient sakuraCardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[surfacePrimary, backgroundSecondary],
  );

  static const LinearGradient sakuraAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[brandPrimary, brandPrimaryPressed],
  );
}
