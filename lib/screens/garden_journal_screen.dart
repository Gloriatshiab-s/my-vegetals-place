import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image/image.dart' as image;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/common_widgets.dart';

class GardenJournalScreen extends StatefulWidget {
  const GardenJournalScreen({super.key, required this.parcelId});

  final String parcelId;

  @override
  State<GardenJournalScreen> createState() => _GardenJournalScreenState();
}

class _GardenJournalScreenState extends State<GardenJournalScreen> {
  late final TextEditingController _notesController;
  bool _notesDirty = false;
  bool _isSavingNotes = false;
  bool _isPickingPhoto = false;
  String? _pendingNoteId;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AgriProvider>();
    _notesController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(provider.ensureDailyJournalTasks(widget.parcelId));
      unawaited(provider.refreshJournalRecommendations(widget.parcelId));
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final parcel = provider.parcelById(widget.parcelId);
    final journal = provider.journalForParcel(widget.parcelId);
    final isLoadingTasks =
        provider.journalTaskLoading[widget.parcelId] ?? false;
    final taskError = provider.journalTaskErrors[widget.parcelId];

    return Scaffold(
      appBar: AppBar(
        title: Text('${parcel.crop.name} • ${parcel.name}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Expanded(child: SectionTitle(title: 'Tâches du jour')),
              IconButton(
                tooltip: 'Actualiser les tâches',
                onPressed: isLoadingTasks
                    ? null
                    : () => provider.ensureDailyJournalTasks(
                          widget.parcelId,
                          force: true,
                        ),
                icon: isLoadingTasks
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(LucideIcons.refreshCw),
              ),
            ],
          ),
          if (journal.tasksGeneratedOn != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Conseils IA du ${journal.tasksGeneratedOn!.day.toString().padLeft(2, '0')}/'
                '${journal.tasksGeneratedOn!.month.toString().padLeft(2, '0')} '
                'pour ${parcel.crop.name}',
                style: TextStyle(color: context.appMuted, fontSize: 12),
              ),
            ),
          if (taskError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                color: context.appAlertSurface,
                child: Text(
                  'Impossible de charger les tâches IA. '
                  'Vérifiez la connexion et réessayez.\n$taskError',
                  style: TextStyle(color: context.appText, fontSize: 12),
                ),
              ),
            ),
          AppCard(
            child: Column(
              children: [
                if (isLoadingTasks && journal.tasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('L’IA prépare les tâches du jour…'),
                      ],
                    ),
                  )
                else if (journal.tasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Aucune tâche disponible. Touchez actualiser pour réessayer.',
                      style: TextStyle(color: context.appMuted),
                    ),
                  ),
                for (final task in journal.tasks)
                  CheckboxListTile(
                    value: task.isCompleted,
                    onChanged: (_) =>
                        provider.toggleJournalTask(widget.parcelId, task.id),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      task.dueLabel,
                      style: const TextStyle(fontSize: 12),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: context.appPrimary,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Recommandations'),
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
                    Text(
                      'Conseils IA',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: context.appOnAiSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final rec in journal.recommendations)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• ',
                            style: TextStyle(color: context.appOnAiSurface)),
                        Expanded(
                          child:
                              Text(rec, style: const TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Photos'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var index = 0; index < journal.photoLabels.length; index++)
                _PhotoChip(
                  label: journal.photoLabels[index],
                  photoData: index < journal.photoData.length
                      ? journal.photoData[index]
                      : null,
                  onTap: index < journal.photoData.length
                      ? () => _showPhoto(journal.photoData[index])
                      : null,
                ),
              _AddPhotoButton(
                isLoading: _isPickingPhoto,
                onTap: _isPickingPhoto ? null : _choosePhotoSource,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Notes de cette culture'),
          if (journal.notes.isEmpty)
            AppCard(
              child: Text(
                'Aucune note enregistrée pour cette culture.',
                style: TextStyle(color: context.appMuted),
              ),
            ),
          for (final note in journal.notes.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.createdAt.millisecondsSinceEpoch == 0
                          ? 'Note existante'
                          : DateFormat("dd/MM/yyyy 'à' HH:mm")
                              .format(note.createdAt.toLocal()),
                      style: TextStyle(
                        color: context.appMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(note.text),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          const SectionTitle(title: 'Ajouter une note'),
          TextField(
            key: const ValueKey('garden-journal-note-input'),
            controller: _notesController,
            maxLines: 5,
            onChanged: (_) => setState(() => _notesDirty = true),
            decoration: const InputDecoration(
              hintText: 'Écrivez vos observations, traitements, récoltes…',
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: !_notesDirty || _isSavingNotes ? null : _saveNotes,
              icon: _isSavingNotes
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.appOnPrimary,
                      ),
                    )
                  : const Icon(LucideIcons.save, size: 18),
              label: Text(_isSavingNotes ? 'Enregistrement…' : 'Enregistrer'),
            ),
          ),
          if (provider.journalPersistenceError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                provider.journalPersistenceError!,
                style: TextStyle(color: context.appDanger, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _saveNotes() async {
    final text = _notesController.text.trim();
    if (text.isEmpty) return;

    _pendingNoteId ??= DateTime.now().microsecondsSinceEpoch.toString();
    setState(() => _isSavingNotes = true);
    final provider = context.read<AgriProvider>();
    await provider.saveJournalNote(
      widget.parcelId,
      noteId: _pendingNoteId!,
      text: text,
    );
    if (!mounted) return;
    final error = provider.journalPersistenceError;
    setState(() {
      _isSavingNotes = false;
      if (error == null) {
        _notesController.clear();
        _pendingNoteId = null;
        _notesDirty = false;
      } else {
        _notesDirty = true;
      }
    });
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note enregistrée dans cette culture.')),
    );
  }

  Future<void> _choosePhotoSource() async {
    final provider = context.read<AgriProvider>();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.images),
              title: const Text('Choisir dans la galerie'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(LucideIcons.camera),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() => _isPickingPhoto = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return;
      final original = image.decodeImage(await picked.readAsBytes());
      if (original == null) {
        throw const FormatException(
            'Le fichier sélectionné n’est pas une image lisible.');
      }
      const maxDimension = 512;
      final scale = math.min(
        1.0,
        maxDimension / math.max(original.width, original.height),
      );
      final thumbnail = image.copyResize(
        original,
        width: (original.width * scale).round(),
        height: (original.height * scale).round(),
      );
      final encoded = base64Encode(image.encodeJpg(thumbnail, quality: 65));
      await provider.addJournalPhoto(
        widget.parcelId,
        picked.name,
        encoded,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import de la photo impossible : $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  void _showPhoto(String photoData) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: InteractiveViewer(
            child: Image.memory(base64Decode(photoData)),
          ),
        ),
      ),
    );
  }
}

class _PhotoChip extends StatelessWidget {
  const _PhotoChip({
    required this.label,
    required this.photoData,
    this.onTap,
  });

  final String label;
  final String? photoData;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 90,
        height: 90,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.appSoftGreen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: photoData == null
            ? Icon(LucideIcons.image, color: context.appPrimary)
            : Image.memory(
                base64Decode(photoData!),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  LucideIcons.image,
                  color: context.appDanger,
                ),
              ),
      ),
    );
  }
}

class _AddPhotoButton extends StatelessWidget {
  const _AddPhotoButton({required this.onTap, required this.isLoading});

  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          border: Border.all(color: context.appBorder, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(LucideIcons.camera, color: context.appMuted),
            const SizedBox(height: 4),
            Text('Ajouter',
                style: TextStyle(fontSize: 10, color: context.appMuted)),
          ],
        ),
      ),
    );
  }
}
