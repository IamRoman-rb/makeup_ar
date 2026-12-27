/// Catálogo de looks y tutoriales, y looks guardados por usuario. Dominio
/// puro: sin Flutter ni base de datos.
library;

import '../../ar/domain/makeup_recipe.dart';

/// Texto por idioma (`es`, `en`, `pt`, `fr`). Los looks viejos guardaban un
/// solo texto: se lee como `es`.
typedef LocalizedText = Map<String, String>;

/// Texto de [text] en [languageCode]; si falta, en español; si tampoco, el
/// primero que haya; si no hay ninguno, vacío.
String localizedText(LocalizedText text, String languageCode) {
  final exact = text[languageCode];
  if (exact != null && exact.trim().isNotEmpty) return exact;
  final spanish = text['es'];
  if (spanish != null && spanish.trim().isNotEmpty) return spanish;
  for (final value in text.values) {
    if (value.trim().isNotEmpty) return value;
  }
  return '';
}

/// Un paso del tutorial.
final class TutorialStep {
  const TutorialStep({
    this.title = const {},
    this.image = '',
    this.description = const {},
    this.colors = const [],
    this.parts = const [],
  });

  /// Paso con texto en un solo idioma (se guarda como `es`).
  TutorialStep.single({String title = '', this.image = '', String description = ''})
      : title = {if (title.isNotEmpty) 'es': title},
        description = {if (description.isNotEmpty) 'es': description},
        colors = const [],
        parts = const [];

  final LocalizedText title;

  /// URL de la imagen del paso; vacía sin imagen.
  final String image;
  final LocalizedText description;

  /// Colores del paso (0xRRGGBB), sacados de la receta: las muestras que ve
  /// el usuario en lugar de una foto.
  final List<int> colors;

  /// Zonas de la cara que trabaja el paso (nombres de `TutorialPart`, en el
  /// orden del paso): la ilustración del paso las dibuja con su movimiento.
  /// Vacío en pasos viejos o del servidor: sin ilustración.
  final List<String> parts;

  String titleFor(String languageCode) => localizedText(title, languageCode);
  String descriptionFor(String languageCode) => localizedText(description, languageCode);

  bool get isEmpty =>
      title.values.every((t) => t.trim().isEmpty) &&
      image.trim().isEmpty &&
      description.values.every((t) => t.trim().isEmpty) &&
      colors.isEmpty;

  Map<String, Object> toJson() => {
    'title': title,
    'image': image,
    'description': description,
    if (colors.isNotEmpty) 'colors': [for (final rgb in colors) _hex(rgb)],
    if (parts.isNotEmpty) 'parts': parts,
  };

  /// null si no es un mapa. Acepta el formato viejo (textos sueltos).
  static TutorialStep? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final image = raw['image'];
    final colors = raw['colors'];
    final parts = raw['parts'];
    return TutorialStep(
      title: _localized(raw['title']),
      image: image is String ? image : '',
      description: _localized(raw['description']),
      colors: colors is List ? [for (final c in colors) ?_parseHex(c)] : const [],
      parts: parts is List ? [for (final part in parts) if (part is String) part] : const [],
    );
  }

  static LocalizedText _localized(Object? value) {
    if (value is String) return value.isEmpty ? const {} : {'es': value};
    if (value is Map) {
      return {
        for (final entry in value.entries)
          if (entry.key is String && entry.value is String) entry.key as String: entry.value as String,
      };
    }
    return const {};
  }

  static String _hex(int rgb) => '#${(rgb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static int? _parseHex(Object? value) {
    if (value is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) return null;
    return int.parse(value.substring(1), radix: 16);
  }
}

final class CatalogLook {
  const CatalogLook({
    required this.id,
    required this.name,
    required this.category,
    required this.sortKey,
    this.image,
    this.steps = const [],
    this.recipe,
    this.names = const {},
    this.vipOnly = false,
  });

  final String id;

  /// Nombre en español (o el único que tenga).
  final String name;

  /// Nombre por idioma, si vino del servidor; vacío: solo [name].
  final LocalizedText names;

  /// Probar el look o ver su tutorial pide VIP (AppUser.canSeePremiumAt).
  final bool vipOnly;

  /// Nombre en [languageCode]; si no está, [name].
  String nameFor(String languageCode) {
    final localized = localizedText(names, languageCode);
    return localized.isEmpty ? name : localized;
  }

  /// LookCategory.wireName (la ocasión: 'Day', 'Night', 'Cocktail', 'Gothic'); texto libre en
  /// looks viejos.
  final String category;

  /// catalogSortKey: menor primero.
  final int sortKey;

  /// Portada: URL `http(s)`, un asset de la app (`asset:covers/...`) o null
  /// (la portada generada desde la receta).
  final String? image;
  final List<TutorialStep> steps;

  /// Receta para "Probar en AR"; null en looks solo de tutorial o si la
  /// receta no valida o es de un motor más nuevo.
  final MakeupRecipe? recipe;
}

/// Lo que guarda el editor de tutoriales (admin). La receta del look, si
/// tiene, no se toca.
final class TutorialEdit {
  const TutorialEdit({
    required this.name,
    required this.category,
    this.image,
    this.steps = const [],
  });

  final String name;
  final String category;
  final String? image;
  final List<TutorialStep> steps;
}

abstract interface class ICatalogRepository {
  /// Looks del catálogo, ya ordenados (catalog_order.dart).
  Stream<List<CatalogLook>> watchLooks();

  /// Un look; null si no existe o se borró.
  Stream<CatalogLook?> watchLook(String id);

  Future<CatalogLook?> look(String id);

  /// Crea ([id] null) o actualiza un tutorial. Devuelve el id.
  Future<String> saveTutorial(TutorialEdit edit, {String? id, required String userId});

  Future<void> deleteLook(String id);
}

abstract interface class ISavedLooksRepository {
  /// Ids de los looks que guardó [userId].
  Stream<Set<String>> watchSavedIds(String userId);

  /// Guarda el look si no estaba guardado; si estaba, lo quita.
  Future<void> toggle({required String userId, required String lookId});
}
