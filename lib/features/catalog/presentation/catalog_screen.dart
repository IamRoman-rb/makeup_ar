import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/ar/domain/i_makeup_renderer.dart';
import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/presentation/camera_screen.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_look.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_screen.dart';
import 'package:ar_makeup_app/features/ar/presentation/test_filter_view.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_by_step_screen.dart';
import 'package:ar_makeup_app/features/legal/presentation/policy_update_dialog.dart';
import 'package:ar_makeup_app/shared/widgets/shared_bottom_nav.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart'; // <-- 1. Importamos el traductor
import 'package:ar_makeup_app/features/catalog/presentation/catalog_labels.dart';
import 'package:ar_makeup_app/features/catalog/presentation/look_cover.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';
import 'package:ar_makeup_app/shared/platform/app_store_policy.dart';
import 'package:ar_makeup_app/features/studio/domain/studio_look.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  // Filtros del catálogo: "Todos", las ocasiones (LookCategory.occasions; el
  // valor guardado en la base nunca se traduce) y "Ojos", donde están los
  // filtros de solo delineado. Los looks con otra categoría (looks viejos por
  // región) solo aparecen en "Todos".
  static final List<String> internalCategories = [
    'All',
    for (final category in LookCategory.occasions) category.wireName,
    LookCategory.eyes.wireName,
  ];
  int selectedCategoryIndex = 0;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Una vez: creados en build, cada tecla de la búsqueda o cada categoría se
  // resuscribía y la lista pasaba por el spinner.
  final AppUser? _user = AppServices.auth.currentUser;
  late final Stream<AppUser?> _userStream = AppServices.auth.watchCurrentUser();
  late final Stream<Set<String>> _savedStream = AppServices.savedLooks.watchSavedIds(_user?.id ?? '');
  // Los guardados en un notifier: tocar un corazón reconstruye solo los
  // corazones, no la pantalla con todas las tarjetas.
  final ValueNotifier<Set<String>> _saved = ValueNotifier(const <String>{});
  StreamSubscription<Set<String>>? _savedSubscription;
  // Ya ordenado por el repositorio (catalog_order).
  late final Stream<List<CatalogLook>> _looksStream = AppServices.catalog.watchLooks();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() { _searchQuery = _searchController.text.toLowerCase(); });
    });
    _savedSubscription = _savedStream.listen((ids) => _saved.value = ids);
    AppServices.policyUpdatePending.addListener(_onPolicyUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onPolicyUpdate());
  }

  /// Cambió la versión de términos y privacidad: el catálogo es la pantalla
  /// de inicio con sesión, así que el aviso para aceptar sale acá.
  bool _policyDialogOpen = false;

  void _onPolicyUpdate() {
    if (!mounted || _policyDialogOpen || !AppServices.policyUpdatePending.value) return;
    _policyDialogOpen = true;
    showPolicyUpdateDialog(context, info: AppServices.legalInfo, onAccept: AppServices.acceptPolicy)
        .whenComplete(() => _policyDialogOpen = false);
  }

  @override
  void dispose() {
    AppServices.policyUpdatePending.removeListener(_onPolicyUpdate);
    _savedSubscription?.cancel();
    _saved.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Tocar un look: con receta, el espejo con ese look puesto y el botón
  /// "Ver tutorial"; sin receta (looks viejos), el tutorial directo.
  void _openLook(BuildContext context, String lookId, MakeupRecipe? recipe) {
    final navigator = Navigator.of(context);
    if (recipe == null) {
      navigator.push(MaterialPageRoute<void>(builder: (_) => StepByStepScreen(lookId: lookId)));
      return;
    }
    final look = TestFilterOption(id: 'look-$lookId', label: recipe.name, recipe: recipe);
    navigator.push(lookCameraRoute(lookId, look));
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final l10n = AppLocalizations.of(context)!; // <-- 2. Instanciamos el traductor

    if (user == null) return Scaffold(body: Center(child: Text(l10n.loginFirst)));

    // 3. Categorías visuales (Traducidas según el idioma seleccionado)
    final List<String> displayCategories = [
      l10n.categoryAll,
      for (final category in internalCategories.skip(1)) lookCategoryLabel(l10n, category),
    ];

    final language = Localizations.localeOf(context).languageCode;

    return StreamBuilder<AppUser?>(
      stream: _userStream,
      initialData: user,
      builder: (context, userSnapshot) {
        // El VIP puede cambiar con la app abierta (lo trae refreshVip).
        final viewer = userSnapshot.data ?? user;
        return Scaffold(
      body: SafeArea(
        // Lista perezosa: solo se construyen (y decodifican sus portadas) las
        // tarjetas que entran en pantalla.
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              sliver: SliverToBoxAdapter(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                // Título traducido
                Text(l10n.discoverLooks, style: GoogleFonts.playfairDisplay(fontSize: 32, fontWeight: FontWeight.bold, color: context.colors.ink)),
                const SizedBox(height: 20),

                // BARRA DE BÚSQUEDA
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: GoogleFonts.inter(color: context.colors.ink),
                    decoration: InputDecoration(
                      icon: Icon(Icons.search, color: context.colors.muted),
                      hintText: l10n.searchHint, // Placeholder traducido
                      hintStyle: GoogleFonts.inter(color: context.colors.muted, fontSize: 14),
                      border: InputBorder.none,
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(icon: Icon(Icons.clear, color: context.colors.muted, size: 18), onPressed: () => _searchController.clear())
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 21),

                // BOTONES DE CATEGORÍAS (Usan displayCategories). La fila mide
                // 48 dp para el área táctil; el chip se ve de 40.
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: displayCategories.length,
                    itemBuilder: (context, index) {
                      final isSelected = selectedCategoryIndex == index;
                      return Semantics(
                        button: true,
                        selected: isSelected,
                        child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => selectedCategoryIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10, top: 4, bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? context.colors.ink : context.colors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isSelected ? context.colors.ink : context.colors.divider),
                          ),
                          child: Text(
                            displayCategories[index], // Muestra el texto en el idioma actual
                            style: GoogleFonts.inter(
                              color: isSelected ? context.colors.onInk : context.colors.ink,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30),
              ],
                ),
              ),
            ),

                // LISTA DE FILTROS
                StreamBuilder<List<CatalogLook>>(
                        stream: _looksStream,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: context.colors.gold)));
                          }

                          if (snapshot.hasError) {
                            return SliverToBoxAdapter(
                                child: Padding(padding: const EdgeInsets.all(40.0), child: Text(l10n.catalogLoadError('${snapshot.error}'))));
                          }

                          // Caso de base de datos vacía general
                          final allLooks = snapshot.data ?? const <CatalogLook>[];
                          if (allLooks.isEmpty) {
                            return SliverToBoxAdapter(
                                child: Padding(padding: const EdgeInsets.all(40.0), child: Text(l10n.noLooksFound(l10n.categoryAll))));
                          }

                          // LÓGICA DE DOBLE FILTRADO
                          final filteredLooks = allLooks.where((look) {
                            // 1. Validar barra de búsqueda
                            final name = look.nameFor(language).toLowerCase();
                            final matchesSearch = name.contains(_searchQuery);

                            // 2. Validar categoría (Usa la categoría interna en inglés)
                            final dbCategory = look.category.toLowerCase();
                            final internalSelectedCategory = internalCategories[selectedCategoryIndex].toLowerCase();

                            final matchesCategory = selectedCategoryIndex == 0 || dbCategory == internalSelectedCategory;

                            return matchesSearch && matchesCategory;
                          }).toList();

                          // Mensajes de vacío dinámicos (Usan métodos de traducción con variables)
                          if (filteredLooks.isEmpty) {
                            return SliverToBoxAdapter(child: Padding(
                                padding: const EdgeInsets.all(40.0),
                                child: Text(
                                  _searchQuery.isNotEmpty
                                      ? l10n.noResultsFor(_searchQuery, displayCategories[selectedCategoryIndex])
                                      : l10n.noLooksFound(displayCategories[selectedCategoryIndex]),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(color: context.colors.muted),
                                )
                            ));
                          }

                          return SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            sliver: SliverList.builder(
                            itemCount: filteredLooks.length,
                            itemBuilder: (context, index) {
                              final look = filteredLooks[index];
                              final localizedName = look.nameFor(language);
                              final name = localizedName.isEmpty ? l10n.unknownLook : localizedName;
                              // Sin VIP, un look VIP solo avisa: la app no lleva a pagar.
                              final locked = !isAppStoreIOS && look.vipOnly && !viewer.canSeePremiumAt(DateTime.now());
                              final category = look.category;
                              final image = look.image;

                              // Looks del Studio: receta válida para este motor.
                              final recipe = look.recipe;

                              return Semantics(
                                button: true,
                                child: GestureDetector(
                                onTap: locked
                                    ? () => ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(SnackBar(content: Text(l10n.lookVipOnly)))
                                    : () => _openLook(context, look.id, recipe),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 30),
                                  child: Column(
                                    children: [
                                      Stack(
                                        children: [
                                          // El nombre ya está debajo: la portada no se anuncia.
                                          ExcludeSemantics(
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(15),
                                              child: LookCover(imageUrl: image, recipe: recipe),
                                            ),
                                          ),
                                          if (!isAppStoreIOS && look.vipOnly)
                                            Positioned(top: 9, left: 9, child: _VipBadge(locked: locked)),
                                          Positioned(
                                            top: 9,
                                            right: 9,
                                            child: ValueListenableBuilder<Set<String>>(
                                              valueListenable: _saved,
                                              builder: (context, savedLooks, _) {
                                                final isSaved = savedLooks.contains(look.id);
                                                return _CardIconButton(
                                                  tooltip: isSaved ? l10n.unsaveLookTooltip : l10n.saveLookTooltip,
                                                  toggled: isSaved,
                                                  onTap: () => AppServices.savedLooks.toggle(userId: user.id, lookId: look.id),
                                                  icon: Icon(
                                                    isSaved ? Icons.favorite : Icons.favorite_border,
                                                    color: isSaved ? const Color(0xFFE91E63) : context.colors.muted,
                                                    size: 20,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 15),
                                      Text(name, style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.bold, color: context.colors.ink)),
                                      const SizedBox(height: 5),
                                      Text(lookCategoryLabel(l10n, category), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: context.colors.goldText, letterSpacing: 1.2)),
                                    ],
                                  ),
                                ),
                                ),
                              );
                            },
                            ),
                          );
                        },
                      ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
      bottomNavigationBar: const SharedBottomNav(currentIndex: 0),
    );
      },
    );
  }
}

