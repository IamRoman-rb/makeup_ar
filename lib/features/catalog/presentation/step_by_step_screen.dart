import 'package:flutter/material.dart';
import 'package:ar_makeup_app/features/catalog/presentation/look_cover.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/ar/presentation/camera_screen.dart';
import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_look.dart';
import 'package:ar_makeup_app/features/catalog/domain/preset_tutorials.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_illustration.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_screen.dart';
import 'package:ar_makeup_app/features/ar/presentation/test_filter_view.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';
import 'package:ar_makeup_app/shared/platform/app_store_policy.dart';

class StepByStepScreen extends StatefulWidget {
  final String lookId;

  /// Volver desde el tutorial (flecha, atrás del sistema y "Finalizar").
  /// Abierto desde el espejo, el tutorial reemplazó a la cámara: esto la
  /// vuelve a abrir con el mismo look. null = cerrar esta pantalla.
  final VoidCallback? onBack;

  const StepByStepScreen({super.key, required this.lookId, this.onBack});

  @override
  State<StepByStepScreen> createState() => _StepByStepScreenState();
}

class _StepByStepScreenState extends State<StepByStepScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // El stream se crea una vez: creado en build, cada setState (por ejemplo
  // el swipe de paso) se resuscribía, pasaba por "waiting" y reemplazaba la
  // pantalla por un spinner.
  late final Stream<CatalogLook?> _lookStream = AppServices.catalog.watchLook(widget.lookId);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goBack() {
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<CatalogLook?>(
      stream: _lookStream,
      builder: (context, lookSnapshot) {
        if (lookSnapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator(color: context.colors.gold)));
        }

        if (lookSnapshot.hasError) {
          return Scaffold(body: Center(child: Text(l10n.errorWithDetails('${lookSnapshot.error}'))));
        }

        final look = lookSnapshot.data;
        final lookName = look?.nameFor(Localizations.localeOf(context).languageCode) ?? l10n.stepByStepTitle;
        // Un look VIP sin VIP: ni tutorial ni espejo con el look, solo el
        // aviso (la app no lleva a pagar). Llega así desde los guardados.
        final user = AppServices.auth.currentUser;
        final locked = !isAppStoreIOS && look != null && look.vipOnly && !(user?.canSeePremiumAt(DateTime.now()) ?? false);
        final recipe = locked ? null : look?.recipe;
        final steps = locked ? const <TutorialStep>[] : look?.steps ?? const <TutorialStep>[];

        // Con [StepByStepScreen.onBack], el atrás del sistema también vuelve
        // al espejo en lugar de cerrar el tutorial.
        return PopScope(
          canPop: widget.onBack == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _goBack();
          },
          child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: context.colors.ink),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: _goBack,
            ),
            title: Text(
              lookName,
              style: GoogleFonts.playfairDisplay(color: context.colors.ink, fontWeight: FontWeight.bold, fontSize: 20),
            ),
            centerTitle: true,
            actions: [
              // Con receta del Studio: el espejo abre con este look puesto.
              IconButton(
                icon: Icon(recipe == null ? Icons.camera_front_outlined : Icons.auto_awesome, color: context.colors.ink),
                tooltip: recipe == null ? l10n.mirror : l10n.tryOnAr,
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (camera) {
                      final look = recipe == null
                          ? null
                          : TestFilterOption(id: 'look-${widget.lookId}', label: recipe.name, recipe: recipe);
                      return CameraScreen(
                        initialLook: look,
                        // Ya venimos del tutorial: "Ver tutorial" vuelve atrás.
                        onOpenTutorial: look == null ? null : () => Navigator.of(camera).pop(),
                        // La guía reemplaza a la cámara; al salir, vuelve al tutorial.
                        onOpenCoach: look == null || isAppStoreIOS
                            ? null
                            : () => Navigator.of(camera).pushReplacement(
                                  MaterialPageRoute<void>(builder: (_) => CoachScreen(look: look)),
                                ),
                      );
                    },
                  ));
                },
              ),
            ],
          ),
          body: locked ? _buildLockedState() : _buildContent(steps, recipe: recipe, skinTone: user?.profile.skinTone ?? SkinTone.unset),
          ),
        );
      },
    );
  }

  Widget _buildLockedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, color: context.colors.goldText, size: 32),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.lookVipOnly,
              key: const ValueKey('step-by-step-vip-locked'),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: context.colors.muted, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyStepsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Text(
          AppLocalizations.of(context)!.stepsEmpty,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: context.colors.muted, fontSize: 15),
        ),
      ),
    );
  }

  Widget _buildContent(List<TutorialStep> steps, {MakeupRecipe? recipe, required String skinTone}) {
    final language = Localizations.localeOf(context).languageCode;
    final skinRgb = SkinTone.rgbFor(skinTone);
    return Column(
      children: [
        if (steps.isEmpty) Expanded(child: _buildEmptyStepsState()),

        if (steps.isNotEmpty) ...[
          // Indicador de pasos
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                steps.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? context.colors.gold : context.colors.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),

          // Contenido deslizable
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemCount: steps.length,
              itemBuilder: (context, index) {
                final step = steps[index];
                final title = step.titleFor(language);
                final image = step.image;
                final description = step.descriptionFor(language);

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (image.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10))],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LayoutBuilder(
                              builder: (context, constraints) => Image.network(
                              image,
                              height: 300,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              cacheWidth: coverDecodeWidth(context, constraints),
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 300,
                                color: context.colors.divider,
                                child: Icon(Icons.image_not_supported_outlined, color: context.colors.muted),
                              ),
                            ),
                            ),
                          ),
                        ),
                      if (image.isNotEmpty) const SizedBox(height: 30),
                      // Sin foto: la cara (o el ojo) en el tono del usuario
                      // con la zona y el movimiento del paso.
                      if (image.isEmpty && StepIllustration.canDraw(step.parts)) ...[
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: StepIllustration(
                            key: ValueKey('step-illustration-$index'),
                            parts: step.parts,
                            partColors: _partColors(recipe, step.parts),
                            skinRgb: skinRgb,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (step.colors.isNotEmpty) ...[
                        _Swatches(colors: step.colors),
                        const SizedBox(height: 24),
                      ],

                      Text(
                        '${AppLocalizations.of(context)!.stepLabel} ${index + 1}',
                        style: GoogleFonts.inter(color: context.colors.goldText, fontWeight: FontWeight.bold, letterSpacing: 2.0, fontSize: 12),
                      ),
                      const SizedBox(height: 10),

                      if (title.isNotEmpty) ...[
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.playfairDisplay(fontSize: 26, fontWeight: FontWeight.bold, color: context.colors.ink),
                        ),
                        const SizedBox(height: 20),
                      ],

                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 15, color: context.colors.muted, height: 1.6),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
          ),

          // Botones de navegación inferior
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _currentPage == 0
                      ? null
                      : () => _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                  child: Text(
                    AppLocalizations.of(context)!.backBtn,
                    style: GoogleFonts.inter(color: _currentPage == 0 ? context.colors.muted : context.colors.muted, fontWeight: FontWeight.w600),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_currentPage < steps.length - 1) {
                      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    } else {
                      _goBack();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.ink,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: Text(
                    _currentPage == steps.length - 1 ? AppLocalizations.of(context)!.finishBtn : AppLocalizations.of(context)!.nextStepBtn,
                    style: GoogleFonts.inter(color: context.colors.onInk, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Color de cada parte del paso en la receta del look (la primera muestra
/// de esa parte). Sin receta, ninguna: la ilustración usa sus colores.
Map<TutorialPart, int> _partColors(MakeupRecipe? recipe, List<String> parts) {
  if (recipe == null) return const {};
  final byName = TutorialPart.values.asNameMap();
  return {
    for (final name in parts)
      if (byName[name] case final part?)
        if (PresetTutorials.colorsFor(recipe, [part]) case [final rgb, ...]) part: rgb,
  };
}

/// Muestras de color del paso (los productos del look). Decorativas: el
/// texto del paso ya dice qué tono va en cada zona.
class _Swatches extends StatelessWidget {
  const _Swatches({required this.colors});

  final List<int> colors;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final rgb in colors)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Color(0xFF000000 | rgb),
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.divider, width: 2),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 3))],
              ),
            ),
        ],
      ),
    );
  }
}
