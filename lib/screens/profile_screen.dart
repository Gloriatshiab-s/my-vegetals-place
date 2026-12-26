import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/common_widgets.dart';
import 'settings_detail_screens.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final user = provider.user;
    final userName = user?.fullName ?? 'Gloria Mbala';
    final phone = user?.phone.trim() ?? '';
    final address = user?.locationLabel ?? 'Adresse à renseigner';

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: context.appPrimary,
                  child: Icon(LucideIcons.user,
                      color: context.appOnPrimary, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        phone.isNotEmpty ? phone : 'Téléphone à renseigner',
                        style: TextStyle(
                          color: context.appMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        address,
                        style: TextStyle(
                          color: context.appMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _showPairingDialog(context, provider),
            icon: const Icon(LucideIcons.scanLine),
            label: const Text('Scanner / Associer un boîtier'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle(title: 'Mes Boîtiers IoT'),
          const SizedBox(height: 12),
          for (final device in provider.devices)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: device.isOnline
                          ? context.appSoftGreen
                          : context.appDanger.withValues(alpha: 0.12),
                      child: Icon(
                        device.isOnline
                            ? LucideIcons.wifi
                            : LucideIcons.wifiOff,
                        color: device.isOnline
                            ? context.appPrimary
                            : context.appDanger,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            device.alias,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${device.serialNumber} • Batterie ${device.batteryPercent}%',
                            style: TextStyle(
                              color: context.appMuted,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            device.parcelId.isEmpty
                                ? 'Non assigné — assignez via Cultures'
                                : _parcelName(provider, device.parcelId),
                            style: TextStyle(
                              color: context.appPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _renameDevice(
                          context, provider, device.id, device.alias),
                      icon: const Icon(LucideIcons.pencil, size: 20),
                      tooltip: 'Renommer le boîtier',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
          const SectionTitle(title: 'Préférences'),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              children: [
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    minLeadingWidth: 28,
                    leading:
                        Icon(LucideIcons.languages, color: context.appPrimary),
                    title: const Text('Langue'),
                    trailing: const Text(
                      'Français',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 12, endIndent: 12),
                _settingsTile(
                  icon: LucideIcons.userRound,
                  title: 'Profil',
                  onTap: () => _openSettings(const SettingsScreen()),
                ),
                const Divider(height: 1, indent: 12, endIndent: 12),
                _settingsTile(
                  icon: LucideIcons.bell,
                  title: 'Notification',
                  onTap: () =>
                      _openSettings(const NotificationSettingsScreen()),
                ),
                const Divider(height: 1, indent: 12, endIndent: 12),
                _settingsTile(
                  icon: LucideIcons.palette,
                  title: 'Thème',
                  onTap: () => _openSettings(const ThemeSettingsScreen()),
                ),
                const Divider(height: 1, indent: 12, endIndent: 12),
                _settingsTile(
                  icon: LucideIcons.ticket,
                  title: 'Abonnement',
                  onTap: () =>
                      _openSettings(const SubscriptionSettingsScreen()),
                ),
                const Divider(height: 1, indent: 12, endIndent: 12),
                _settingsTile(
                  icon: LucideIcons.creditCard,
                  title: 'Paiement',
                  onTap: () => _openSettings(const PaymentSettingsScreen()),
                ),
              ],
            ),
          ),
          if (provider.settingsPersistenceError != null) ...[
            const SizedBox(height: 12),
            Text(
              provider.settingsPersistenceError!,
              style: TextStyle(color: context.appDanger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 24),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                leading: Icon(LucideIcons.logOut, color: context.appDanger),
                title: Text(
                  'Déconnexion',
                  style: TextStyle(
                    color: context.appDanger,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: const Text('Gestion de session non configurée'),
                onTap: _showLogoutNotice,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        minLeadingWidth: 28,
        leading: Icon(icon, color: context.appPrimary),
        title: Text(title),
        trailing: const Icon(LucideIcons.chevronRight, size: 20),
        onTap: onTap,
      ),
    );
  }

  void _openSettings(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _showLogoutNotice() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion indisponible'),
        content: const Text(
          'La connexion et la gestion des sessions ne sont pas encore '
          'configurées dans cette version.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  String _parcelName(AgriProvider provider, String parcelId) {
    try {
      return provider.parcelById(parcelId).name;
    } catch (_) {
      return 'Parcelle non assignée';
    }
  }

  void _showPairingDialog(BuildContext context, AgriProvider provider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PairingDialog(onComplete: provider.pairDevice),
    );
  }

  void _renameDevice(
    BuildContext context,
    AgriProvider provider,
    String deviceId,
    String currentAlias,
  ) {
    final controller = TextEditingController(text: currentAlias);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Alias du boîtier'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Ex: Boîtier tomates'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              provider.renameDevice(deviceId, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}

class _PairingDialog extends StatefulWidget {
  const _PairingDialog({required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<_PairingDialog> createState() => _PairingDialogState();
}

class _PairingDialogState extends State<_PairingDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _paired = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _paired = true);
      _controller.stop();
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_paired ? 'Boîtier associé !' : 'Recherche du boîtier...'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              return Transform.scale(
                scale: _paired ? 1.0 : 1.0 + _controller.value * 0.15,
                child: Icon(
                  _paired ? LucideIcons.checkCircle2 : LucideIcons.scanLine,
                  size: 64,
                  color: _paired ? context.appPrimary : context.appAi,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            _paired
                ? 'Votre boîtier est maintenant lié à votre compte.'
                : 'Recherche d’un boîtier à proximité.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        if (_paired)
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Terminer'),
          ),
      ],
    );
  }
}
