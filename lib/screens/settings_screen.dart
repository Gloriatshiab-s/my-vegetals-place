import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _communeController;
  bool _isGettingLocation = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AgriProvider>().user!;
    _nameController = TextEditingController(text: user.fullName);
    _phoneController = TextEditingController(text: user.phone);
    _emailController = TextEditingController(text: user.email);
    _communeController = TextEditingController(text: user.commune);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _communeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final user = provider.user!;
    final locationSummary = user.latitude == null
        ? 'Aucune position GPS partagée.'
        : 'Position GPS partagée • ${user.locationLabel}';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Informations personnelles',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Ces informations restent associées à votre compte sur cet appareil.',
            style: TextStyle(color: context.appMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nom complet'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Téléphone'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email (optionnel)'),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('profile-address'),
            controller: _communeController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Adresse / commune',
              hintText: 'Ex. Limete, Nsele, Ngaliema…',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Saisissez votre commune ou adresse; les coordonnées GPS ne sont pas affichées.',
            style: TextStyle(color: context.appMuted, fontSize: 12),
          ),
          const SizedBox(height: 20),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.mapPin, color: context.appPrimary),
                    const SizedBox(width: 8),
                    const Text(
                      'Localisation',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  locationSummary,
                  style: TextStyle(color: context.appMuted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isGettingLocation ? null : _shareLocation,
                  icon: _isGettingLocation
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.locateFixed),
                  label: Text(
                    _isGettingLocation
                        ? 'Localisation en cours…'
                        : user.latitude == null
                            ? 'Partager ma position'
                            : 'Actualiser ma position',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),
                if (user.latitude != null)
                  TextButton.icon(
                    onPressed: _clearLocation,
                    icon: const Icon(LucideIcons.mapPinOff, size: 18),
                    label: const Text('Retirer le partage GPS'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (provider.settingsPersistenceError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                provider.settingsPersistenceError!,
                style: TextStyle(color: context.appDanger),
              ),
            ),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
            child:
                Text(_isSaving ? 'Enregistrement…' : 'Enregistrer le profil'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareLocation() async {
    final provider = context.read<AgriProvider>();
    setState(() => _isGettingLocation = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError(
            'Activez la localisation de votre appareil puis réessayez.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw StateError('Autorisez l’accès à la position pour la partager.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw StateError(
          'L’accès est bloqué dans les réglages de l’appareil. '
          'Autorisez la localisation pour My Vegetals Place.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final user = provider.user!;
      provider.updateUser(
        user.copyWith(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Votre position a été enregistrée.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Partage de position impossible : $error')),
      );
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  void _clearLocation() {
    final provider = context.read<AgriProvider>();
    provider.updateUser(provider.user!.copyWith(clearLocation: true));
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le nom complet est obligatoire.')),
      );
      return;
    }
    setState(() => _isSaving = true);
    final provider = context.read<AgriProvider>();
    provider.updateUser(
      provider.user!.copyWith(
        fullName: name,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        commune: _communeController.text.trim(),
      ),
    );
    await provider.persistAccountSettings();
    if (!mounted) return;
    setState(() => _isSaving = false);
    final error = provider.settingsPersistenceError;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil enregistré.')),
    );
    Navigator.pop(context);
  }
}
