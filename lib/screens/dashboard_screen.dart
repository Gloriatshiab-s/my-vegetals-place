import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/crop_health_status.dart';
import '../models/parcel_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/common_widgets.dart';
import 'marketplace_conversations_screen.dart';
import 'parcel_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.onNavigateToCrops,
  });

  final VoidCallback? onNavigateToCrops;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final userName = provider.user?.firstName ?? 'Gloria';

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: AppHeader(
              onConversationsTap: () => _openConversations(context),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour, $userName',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: context.appText,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Voici l’état de vos cultures aujourd’hui.',
                            style: TextStyle(
                                color: context.appMuted, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: context.appCard,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🌤️', style: TextStyle(fontSize: 18)),
                              const SizedBox(width: 4),
                              Text(
                                provider.weatherCelsius == null
                                    ? '--°C'
                                    : '${provider.weatherCelsius!.round()}°C',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  color: context.appText,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            provider.weatherLocation,
                            style: TextStyle(
                                color: context.appMuted, fontSize: 11),
                          ),
                          Text(
                            provider.kinshasaTimeLabel,
                            style: TextStyle(
                                color: context.appMuted, fontSize: 10),
                          ),
                          Text(
                            provider.weatherHumidityPercent == null
                                ? (provider.weatherError == null
                                    ? 'Météo en chargement'
                                    : 'Météo indisponible')
                                : 'Air ${provider.weatherHumidityPercent}%',
                            style: TextStyle(
                                color: context.appMuted, fontSize: 10),
                          ),
                          if (provider.weatherCelsius != null)
                            Text(
                              provider.rainYesterdayMillimeters == null
                                  ? 'Pluie hier indisponible'
                                  : 'Pluie hier ${provider.rainYesterdayMillimeters!.toStringAsFixed(1)} mm',
                              style: TextStyle(
                                color: context.appMuted,
                                fontSize: 10,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _GlobalStatusCard(provider: provider),
                const SizedBox(height: 22),
                SectionTitle(
                  title: 'Suivi de vos parcelles',
                  actionLabel:
                      provider.parcels.isEmpty ? null : 'Toutes les cultures',
                  onActionTap:
                      provider.parcels.isEmpty ? null : onNavigateToCrops,
                ),
                if (provider.parcels.isEmpty)
                  AppCard(
                    child: Text(
                      'Aucune parcelle n’est encore enregistrée.',
                      style: TextStyle(color: context.appMuted),
                    ),
                  )
                else
                  for (final parcel in provider.parcels)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ParcelSummaryCard(
                        parcel: parcel,
                        onTap: () => _openParcel(context, parcel.id),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openParcel(BuildContext context, String parcelId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ParcelDetailScreen(parcelId: parcelId),
      ),
    );
  }

  void _openConversations(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MarketplaceConversationsScreen(),
      ),
    );
  }
}

class _GlobalStatusCard extends StatelessWidget {
  const _GlobalStatusCard({required this.provider});

  final AgriProvider provider;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: context.appSoftGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'État de vos cultures',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: context.appPrimary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '${provider.totalParcels} '
            '${provider.totalParcels == 1 ? 'parcelle suivie' : 'parcelles suivies'}',
            style: TextStyle(color: context.appMuted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatusCountItem(
                  label: 'En bon état',
                  count: provider.optimalCount,
                  color: context.appPrimary,
                  background: context.appCard,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatusCountItem(
                  label: 'À suivre',
                  count: provider.warningCount,
                  color: context.appWarning,
                  background: context.appCard,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatusCountItem(
                  label: 'Critiques',
                  count: provider.dangerCount,
                  color: context.appDanger,
                  background: context.appCard,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCountItem extends StatelessWidget {
  const _StatusCountItem({
    required this.label,
    required this.count,
    required this.color,
    required this.background,
  });

  final String label;
  final int count;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: context.appMuted),
            ),
          ],
        ),
      );
}

class _ParcelSummaryCard extends StatelessWidget {
  const _ParcelSummaryCard({
    required this.parcel,
    required this.onTap,
  });

  final ParcelModel parcel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = parcel.crop.healthStatus;
    final color = switch (status) {
      CropHealthStatus.optimal => context.appPrimary,
      CropHealthStatus.warning => context.appWarning,
      CropHealthStatus.danger => context.appDanger,
    };

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(LucideIcons.sprout, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  parcel.crop.name,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 3),
                Text(
                  '${parcel.name} • ${parcel.location}',
                  style: TextStyle(
                    color: context.appMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status.label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            LucideIcons.chevronRight,
            color: context.appMuted,
            size: 18,
          ),
        ],
      ),
    );
  }
}
