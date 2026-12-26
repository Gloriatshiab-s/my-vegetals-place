import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/seasonal_crop_recommendation.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';

class StartCultivationSheet extends StatefulWidget {
  const StartCultivationSheet({super.key, required this.recommendation});

  final SeasonalCropRecommendation recommendation;

  static Future<void> show(
    BuildContext context,
    SeasonalCropRecommendation recommendation,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StartCultivationSheet(recommendation: recommendation),
    );
  }

  @override
  State<StartCultivationSheet> createState() => _StartCultivationSheetState();
}

class _StartCultivationSheetState extends State<StartCultivationSheet> {
  String? _parcelId;
  String? _deviceId;
  String? _advice;
  bool _adviceLoading = false;

  Future<void> _loadAdvice(AgriProvider provider, String parcelId) async {
    setState(() {
      _parcelId = parcelId;
      _advice = null;
      _adviceLoading = true;
    });

    final advice = await provider.fetchCultivationAdvice(
      parcelId,
      widget.recommendation.name,
    );

    if (!mounted) return;
    setState(() {
      _advice = advice;
      _adviceLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final parcels = provider.parcels;
    final devices = provider.availableDevices;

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
              'Cultiver ${widget.recommendation.name}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.recommendation.aiReason,
              style: TextStyle(color: context.appAi, fontSize: 12),
            ),
            const SizedBox(height: 18),
            const Text('1. Choisir une parcelle',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final parcel in parcels)
              Material(
                color: Colors.transparent,
                child: ListTile(
                  onTap: () => _loadAdvice(provider, parcel.id),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: _parcelId == parcel.id
                      ? context.appSoftGreen
                      : context.appCard,
                  leading: Icon(LucideIcons.mapPin, color: context.appPrimary),
                  title: Text(parcel.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${parcel.location} • mesures de sol non connectées en temps réel',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: _parcelId == parcel.id
                      ? Icon(LucideIcons.checkCircle2,
                          color: context.appPrimary)
                      : null,
                ),
              ),
            const SizedBox(height: 16),
            const Text('2. Associer un boîtier IoT',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final device in devices)
              Material(
                color: Colors.transparent,
                child: ListTile(
                  onTap: () => setState(() => _deviceId = device.id),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: _deviceId == device.id
                      ? context.appSoftGreen
                      : context.appCard,
                  leading: Icon(
                    device.isOnline ? LucideIcons.wifi : LucideIcons.wifiOff,
                    color: context.appPrimary,
                  ),
                  title: Text(device.alias,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    device.parcelId.isEmpty
                        ? 'Disponible • ${device.serialNumber}'
                        : 'Sur ${_safeParcelName(provider, device.parcelId)}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: _deviceId == device.id
                      ? Icon(LucideIcons.checkCircle2,
                          color: context.appPrimary)
                      : null,
                ),
              ),
            if (_adviceLoading) ...[
              const SizedBox(height: 16),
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
                    Text('Gemini analyse la parcelle…',
                        style: TextStyle(color: context.appAi)),
                  ],
                ),
              ),
            ] else if (_advice != null) ...[
              const SizedBox(height: 16),
              AppCard(
                color: context.appAiSurface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.bot,
                            color: context.appOnAiSurface, size: 18),
                        const SizedBox(width: 6),
                        Text('Conseils IA selon la parcelle',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: context.appOnAiSurface)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(_advice!,
                        style: const TextStyle(fontSize: 13, height: 1.5)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _parcelId != null && !_adviceLoading
                  ? () => _confirm(context)
                  : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Confirmer la plantation'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    await context.read<AgriProvider>().startCultivation(
          recommendation: widget.recommendation,
          parcelId: _parcelId!,
          cultivationAdvice:
              _advice ?? 'Conseils IA non disponibles pour cette plantation.',
          deviceId: _deviceId,
        );
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.recommendation.name} planté dans la parcelle sélectionnée !',
        ),
      ),
    );
  }
}

String _safeParcelName(AgriProvider provider, String parcelId) {
  try {
    return provider.parcelById(parcelId).name;
  } catch (_) {
    return 'parcelle inconnue';
  }
}
