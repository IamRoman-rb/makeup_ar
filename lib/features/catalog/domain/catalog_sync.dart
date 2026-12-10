/// Catálogo de filtros del servidor (docs/ar_engine/CATALOG_API.md): lo que
/// llega por `GET /v1/catalog?since=` y el contrato para traerlo. Dominio
/// puro: sin Flutter ni base de datos.
library;

import 'catalog_look.dart';

/// Un ítem del catálogo del servidor, tal como llega. La receta no se valida
/// acá: la valida quien la guarda (`lookRecipe`).
final class RemoteCatalogItem {
  const RemoteCatalogItem({
    required this.id,
    required this.names,
    required this.category,
    required this.vipOnly,
    required this.recipe,
    required this.updatedAt,
    required this.version,
    this.thumbnailUrl,
    this.minEngine,
  });

  final String id;

  /// Nombre por idioma; `es` siempre está.
  final LocalizedText names;

  /// LookCategory.wireName ('Day', 'Night', 'Cocktail', 'Gothic', o una
  /// región en looks viejos).
  final String category;
  final bool vipOnly;

  /// La receta `makeup-recipe/2` en JSON, sin validar.
  final Map<String, Object?> recipe;

  /// `/thumbs/...` (relativa al servidor), `https://...` o null.
  final String? thumbnailUrl;
  final DateTime updatedAt;

  /// Versión del catálogo en la que cambió.
  final int version;

  /// Versión mínima del motor que la dibuja; null: cualquiera. Opcional en el
  /// contrato: un servidor viejo no la manda.
  final int? minEngine;

  static final RegExp _id = RegExp(r'^[a-z0-9][a-z0-9_-]{0,63}$');

  /// null si al ítem le falta algo o tiene un tipo que no corresponde.
  static RemoteCatalogItem? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    final category = raw['category'];
    final vipOnly = raw['vipOnly'];
    final recipe = raw['recipe'];
    final thumbnail = raw['thumbnailUrl'];
    final updatedAt = raw['updatedAt'] is String ? DateTime.tryParse(raw['updatedAt'] as String) : null;
    final version = raw['version'];
    if (id is! String || !_id.hasMatch(id) || name is! Map || category is! String || category.isEmpty) return null;
    if (vipOnly is! bool || recipe is! Map || updatedAt == null || version is! int || version < 0) return null;
    if (thumbnail != null && thumbnail is! String) return null;
    final minEngine = raw['minEngine'];
    if (minEngine != null && minEngine is! int) return null;
    final names = <String, String>{
      for (final entry in name.entries)
        if (entry.key is String && entry.value is String && (entry.value as String).trim().isNotEmpty)
          entry.key as String: (entry.value as String).trim(),
    };
    if (!names.containsKey('es')) return null;
    return RemoteCatalogItem(
      id: id,
      names: names,
      category: category,
      vipOnly: vipOnly,
      recipe: {for (final entry in recipe.entries) '${entry.key}': entry.value},
      thumbnailUrl: thumbnail as String?,
      updatedAt: updatedAt.toUtc(),
      version: version,
      minEngine: minEngine as int?,
    );
  }
}

/// Respuesta de `GET /v1/catalog?since=`.
final class CatalogChanges {
  const CatalogChanges({required this.version, this.items = const [], this.deleted = const [], this.skipped = 0});

  /// Versión actual del catálogo: la próxima vez va como `since`.
  final int version;

  /// Ítems que cambiaron después de `since`, en orden de versión.
  final List<RemoteCatalogItem> items;

  /// Ids borrados después de `since`.
  final List<String> deleted;

  /// Ítems que no se pudieron leer (formato inválido); se ignoran.
  final int skipped;

  /// null si el cuerpo no tiene la forma esperada.
  static CatalogChanges? tryFromJson(Map<String, Object?> body) {
    final version = body['version'];
    final items = body['items'];
    final deleted = body['deleted'];
    if (version is! int || version < 0 || items is! List || deleted is! List) return null;
    final parsed = [for (final raw in items) RemoteCatalogItem.tryFromJson(raw)];
    return CatalogChanges(
      version: version,
      items: [for (final item in parsed) ?item],
      deleted: [for (final id in deleted) if (id is String) id],
      skipped: parsed.where((item) => item == null).length,
    );
  }
}

enum CatalogRemoteError { offline, unavailable, invalid }

final class CatalogRemoteException implements Exception {
  const CatalogRemoteException(this.error);

  final CatalogRemoteError error;

  @override
  String toString() => 'CatalogRemoteException(${error.name})';
}

/// El catálogo del servidor.
abstract interface class ICatalogRemote {
  /// Cambios después de [since] (0: todo). Lanza [CatalogRemoteException].
  Future<CatalogChanges> changes({required int since});

  /// Dirección absoluta de una portada (`/thumbs/...` se resuelve contra el
  /// servidor); null si no sirve.
  String? imageUrl(String? thumbnailUrl);
}

/// Resultado de una sincronización.
final class CatalogSyncReport {
  const CatalogSyncReport({
    required this.version,
    this.applied = 0,
    this.rejected = 0,
    this.deleted = 0,
    this.fullReset = false,
  });

  /// Versión del catálogo que quedó guardada.
  final int version;

  /// Ítems guardados (nuevos o cambiados).
  final int applied;

  /// Ítems ignorados: no se pudieron leer, la receta no valida o pide un
  /// motor más nuevo. Queda la versión anterior, si había.
  final int rejected;

  /// Looks marcados como borrados.
  final int deleted;

  /// El servidor tenía una versión menor que la guardada (otra base o un
  /// backup): mandó todo y la app reemplazó su copia.
  final bool fullReset;
}

/// Trae el catálogo del servidor a la base local.
abstract interface class ICatalogSync {
  /// Lanza [CatalogRemoteException] sin red o si el servidor falla; la base
  /// queda como estaba.
  Future<CatalogSyncReport> sync();
}
