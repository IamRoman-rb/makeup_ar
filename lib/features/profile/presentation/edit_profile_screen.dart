import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/dni.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_info.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart'; // <-- 1. Importación del traductor
import 'package:ar_makeup_app/features/profile/presentation/profile_labels.dart';
import 'package:ar_makeup_app/shared/data/picked_files.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();

  DateTime? _selectedDate;

  /// El DNI completo a la vista (después de confirmar con el bloqueo).
  bool _dniVisible = false;
  bool _isLoading = true;
  bool _isSaving = false;

  File? _imageFile;

  /// Se tocó "Quitar foto": al guardar el perfil queda sin foto y el archivo
  /// se borra.
  bool _removePhoto = false;

  /// Foto guardada (ruta local); null sin foto.
  String? _currentPhotoPath;
  final ImagePicker _picker = ImagePicker();

  String _selectedSkinType = 'Combined';
  String _selectedSkinTone = 'Light';
  Set<String> _selectedPreferences = {};

  // Los valores internos se mantienen en inglés para no romper tu base de datos
  final List<String> skinTypes = ['Combined', 'Oily', 'Dry', 'Sensitive'];
  final List<Map<String, dynamic>> skinTones = [
    {'name': 'Light', 'color': const Color(0xFFFCE5D8)},
    {'name': 'Medium', 'color': const Color(0xFFD29E7D)},
    {'name': 'Tan', 'color': const Color(0xFFA06540)},
    {'name': 'Deep', 'color': const Color(0xFF4A2F1D)},
  ];
  final List<String> preferences = ['Natural', 'Glamour', 'Minimalist', 'Bold', 'Skincare Focus'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    // La copia del selector se borra al salir (guardada o no): mientras la
    // pantalla está abierta, un reintento de guardado la sigue necesitando.
    final picked = _imageFile;
    if (picked != null) unawaited(discardPickedFile(picked.path));
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await AppServices.auth.restoreSession();
      if (user == null || !mounted) return;
      final profile = user.profile;
      setState(() {
        _nameController.text = profile.name;
        _currentPhotoPath = profile.photoPath;
        _selectedDate = profile.birthDate;
        _selectedSkinType = profile.skinType;
        _selectedSkinTone = profile.skinTone;
        _selectedPreferences = profile.preferences.toSet();
      });
    } catch (e) {
      debugPrint('Error cargando el perfil (${e.runtimeType})');
    } finally {
      // Un error de la base no deja el spinner para siempre.
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    // Se achica de entrada; al guardarla se vuelve a codificar sin metadatos
    // (ProfilePhotoStore.save).
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _removePhoto = false;
      });
    }
  }

  void _clearPhoto() => setState(() {
        _imageFile = null;
        _removePhoto = true;
      });

  bool get _hasPhoto {
    if (_imageFile != null) return true;
    final saved = _currentPhotoPath;
    return !_removePhoto && saved != null && saved.isNotEmpty;
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: context.colors.ink)), child: child!);
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _updateProfile() async {
    setState(() => _isSaving = true);
    final l10n = AppLocalizations.of(context)!; // Traductor para los mensajes de éxito/error

    final imageFile = _imageFile;
    try {
      final user = AppServices.auth.currentUser;
      if (user != null) {
        final previousPhoto = _currentPhotoPath;
        var photoPath = _removePhoto ? null : previousPhoto;
        if (imageFile != null) {
          photoPath = await AppServices.photos.save(user.id, imageFile.path);
        }
        final birthDate = _selectedDate;

        final failure = await AppServices.auth.updateProfile(UserProfile(
          name: _nameController.text.trim(),
          // Se calcula de la fecha: no se pide dos veces el mismo dato.
          age: birthDate == null ? 0 : AgePolicy.ageAt(birthDate, DateTime.now()),
          birthDate: birthDate,
          skinType: _selectedSkinType,
          skinTone: _selectedSkinTone,
          preferences: _selectedPreferences.toList(),
          photoPath: photoPath,
        ));
        if (failure != null) throw StateError(failure.name);
        // La foto anterior ya no la usa nadie.
        if (photoPath != previousPhoto) await AppServices.photos.delete(previousPhoto);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileUpdated, style: GoogleFonts.inter())));
          Navigator.pop(context);
        }
      }
    } catch (e) {
      // Sin el detalle en pantalla: puede traer rutas internas.
      debugPrint('Perfil sin guardar (${e.runtimeType})');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorSaving, style: GoogleFonts.inter()), backgroundColor: context.colors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(backgroundColor: context.colors.background, body: Center(child: CircularProgressIndicator(color: context.colors.gold)));

    final l10n = AppLocalizations.of(context)!; // <-- 2. Instancia del traductor para la vista

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editProfile, style: GoogleFonts.playfairDisplay(color: context.colors.ink, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // WIDGET FOTO DE PERFIL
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
                        child: _avatarImage() == null ? Icon(Icons.person, size: 50, color: context.colors.surface) : null,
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
            if (_hasPhoto)
              Center(
                child: TextButton.icon(
                  onPressed: _clearPhoto,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.removePhoto),
                  style: TextButton.styleFrom(foregroundColor: context.colors.danger),
                ),
              ),
            Center(
              child: Text(l10n.profilePhotoNotice, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 12, color: context.colors.muted)),
            ),
            const SizedBox(height: 22),

            // CAMPOS DE TEXTO TRADUCIDOS
            _buildTextField(l10n.fullName, 'Jane Doe', _nameController),
            const SizedBox(height: 15),
            _buildDniRow(l10n),
            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.dob, // Fecha de Nacimiento traducida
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
            const SizedBox(height: 30),

            Text(l10n.skinType, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10, runSpacing: 10,
              children: skinTypes.map((type) {
                final isSelected = _selectedSkinType == type;
                return ChoiceChip(
                  label: Text(skinTypeLabel(l10n, type), style: GoogleFonts.inter(color: isSelected ? context.colors.ink : context.colors.muted, fontSize: 12)),
                  selected: isSelected,
                  onSelected: (selected) => setState(() => _selectedSkinType = type),
                  backgroundColor: Colors.transparent, selectedColor: context.colors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? context.colors.ink : context.colors.divider)),
                );
              }).toList(),
            ),
            const SizedBox(height: 25),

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
                      Container(width: 50, height: 50, decoration: BoxDecoration(color: tone['color'], shape: BoxShape.circle, border: Border.all(color: isSelected ? context.colors.ink : Colors.transparent, width: 2))),
                      const SizedBox(height: 8),
                      Text(skinToneLabel(l10n, tone['name'] as String), style: GoogleFonts.inter(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 25),

            Text(l10n.personalTastes, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10, runSpacing: 10,
              children: preferences.map((pref) {
                final isSelected = _selectedPreferences.contains(pref);
                return FilterChip(
                  label: Text(preferenceLabel(l10n, pref), style: GoogleFonts.inter(color: isSelected ? context.colors.ink : context.colors.muted, fontSize: 12)),
                  selected: isSelected,
                  onSelected: (selected) { setState(() { selected ? _selectedPreferences.add(pref) : _selectedPreferences.remove(pref); }); },
                  backgroundColor: Colors.transparent, selectedColor: context.colors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? context.colors.ink : context.colors.divider)),
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateProfile,
                style: ElevatedButton.styleFrom(backgroundColor: context.colors.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                child: _isSaving
                    ? CircularProgressIndicator(color: context.colors.onInk)
                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Flexible(child: Text(l10n.updateProfile, textAlign: TextAlign.center, style: GoogleFonts.inter(color: context.colors.onInk, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 10),
                  Icon(Icons.check, color: context.colors.onInk, size: 20)
                ]),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// La foto elegida recién, si no la guardada; null sin ninguna.
  /// Decodificada al tamaño del círculo (no a la resolución de la foto).
  ImageProvider? _avatarImage() {
    final picked = _imageFile;
    if (picked != null) return ResizeImage(FileImage(picked), width: _avatarDecodePx);
    final saved = _currentPhotoPath;
    if (_removePhoto || saved == null || saved.isEmpty) return null;
    return ResizeImage(FileImage(File(saved)), width: _avatarDecodePx);
  }

  static const int _avatarDecodePx = 300;

  /// DNI: no se edita. Enmascarado; "Mostrar" lo pide con el bloqueo del
  /// teléfono y se vuelve a ocultar al salir de la pantalla.
  Widget _buildDniRow(AppLocalizations l10n) {
    final raw = AppServices.auth.currentUser?.profile.dni;
    final dni = raw == null ? null : Dni.tryParse(raw);
    if (dni == null) return const SizedBox.shrink();
    return InputDecorator(
      key: const ValueKey('profile-dni'),
      decoration: InputDecoration(
        labelText: l10n.dniLabel,
        labelStyle: GoogleFonts.inter(color: context.colors.muted, fontSize: 12),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
        suffixIcon: IconButton(
          tooltip: _dniVisible ? l10n.dniHide : l10n.dniShow,
          icon: Icon(_dniVisible ? Icons.visibility_off : Icons.visibility, color: context.colors.muted),
          onPressed: () => _toggleDni(l10n),
        ),
      ),
      child: Text(_dniVisible ? dni.formatted : dni.masked, style: GoogleFonts.inter(color: context.colors.ink)),
    );
  }

  Future<void> _toggleDni(AppLocalizations l10n) async {
    if (_dniVisible) {
      setState(() => _dniVisible = false);
      return;
    }
    final ok = await AppServices.appLock.confirmSensitive(l10n.dniShow);
    if (ok && mounted) setState(() => _dniVisible = true);
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label, labelStyle: GoogleFonts.inter(color: context.colors.muted, fontSize: 12),
        hintText: hint, hintStyle: GoogleFonts.inter(color: context.colors.divider),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.ink)),
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
    );
  }
}