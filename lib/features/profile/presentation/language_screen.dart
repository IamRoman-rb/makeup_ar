import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';
import 'package:ar_makeup_app/main.dart'; // Necesario para acceder a ARMakeupApp.setLocale
import 'package:ar_makeup_app/l10n/app_localizations.dart'; // <-- 1. Importación del traductor

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtenemos el idioma actual para saber cuál botón resaltar
    final currentLocaleCode = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context)!; // <-- 2. Instancia del traductor

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.selectLanguageTitle, // <-- Traducido
          style: GoogleFonts.playfairDisplay(color: context.colors.ink, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              l10n.selectLanguageDesc, // <-- Traducido
              style: GoogleFonts.inter(color: context.colors.muted, fontSize: 16),
            ),
            const SizedBox(height: 30),

            // Opción: INGLÉS (Se deja en inglés intencionalmente)
            _buildLanguageOption(
              context,
              title: 'English',
              localeCode: 'en',
              flag: '🇺🇸',
              isSelected: currentLocaleCode == 'en',
            ),

            const SizedBox(height: 15),

            // Opción: ESPAÑOL (Se deja en español intencionalmente)
            _buildLanguageOption(
              context,
              title: 'Español',
              localeCode: 'es',
              flag: '🇪🇸',
              isSelected: currentLocaleCode == 'es',
            ),

            const SizedBox(height: 15),

            // Opción: PORTUGUÉS
            _buildLanguageOption(
              context,
              title: 'Português',
              localeCode: 'pt',
              flag: '🇧🇷', // O puedes usar 🇵🇹
              isSelected: currentLocaleCode == 'pt',
            ),

            const SizedBox(height: 15),

            // Opción: FRANCÉS
            _buildLanguageOption(
              context,
              title: 'Français',
              localeCode: 'fr',
              flag: '🇫🇷',
              isSelected: currentLocaleCode == 'fr',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, {required String title, required String localeCode, required String flag, required bool isSelected}) {
    return InkWell(
      onTap: () {
        // ¡Aquí ocurre la magia! Cambiamos el idioma global de la app
        ARMakeupApp.setLocale(context, Locale(localeCode));
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? context.colors.gold : Colors.transparent, // Borde dorado si está seleccionado
            width: 2,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
          ],
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 15),
            Text(
              title,
              style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: context.colors.ink
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_circle, color: context.colors.gold), // Check dorado
          ],
        ),
      ),
    );
  }
}