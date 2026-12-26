import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/agronomy_guide_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/common_widgets.dart';
import 'garden_journal_screen.dart';

class AdviceScreen extends StatelessWidget {
  const AdviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final parcels = provider.parcels;
    final guides = provider.guides;

    return Scaffold(
      appBar: AppBar(title: const Text('Conseils Agronomiques')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            'Suivez l’entretien de votre jardin et consultez les guides.',
            style: TextStyle(color: context.appMuted),
          ),
          const SizedBox(height: 22),
          const SectionTitle(title: 'Mon jardin'),
          if (parcels.isEmpty)
            AppCard(
              child: Text(
                'Aucune culture plantée pour le moment.',
                style: TextStyle(color: context.appMuted),
              ),
            )
          else
            for (final parcel in parcels)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GardenJournalScreen(parcelId: parcel.id),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: context.appSoftGreen,
                        radius: 26,
                        child: Text(
                          parcel.crop.name[0],
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: context.appPrimary,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${parcel.crop.name} • ${parcel.name}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${provider.journalForParcel(parcel.id).tasks.where((t) => !t.isCompleted).length} tâche(s) en attente',
                              style: TextStyle(
                                color: context.appMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(LucideIcons.chevronRight, color: context.appMuted),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 22),
          const SectionTitle(title: 'Guides saisonniers'),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Guides adaptés à ${provider.currentSeasonLabel} à Kinshasa. '
              'Touchez une fiche pour voir les étapes pratiques.',
              style: TextStyle(
                color: context.appMuted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
          for (final guide in guides)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GuideCard(guide: guide),
            ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});

  final AgronomyGuideModel guide;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => _showGuideDetails(context, guide),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: context.appSoftGreen,
            child: Icon(LucideIcons.bookOpen, color: context.appPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guide.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${guide.seasonLabel} • ${guide.category} • '
                  '${guide.readTimeMinutes} min',
                  style: TextStyle(
                    color: context.appPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  guide.summary,
                  style: TextStyle(
                    color: context.appMuted,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, color: context.appMuted, size: 18),
        ],
      ),
    );
  }
}

Future<void> _showGuideDetails(
  BuildContext context,
  AgronomyGuideModel guide,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(guide.title),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              guide.seasonLabel,
              style: TextStyle(
                color: context.appPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(guide.summary),
            const SizedBox(height: 16),
            const Text(
              'À faire',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            for (final detail in guide.details)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(detail)),
                  ],
                ),
              ),
          ],
        ),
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
