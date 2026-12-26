import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _communeController = TextEditingController();
  bool _notificationsEnabled = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _communeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          children: [
            Center(
              child: Image.asset(
                'assets/logo_mvp.png',
                width: 92,
                height: 92,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Bienvenue sur My Vegetals Place',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: context.appPrimary,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Créez votre profil pour adapter les conseils à votre situation.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.appMuted, height: 1.4),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    key: const ValueKey('onboarding-name'),
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nom complet',
                      prefixIcon: Icon(LucideIcons.userRound),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Saisissez votre nom complet.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('onboarding-phone'),
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone',
                      hintText: '+243 …',
                      prefixIcon: Icon(LucideIcons.phone),
                    ),
                    validator: (value) {
                      final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
                      return digits.length < 7
                          ? 'Saisissez un numéro de téléphone valide.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('onboarding-commune'),
                    controller: _communeController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Commune / localité',
                      hintText: 'Ex. Limete, Nsele, Ngaliema…',
                      prefixIcon: Icon(LucideIcons.mapPin),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Indiquez votre commune ou localité.'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            AppCard(
              color: context.appSoftGreen,
              child: Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  key: const ValueKey('onboarding-notifications'),
                  contentPadding: EdgeInsets.zero,
                  value: _notificationsEnabled,
                  onChanged: (value) =>
                      setState(() => _notificationsEnabled = value),
                  title: const Text(
                    'Je souhaite recevoir les notifications',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'Les alertes push seront activées après la configuration du service.',
                    style: TextStyle(color: context.appMuted, fontSize: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Votre profil sera enregistré sur cet appareil. La connexion en ligne sera ajoutée plus tard.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.appMuted, fontSize: 12),
            ),
            if (provider.settingsPersistenceError != null) ...[
              const SizedBox(height: 12),
              Text(
                provider.settingsPersistenceError!,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.appDanger),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              key: const ValueKey('onboarding-submit'),
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.arrowRight),
              label: Text(
                _isSaving ? 'Enregistrement…' : 'Enregistrer et continuer',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<AgriProvider>();
    await provider.completeInitialSetup(
      user: UserModel(
        id: 'local_${DateTime.now().microsecondsSinceEpoch}',
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        commune: _communeController.text.trim(),
        preferredLanguage: 'Français',
      ),
      notificationsEnabled: _notificationsEnabled,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    final error = provider.settingsPersistenceError;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }
}
