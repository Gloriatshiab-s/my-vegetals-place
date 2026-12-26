import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/parcel_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';

class SellHarvestSheet extends StatefulWidget {
  const SellHarvestSheet({
    super.key,
    this.preselectedParcelId,
  });

  final String? preselectedParcelId;

  static Future<void> show(
    BuildContext context, {
    String? preselectedParcelId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          SellHarvestSheet(preselectedParcelId: preselectedParcelId),
    );
  }

  @override
  State<SellHarvestSheet> createState() => _SellHarvestSheetState();
}

class _SellHarvestSheetState extends State<SellHarvestSheet> {
  String? _parcelId;
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  String? _aiPreview;
  bool _previewLoading = false;
  bool _publishLoading = false;

  @override
  void initState() {
    super.initState();
    _parcelId = widget.preselectedParcelId;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _loadPreview() async {
    if (_parcelId == null) return;
    setState(() {
      _previewLoading = true;
      _aiPreview = null;
    });

    final text =
        await context.read<AgriProvider>().fetchMarketDescription(_parcelId!);

    if (!mounted) return;
    setState(() {
      _aiPreview = text;
      _previewLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final parcels = provider.parcels;
    final selected = _parcelId != null ? provider.parcelById(_parcelId!) : null;
    final journal =
        _parcelId != null ? provider.journalForParcel(_parcelId!) : null;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Envoyer au marché',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Gemini synthétisera l’entretien de votre culture en description.',
              style: TextStyle(color: context.appMuted, fontSize: 13),
            ),
            const SizedBox(height: 18),
            if (widget.preselectedParcelId == null) ...[
              const Text('Sélectionner une culture',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final parcel in parcels)
                Material(
                  color: Colors.transparent,
                  child: _ParcelOption(
                    parcel: parcel,
                    selected: _parcelId == parcel.id,
                    onTap: () => setState(() {
                      _parcelId = parcel.id;
                      _aiPreview = null;
                    }),
                  ),
                ),
              const SizedBox(height: 16),
            ] else if (selected != null) ...[
              Text(
                '${selected.crop.name} • ${selected.name}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              key: const ValueKey('sale-quantity'),
              controller: _quantityController,
              keyboardType: TextInputType.text,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Quantité',
                hintText: 'Ex: 25 kg',
                prefixIcon: Icon(LucideIcons.scale),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('sale-price'),
              controller: _priceController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Prix total (CDF)',
                hintText: 'Ex: 18500',
                prefixIcon: Icon(LucideIcons.banknote),
              ),
            ),
            if (journal != null && journal.photoLabels.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                '${journal.photoLabels.length} photo(s) du journal seront jointes',
                style: TextStyle(color: context.appPrimary, fontSize: 12),
              ),
            ],
            if (_previewLoading) ...[
              const SizedBox(height: 14),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.appAi,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('Gemini rédige la description…',
                        style: TextStyle(color: context.appAi)),
                  ],
                ),
              ),
            ] else if (_aiPreview != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.appAiSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.bot,
                            color: context.appOnAiSurface, size: 18),
                        const SizedBox(width: 6),
                        Text('Description Gemini',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: context.appOnAiSurface)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _aiPreview!,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: context.appOnAiSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _parcelId == null || _previewLoading
                        ? null
                        : _loadPreview,
                    child: const Text('Prévisualiser IA'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _parcelId != null && !_publishLoading
                        ? () => _publish(context)
                        : null,
                    child: _publishLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.appOnPrimary,
                            ),
                          )
                        : const Text('Confirmer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _publish(BuildContext context) async {
    final quantity = _quantityController.text.trim();
    final price = int.tryParse(_priceController.text.trim());
    if (quantity.isEmpty || price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Indiquez une quantité et un prix valide.'),
        ),
      );
      return;
    }

    setState(() => _publishLoading = true);
    final provider = context.read<AgriProvider>();
    await provider.publishToMarket(
      parcelId: _parcelId!,
      quantity: quantity,
      priceCdf: price,
    );
    if (!context.mounted) return;
    setState(() => _publishLoading = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Offre publiée sur le marché !')),
    );
  }
}

class _ParcelOption extends StatelessWidget {
  const _ParcelOption({
    required this.parcel,
    required this.selected,
    required this.onTap,
  });

  final ParcelModel parcel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: selected ? context.appSoftGreen : context.appCard,
        leading: Icon(
          LucideIcons.sprout,
          color: selected ? context.appPrimary : context.appMuted,
        ),
        title: Text('${parcel.crop.name} • ${parcel.name}',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: selected
            ? Icon(LucideIcons.checkCircle2, color: context.appPrimary)
            : null,
      ),
    );
  }
}