/// Marca de un look VIP sobre la portada; con candado si la persona no tiene
/// el VIP. Solo informa: no lleva a ningún lado.
class _VipBadge extends StatelessWidget {
  const _VipBadge({required this.locked});

  final bool locked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: locked ? l10n.lookVipOnly : l10n.lookVipBadge,
      excludeSemantics: true,
      child: Container(
        key: ValueKey(locked ? 'look-vip-locked' : 'look-vip'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: context.colors.surface.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(locked ? Icons.lock_outline : Icons.workspace_premium, size: 16, color: context.colors.goldText),
            const SizedBox(width: 4),
            Text(l10n.lookVipBadge, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: context.colors.goldText)),
          ],
        ),
      ),
    );
  }
}

/// Botón redondo sobre la portada: se ve de 36 dp y el área táctil mide 48
/// (guía de Android). [tooltip] es también la etiqueta para TalkBack.
class _CardIconButton extends StatelessWidget {
  const _CardIconButton({required this.tooltip, required this.onTap, required this.icon, this.toggled});

  final String tooltip;
  final VoidCallback onTap;
  final Widget icon;

  /// Para el corazón: guardado o no.
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: tooltip,
        toggled: toggled,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.colors.surface.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El espejo con [look] puesto, abierto desde el catálogo.
///
/// "Ver tutorial" reemplaza a la cámara: el tutorial no la necesita y en el
/// E20 conviene liberarla (motor y cámara ocupan memoria). Por eso, al volver
/// del tutorial (flecha, atrás del sistema o "Finalizar"), se abre de nuevo
/// el espejo con el mismo look en lugar de caer en el catálogo.
///
/// [renderer]: para tests (uno por cada vez que se abre el espejo).
Route<void> lookCameraRoute(String lookId, TestFilterOption look, {IMakeupRenderer Function()? renderer}) {
  final injected = renderer?.call();
  return MaterialPageRoute<void>(
    builder: (camera) => CameraScreen(
      initialLook: look,
      renderer: injected,
      onOpenTutorial: () => Navigator.of(camera).pushReplacement(
        MaterialPageRoute<void>(
          builder: (tutorial) => StepByStepScreen(
            lookId: lookId,
            onBack: () => Navigator.of(tutorial).pushReplacement(lookCameraRoute(lookId, look, renderer: renderer)),
          ),
        ),
      ),
      // La guía abre su propia sesión de cámara: reemplaza a esta.
      onOpenCoach: isAppStoreIOS ? null : () => Navigator.of(camera).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => CoachScreen(look: look)),
      ),
    ),
  );
}
