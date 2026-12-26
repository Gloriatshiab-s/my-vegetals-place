import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/crop_category.dart';
import '../models/seasonal_crop_recommendation.dart';
import '../theme/app_theme_colors.dart';

class ProposeCropSheet extends StatefulWidget {
  const ProposeCropSheet({super.key, this.initialName = ''});

  final String initialName;

  static Future<SeasonalCropRecommendation?> show(
    BuildContext context, {
    String initialName = '',
  }) {
    return showModalBottomSheet<SeasonalCropRecommendation>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ProposeCropSheet(initialName: initialName),
    );
  }

  @override
  State<ProposeCropSheet> createState() => _ProposeCropSheetState();
}

class _ProposeCropSheetState extends State<ProposeCropSheet> {
  late final TextEditingController _nameController;
  final _varietyController = TextEditingController();
  CropCategory _category = CropCategory.legumes;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _varietyController.dispose();
    super.dispose();
  }

  void _continue() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    Navigator.pop(
      context,
      SeasonalCropRecommendation(
        id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        category: _category,
        variety: _varietyController.text.trim().isEmpty
            ? 'Variété à préciser'
            : _varietyController.text.trim(),
        seasonLabel: 'À évaluer selon la météo',
        suitableMonths: const [],
        summary: 'Culture proposée par vous.',
        aiReason:
            'L’IA évaluera la saison et la météo actuelles et proposera des '
            'précautions. Une période non idéale ne bloque pas la plantation.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Proposer une culture',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choisissez la culture que vous souhaitez tenter. L’IA tiendra '
              'compte de la saison et de la météo, même si les conditions ne '
              'sont pas idéales.',
              style: TextStyle(color: context.appMuted, height: 1.4),
            ),
            const SizedBox(height: 18),
            TextField(
              key: const ValueKey('proposed-crop-name'),
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Nom de la culture',
                hintText: 'Ex. : amarante',
                prefixIcon: Icon(LucideIcons.sprout),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<CropCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: [
                for (final category in CropCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(category.label),
                  ),
              ],
              onChanged: (category) {
                if (category != null) {
                  setState(() => _category = category);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _varietyController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Variété (facultatif)',
                hintText: 'Ex. : locale',
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _continue,
              icon: const Icon(LucideIcons.arrowRight),
              label: const Text('Continuer vers les conseils IA'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
