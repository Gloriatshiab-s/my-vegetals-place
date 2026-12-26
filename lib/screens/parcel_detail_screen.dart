import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/measurement_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/common_widgets.dart';
import '../widgets/sell_harvest_sheet.dart';
import 'garden_journal_screen.dart';

class ParcelDetailScreen extends StatefulWidget {
  const ParcelDetailScreen({super.key, required this.parcelId});

  final String parcelId;

  @override
  State<ParcelDetailScreen> createState() => _ParcelDetailScreenState();
}

class _ParcelDetailScreenState extends State<ParcelDetailScreen> {
  int _chartMetricIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgriProvider>().loadParcelDiagnostic(widget.parcelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final parcel = provider.parcelById(widget.parcelId);
    final device = provider.deviceForParcel(widget.parcelId);
    final diagnostic = provider.diagnosticForParcel(widget.parcelId);
    final diagnosticLoading = provider.isDiagnosticLoading(widget.parcelId);

    final humidityHistory =
        parcel.measurements.map((m) => m.humidityPercent).toList();
    final tempHistory =
        parcel.measurements.map((m) => m.temperatureCelsius).toList();
    final phHistory = parcel.measurements.map((m) => m.soilPH).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(parcel.name),
        actions: [
          if (device != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Icon(
                    device.isOnline ? LucideIcons.wifi : LucideIcons.wifiOff,
                    size: 18,
                    color: device.isOnline
                        ? context.appPrimary
                        : context.appDanger,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${device.batteryPercent}%',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parcel.crop.name,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${parcel.location} • ${parcel.crop.variety}',
                      style: TextStyle(color: context.appMuted),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: parcel.crop.healthStatus),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 175,
            child: Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Humidité',
                    value: '${parcel.humidityPercent.round()}%',
                    caption:
                        parcel.humidityPercent >= 50 ? 'Optimal' : 'Faible',
                    color: Colors.blue,
                    icon: LucideIcons.droplets,
                    sparklineValues: humidityHistory,
                    backgroundColor: AppColors.blueSoft,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MetricCard(
                    title: 'Température',
                    value: '${parcel.temperatureCelsius.toStringAsFixed(1)}°C',
                    caption: 'Sol vivant',
                    color: Colors.deepOrange,
                    icon: LucideIcons.thermometer,
                    sparklineValues: tempHistory,
                    backgroundColor: AppColors.orangeSoft,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MetricCard(
                    title: 'pH',
                    value: parcel.soilPH.toStringAsFixed(1),
                    caption: 'Diagnostic IA',
                    color: context.appAi,
                    icon: LucideIcons.flaskConical,
                    sparklineValues: phHistory,
                    backgroundColor: context.appAiSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Historique des mesures'),
          AppCard(
            child: Column(
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Humidité')),
                    ButtonSegment(value: 1, label: Text('Temp.')),
                    ButtonSegment(value: 2, label: Text('pH')),
                  ],
                  selected: {_chartMetricIndex},
                  onSelectionChanged: (value) {
                    setState(() => _chartMetricIndex = value.first);
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: _MetricsChart(
                    measurements: parcel.measurements,
                    metricIndex: _chartMetricIndex,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Services pour cette culture'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: context.appSoftGreen,
                    child: Icon(LucideIcons.bookOpen,
                        color: context.appPrimary, size: 20),
                  ),
                  title: const Text(
                    'Ouvrir le journal',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Tâches, photos et notes de la culture'),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GardenJournalScreen(parcelId: parcel.id),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 72),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: context.appAiSurface,
                    child: Icon(LucideIcons.shoppingBag,
                        color: context.appOnAiSurface, size: 20),
                  ),
                  title: const Text(
                    'Vendre cette récolte',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Créer une offre sur le marché'),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () => SellHarvestSheet.show(
                    context,
                    preselectedParcelId: parcel.id,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppCard(
            color: context.appAiSurface,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: context.appAi,
                  child:
                      Icon(LucideIcons.bot, color: context.appOnAi, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recommandation IA',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: context.appOnAiSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (diagnosticLoading)
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: context.appAi,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Analyse des données de la parcelle…',
                              style: TextStyle(
                                color: context.appMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          diagnostic ?? 'En attente du diagnostic…',
                          style: TextStyle(
                            color: context.appOnAiSurface,
                            height: 1.4,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsChart extends StatelessWidget {
  const _MetricsChart({
    required this.measurements,
    required this.metricIndex,
  });

  final List<MeasurementModel> measurements;
  final int metricIndex;

  @override
  Widget build(BuildContext context) {
    final values = measurements.map<double>((m) {
      return switch (metricIndex) {
        0 => m.humidityPercent,
        1 => m.temperatureCelsius,
        _ => m.soilPH,
      };
    }).toList();

    final color = switch (metricIndex) {
      0 => Colors.blue,
      1 => Colors.deepOrange,
      _ => context.appAi,
    };

    final minY = values.reduce((a, b) => a < b ? a : b) - 3;
    final maxY = values.reduce((a, b) => a > b ? a : b) + 3;

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: context.appBorder,
            strokeWidth: 1,
          ),
        ),
        titlesData: const FlTitlesData(
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < values.length; i++)
                FlSpot(i.toDouble(), values[i]),
            ],
            isCurved: true,
            color: color,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 4,
                color: color,
                strokeWidth: 2,
                strokeColor: Theme.of(context).colorScheme.surface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}
