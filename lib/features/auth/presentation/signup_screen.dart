import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/age_guard/domain/age_guard.dart';
import 'package:ar_makeup_app/features/age_guard/presentation/age_scan_screen.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/presentation/auth_messages.dart';
import 'package:ar_makeup_app/features/catalog/presentation/catalog_screen.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_document.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_info.dart';
import 'package:ar_makeup_app/features/legal/presentation/legal_document_screen.dart';
import 'package:ar_makeup_app/shared/data/picked_files.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart'; // <-- 1. Importación del traductor
import 'package:ar_makeup_app/features/profile/presentation/profile_labels.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    this.legalInfo = const LegalInfo.fromEnvironment(),
    this.clock = DateTime.now,
    this.ageScan = AgeScanScreen.run,
  });

  /// Edad mínima y datos de los textos legales (por `--dart-define`).
  final LegalInfo legalInfo;
  final DateTime Function() clock;

  /// Control de edad por cámara (docs/ar_engine/AGE_GUARD.md §4), después de
  /// la fecha y los términos. null = la persona canceló. Inyectable para tests.
  final Future<AgeVerificationOutcome?> Function(BuildContext context) ageScan;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  DateTime? _selectedDate;
  bool _obscurePassword = true;
  bool _isLoading = false;

  /// Aceptó la política de privacidad y los términos (obligatorio).
  bool _acceptedLegal = false;

  // Variables para la foto de perfil
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  String _selectedSkinType = 'Combined';
  String _selectedSkinTone = 'Light';
  final Set<String> _selectedPreferences = {};

  // Valores internos que se guardan en la base (no se traducen: se traducen al mostrarlos)
  final List<String> skinTypes = ['Combined', 'Oily', 'Dry', 'Sensitive'];
  final List<Map<String, dynamic>> skinTones = [
    {'name': 'Light', 'color': const Color(0xFFFCE5D8)},
    {'name': 'Medium', 'color': const Color(0xFFD29E7D)},
    {'name': 'Tan', 'color': const Color(0xFFA06540)},
    {'name': 'Deep', 'color': const Color(0xFF4A2F1D)},
  ];
  final List<String> preferences = ['Natural', 'Glamour', 'Minimalist', 'Bold', 'Skincare Focus'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    // Foto elegida y nunca guardada (se fue sin registrarse): fuera de la caché.
    final picked = _imageFile;
    if (picked != null) unawaited(discardPickedFile(picked.path));
    super.dispose();
  }

  Future<void> _pickImage() async {
    // Se achica de entrada; al guardarla se vuelve a codificar sin metadatos
    // (ProfilePhotoStore.save).
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: context.colors.ink)),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _register() async {
    final l10n = AppLocalizations.of(context)!; // Instancia del traductor para los errores

    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.fillRequiredFields)));
      return;
    }
    if (!_acceptedLegal) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.signupMustAccept)));
      return;
    }
    final now = widget.clock();
    final minimumAge = widget.legalInfo.minimumAge;
    if (AgePolicy.check(birthDate: _selectedDate, now: now, minimumAge: minimumAge) == AgeCheck.underMinimum) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.signupUnderMinimumAge(minimumAge))));
      return;
    }
    final birthDate = _selectedDate;

    // Escaneo de edad: sin el modelo devuelve unavailable sin mostrar nada y
    // rige la fecha. No se guarda la imagen ni el resultado.
    final ageOutcome = await widget.ageScan(context);
    if (!mounted) return;
    switch (ageOutcome) {
      case AgeVerificationOutcome.adult:
      case AgeVerificationOutcome.unavailable:
        break;
      case AgeVerificationOutcome.possibleMinor:
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.ageScanTitle),
            content: Text(l10n.ageScanMinor, key: const ValueKey('age-scan-minor')),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.ageBlockedBack))],
          ),
        );
        return;
      case null:
      case AgeVerificationOutcome.pending:
      case AgeVerificationOutcome.timedOut:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.ageScanDeclined)));
        return;
    }

    setState(() => _isLoading = true);
    try {
      final auth = AppServices.auth;
      final profile = UserProfile(
        name: _nameController.text.trim(),
        birthDate: birthDate,
        // Se calcula de la fecha: no se pide dos veces el mismo dato.
        age: birthDate == null ? 0 : AgePolicy.ageAt(birthDate, now),
        skinType: _selectedSkinType,
        skinTone: _selectedSkinTone,
        preferences: _selectedPreferences.toList(),
      );
      final failure = await auth.signUp(
        email: _emailController.text,
        password: _passwordController.text.trim(),
        profile: profile,
      );
      if (failure != null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authFailureText(l10n, failure))));
        return;
      }
      final user = auth.currentUser;
      if (user == null) return;
      unawaited(AppServices.afterSignIn(user.id));

      // La foto se copia a la carpeta de la app. Si falla, la cuenta queda
      // creada igual sin foto, y se avisa.
      var photoFailed = false;
      final imageFile = _imageFile;
      if (imageFile != null) {
        try {
          final path = await AppServices.photos.save(user.id, imageFile.path);
          await auth.updateProfile(profile.copyWith(photoPath: path));
        } catch (e) {
          debugPrint('Foto de perfil no guardada (${e.runtimeType})');
          photoFailed = true;
        } finally {
          await discardPickedFile(imageFile.path);
        }
      }

      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const CatalogScreen()), (route) => false);
        if (photoFailed) messenger.showSnackBar(SnackBar(content: Text(l10n.signupPhotoFailed)));
      }
    } catch (e) {
      // Error inesperado de la base. Sin el detalle en pantalla: puede traer
      // rutas internas o datos de la cuenta.
      debugPrint('Registro falló (${e.runtimeType})');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.registrationError)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // <-- 2. Instancia del traductor para la vista

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Text(l10n.createProfile, style: GoogleFonts.playfairDisplay(fontSize: 28, fontWeight: FontWeight.bold, color: context.colors.ink)),
                  const SizedBox(height: 10),
                  Text(l10n.joinSubtitle, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 14, color: context.colors.muted)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // WIDGET DE FOTO DE PERFIL
            Center(
              child: Semantics(
                button: true,
                label: l10n.profilePhotoA11y,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: context.colors.divider,
                        backgroundImage: _avatarImage(),
                        child: _imageFile == null ? Icon(Icons.person, size: 50, color: context.colors.surface) : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: context.colors.gold, shape: BoxShape.circle, border: Border.all(color: context.colors.background, width: 2)),
                          child: Icon(Icons.camera_alt, color: context.colors.onGold, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(l10n.profilePhotoNotice, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 12, color: context.colors.muted)),
            ),
            const SizedBox(height: 22),

            _buildTextField(l10n.fullName, 'Jane Doe', _nameController),
            const SizedBox(height: 15),
            _buildTextField(l10n.email, 'jane@example.com', _emailController),
            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.dob,
                        labelStyle: GoogleFonts.inter(color: context.colors.muted, fontSize: 12),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(child: Text(_selectedDate == null ? 'mm/dd/yyyy' : DateFormat('MM/dd/yyyy').format(_selectedDate!), style: GoogleFonts.inter(color: _selectedDate == null ? context.colors.muted : context.colors.ink))),
                          Icon(Icons.calendar_today, size: 16, color: context.colors.muted),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: l10n.password,
                labelStyle: GoogleFonts.inter(color: context.colors.muted, fontSize: 12),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.ink)),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: context.colors.muted, size: 20),
                  tooltip: _obscurePassword ? l10n.showPassword : l10n.hidePassword,
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Tipo de Piel
            Text(l10n.skinType, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: skinTypes.map((type) {
                final isSelected = _selectedSkinType == type;
                return ChoiceChip(
                  label: Text(skinTypeLabel(l10n, type), style: GoogleFonts.inter(color: isSelected ? context.colors.ink : context.colors.muted, fontSize: 12)),
                  selected: isSelected,
                  onSelected: (selected) => setState(() => _selectedSkinType = type),
                  backgroundColor: Colors.transparent,
                  selectedColor: context.colors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? context.colors.ink : context.colors.divider)),
                );
              }).toList(),
            ),
            const SizedBox(height: 25),

            // Tono de Piel
            Text(l10n.skinTone, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.muted)),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: skinTones.map((tone) {
                final isSelected = _selectedSkinTone == tone['name'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedSkinTone = tone['name']),
                  child: Column(
                    children: [
                      Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(color: tone['color'], shape: BoxShape.circle, border: Border.all(color: isSelected ? context.colors.ink : Colors.transparent, width: 2)),
                      ),
                      const SizedBox(height: 8),
                      Text(skinToneLabel(l10n, tone['name'] as String), style: GoogleFonts.inter(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 25),

            // Gustos Personales
            Text(l10n.personalTastes, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: preferences.map((pref) {
                final isSelected = _selectedPreferences.contains(pref);
                return FilterChip(
                  label: Text(preferenceLabel(l10n, pref), style: GoogleFonts.inter(color: isSelected ? context.colors.ink : context.colors.muted, fontSize: 12)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      selected ? _selectedPreferences.add(pref) : _selectedPreferences.remove(pref);
                    });
                  },
                  backgroundColor: Colors.transparent,
                  selectedColor: context.colors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? context.colors.ink : context.colors.divider)),
                );
              }).toList(),
            ),
            const SizedBox(height: 30),

            Text(l10n.signupLocalNotice, style: GoogleFonts.inter(fontSize: 12, color: context.colors.muted, height: 1.4)),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const ValueKey('accept-legal'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: context.colors.ink,
              value: _acceptedLegal,
              onChanged: (value) => setState(() => _acceptedLegal = value ?? false),
              title: Text(l10n.signupAcceptLegal, style: GoogleFonts.inter(fontSize: 13, color: context.colors.ink)),
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => _openLegal(LegalDocumentKind.privacy),
                  child: Text(l10n.privacyPolicy),
                ),
                TextButton(
                  onPressed: () => _openLegal(LegalDocumentKind.terms),
                  child: Text(l10n.termsOfService),
                ),
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: _isLoading
                    ? CircularProgressIndicator(color: context.colors.onInk)
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.createAccount, style: GoogleFonts.inter(color: context.colors.onInk, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    Icon(Icons.arrow_forward, color: context.colors.onInk, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  /// Decodificada al tamaño del círculo, no a la de la foto.
  ImageProvider? _avatarImage() {
    final picked = _imageFile;
    return picked == null ? null : ResizeImage(FileImage(picked), width: 300);
  }

  void _openLegal(LegalDocumentKind kind) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => LegalDocumentScreen(kind: kind, info: widget.legalInfo)),
      );

  Widget _buildTextField(String label, String hint, TextEditingController controller, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: context.colors.muted, fontSize: 12),
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: context.colors.divider),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.ink)),
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
    );
  }
}