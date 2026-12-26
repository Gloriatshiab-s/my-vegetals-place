import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final settings = provider.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Choisissez les alertes que vous souhaitez recevoir.',
            style: TextStyle(color: context.appMuted),
          ),
          const SizedBox(height: 18),
          _NotificationGroup(
            title: 'Suivi de mes cultures',
            children: [
              _notificationSwitch(
                title: 'Alertes de niveau critique',
                value: settings.notifyAlerts,
                onChanged: (value) => provider.updateSettings(
                  settings.copyWith(notifyAlerts: value),
                ),
              ),
              _notificationSwitch(
                title: 'Tâches du journal de culture',
                value: settings.notifyTasks,
                onChanged: (value) => provider.updateSettings(
                  settings.copyWith(notifyTasks: value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _NotificationGroup(
            title: 'Activités et météo',
            children: [
              _notificationSwitch(
                title: 'Météo de Kinshasa',
                value: settings.notifyWeather,
                onChanged: (value) => provider.updateSettings(
                  settings.copyWith(notifyWeather: value),
                ),
              ),
              _notificationSwitch(
                title: 'Offres du marché',
                value: settings.notifyMarket,
                onChanged: (value) => provider.updateSettings(
                  settings.copyWith(notifyMarket: value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Les préférences sont enregistrées sur cet appareil. '
            'Les notifications push ne sont pas encore activées.',
            style:
                TextStyle(color: context.appMuted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _notificationSwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: value,
      title: Text(title),
      onChanged: onChanged,
    );
  }
}

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final selectedMode = switch (provider.settings.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Thème')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mode d’affichage',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: RadioGroup<ThemeMode>(
              groupValue: selectedMode,
              onChanged: (mode) {
                if (mode == null) return;
                provider.updateSettings(
                  provider.settings.copyWith(themeMode: _themeModeName(mode)),
                );
              },
              child: Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: _themeChoice(
                      context,
                      ThemeMode.light,
                      'Clair',
                      'Thème clair, adapté au jour',
                      LucideIcons.sun,
                    ),
                  ),
                  const Divider(height: 1),
                  Material(
                    color: Colors.transparent,
                    child: _themeChoice(
                      context,
                      ThemeMode.dark,
                      'Sombre',
                      'Confort visuel la nuit',
                      LucideIcons.moon,
                    ),
                  ),
                  const Divider(height: 1),
                  Material(
                    color: Colors.transparent,
                    child: _themeChoice(
                      context,
                      ThemeMode.system,
                      'Automatique',
                      'Suit les réglages de votre appareil',
                      LucideIcons.contrast,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeChoice(
    BuildContext context,
    ThemeMode value,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return RadioListTile<ThemeMode>(
      value: value,
      secondary: Icon(icon, color: context.appPrimary),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }

  String _themeModeName(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
}

class SubscriptionSettingsScreen extends StatelessWidget {
  const SubscriptionSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Abonnement')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Formule actuelle',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    _StatusBadge(label: 'Active'),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'My Vegetals Place',
                  style: TextStyle(
                    color: context.appPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Accès gratuit · Aucun paiement actif',
                  style: TextStyle(color: context.appMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Les offres à venir',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          const _PlanCard(
            title: 'Conseils à la demande',
            detail: 'Conseils agronomiques personnalisés',
          ),
          const SizedBox(height: 12),
          const _PlanCard(
            title: 'Suivi renforcé',
            detail: 'Accompagnement régulier de vos cultures',
          ),
          const SizedBox(height: 12),
          const _PlanCard(
            title: 'Offre coopérative',
            detail: 'Outils pour plusieurs parcelles et producteurs',
          ),
          const SizedBox(height: 16),
          Text(
            'Les tarifs, le renouvellement et le paiement seront disponibles '
            'lorsque le service d’abonnement sera activé.',
            style:
                TextStyle(color: context.appMuted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class PaymentSettingsScreen extends StatefulWidget {
  const PaymentSettingsScreen({super.key});

  @override
  State<PaymentSettingsScreen> createState() => _PaymentSettingsScreenState();
}

class _PaymentSettingsScreenState extends State<PaymentSettingsScreen> {
  late final TextEditingController _numberController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(
      text: context.read<AgriProvider>().settings.mobileMoneyNumber,
    );
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AgriProvider>().settings;
    final hasSavedNumber = settings.mobileMoneyNumber.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Paiement')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (hasSavedNumber) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Moyen de paiement enregistré',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(LucideIcons.smartphone, color: context.appPrimary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              settings.mobileMoneyProvider,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              settings.mobileMoneyNumber,
                              style: TextStyle(color: context.appMuted),
                            ),
                          ],
                        ),
                      ),
                      const _StatusBadge(label: 'Principal'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasSavedNumber
                      ? 'Modifier le moyen de paiement'
                      : 'Ajouter un moyen de paiement',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: settings.mobileMoneyProvider,
                  decoration: const InputDecoration(
                    labelText: 'Opérateur Mobile Money',
                    prefixIcon: Icon(LucideIcons.smartphone),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'M-Pesa', child: Text('M-Pesa')),
                    DropdownMenuItem(
                        value: 'Orange Money', child: Text('Orange Money')),
                    DropdownMenuItem(
                        value: 'Airtel Money', child: Text('Airtel Money')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      context.read<AgriProvider>().updateSettings(
                            context
                                .read<AgriProvider>()
                                .settings
                                .copyWith(mobileMoneyProvider: value),
                          );
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _numberController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Numéro Mobile Money',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: Text(_isSaving ? 'Enregistrement…' : 'Enregistrer'),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Les informations restent sur cet appareil. Aucun débit '
                  'ni paiement réel n’est encore possible.',
                  style: TextStyle(
                      color: context.appMuted, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Historique des transactions',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  'Aucun paiement enregistré.',
                  style: TextStyle(color: context.appMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final number = _numberController.text.trim();
    if (number.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez un numéro Mobile Money.')),
      );
      return;
    }
    final provider = context.read<AgriProvider>();
    setState(() => _isSaving = true);
    provider.updateSettings(
      provider.settings.copyWith(mobileMoneyNumber: number),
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
      const SnackBar(
          content: Text('Moyen de paiement enregistré sur cet appareil.')),
    );
  }
}

class _NotificationGroup extends StatelessWidget {
  const _NotificationGroup({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          for (final child in children)
            Material(color: Colors.transparent, child: child),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Icon(LucideIcons.sparkles, color: context.appPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(detail, style: TextStyle(color: context.appMuted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const _StatusBadge(label: 'Bientôt'),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appSoftGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: TextStyle(
            color: context.appPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
