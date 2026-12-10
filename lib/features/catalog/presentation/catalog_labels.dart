import 'package:ar_makeup_app/l10n/app_localizations.dart';

/// Etiqueta traducida de la categoría de un look. La categoría se guarda en
/// inglés (LookCategory.wireName: las ocasiones 'Day', 'Night', 'Cocktail',
/// 'Gothic' y las regiones de looks viejos 'Lips', 'Eyes', 'Complexion'): esto
/// solo cambia lo que se muestra. Una desconocida se muestra tal cual.
String lookCategoryLabel(AppLocalizations l10n, String category) => switch (category.toLowerCase()) {
      'day' => l10n.categoryDay,
      'night' => l10n.categoryNight,
      'cocktail' => l10n.categoryCocktail,
      'gothic' => l10n.categoryGothic,
      'lips' => l10n.categoryLips,
      'eyes' => l10n.categoryEyes,
      'complexion' => l10n.categoryComplexion,
      _ => category,
    };
