import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/crop_category.dart';
import '../models/crop_health_status.dart';
import '../models/seasonal_crop_recommendation.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/common_widgets.dart';
import '../widgets/propose_crop_sheet.dart';
import '../widgets/sell_harvest_sheet.dart';
import '../widgets/start_cultivation_sheet.dart';
import 'parcel_detail_screen.dart';

class CropsScreen extends StatefulWidget {
  const CropsScreen({super.key});

  @override
  State<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends State<CropsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final myCultures = provider.searchMyCultures(_query);
    final recommendations = provider.seasonalRecommendations(query: _query);

    return Scaffold(
      appBar: AppBar(title: const Text('Cultures')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            'Gérez vos parcelles et découvrez quoi planter.',
            style: TextStyle(color: context.appMuted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(LucideIcons.search),
                    hintText: 'Rechercher une plante, parcelle, catégorie…',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                tooltip: 'Proposer une culture',
                onPressed: _proposeCrop,
                icon: const Icon(LucideIcons.plus),
                style: IconButton.styleFrom(
                  fixedSize: const Size(52, 52),
                  shape: const CircleBorder(),
                  foregroundColor: context.appPrimary,
                  backgroundColor: context.appSoftGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionTitle(title: 'Mes cultures'),
          if (myCultures.isEmpty)
            AppCard(
              child: Text(
                'Aucune culture trouvée.',
                style: TextStyle(color: context.appMuted),
              ),
            )
          else
            for (final parcel in myCultures)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ParcelDetailScreen(parcelId: parcel.id),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              _CropAvatar(status: parcel.crop.healthStatus),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${parcel.crop.name} • ${parcel.name}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${parcel.location} • ${parcel.surfaceSquareMeters.round()} m²',
                                      style: TextStyle(
                                        color: context.appMuted,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        StatusBadge(
                                            status: parcel.crop.healthStatus),
                                        const SizedBox(width: 8),
                                        if (provider
                                                .deviceForParcel(parcel.id) !=
                                            null)
                                          Icon(LucideIcons.wifi,
                                              size: 14,
                                              color: context.appPrimary),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(LucideIcons.chevronRight,
                                  color: context.appMuted),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 20),
                      FilledButton.tonalIcon(
                        onPressed: () => SellHarvestSheet.show(
                          context,
                          preselectedParcelId: parcel.id,
                        ),
                        icon: const Icon(LucideIcons.shoppingBag, size: 18),
                        label: const Text('Envoyer au marché'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 40),
                          backgroundColor: context.appSoftGreen,
                          foregroundColor: context.appPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'À planter cette saison',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: context.appPrimary,
                      ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: context.appAiSurface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.bot, size: 12, color: context.appAi),
                    const SizedBox(width: 4),
                    Text(
                      provider.currentSeasonLabel,
                      style: TextStyle(
                        color: context.appAi,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Suggestions courantes à Kinshasa, filtrées selon le mois. '
            'Le drainage, le sol et les semences disponibles peuvent changer le choix.',
            style:
                TextStyle(color: context.appMuted, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 8),
          if (recommendations.isEmpty)
            AppCard(
              child: Text(
                'Aucune suggestion saisonnière pour cette recherche. Vous pouvez '
                'quand même proposer cette culture pour recevoir des conseils IA.',
                style: TextStyle(color: context.appMuted),
              ),
            )
          else
            for (final entry in recommendations.entries) ...[
              _CategoryHeader(category: entry.key),
              for (final rec in entry.value)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RecommendationCard(recommendation: rec),
                ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }

  Future<void> _proposeCrop() async {
    final recommendation = await ProposeCropSheet.show(
      context,
      initialName: _query,
    );
    if (!mounted || recommendation == null) return;
    await StartCultivationSheet.show(context, recommendation);
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.category});

  final CropCategory category;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        category.label,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: context.appPrimary,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.recommendation});

  final SeasonalCropRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: context.appCard,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: context.appSoftGreen,
            child: Text(
              recommendation.name[0],
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: context.appPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recommendation.name,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  '${recommendation.variety} • ${recommendation.seasonLabel}',
                  style: TextStyle(color: context.appMuted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  recommendation.summary,
                  style: const TextStyle(fontSize: 12, height: 1.3),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () =>
                StartCultivationSheet.show(context, recommendation),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
            child: const Text('Planter'),
          ),
        ],
      ),
    );
  }
}

class _CropAvatar extends StatelessWidget {
  const _CropAvatar({required this.status});

  final CropHealthStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      CropHealthStatus.optimal => context.appSoftGreen,
      CropHealthStatus.warning => context.appAlertSurface,
      CropHealthStatus.danger => context.appDanger.withValues(alpha: 0.12),
    };

    return CircleAvatar(
      radius: 28,
      backgroundColor: color,
      child: Icon(LucideIcons.sprout, color: context.appPrimary, size: 28),
    );
  }
}
