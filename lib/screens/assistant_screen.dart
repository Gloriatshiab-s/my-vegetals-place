import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as image;
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _speech = SpeechToText();
  String? _pendingImageLabel;
  Uint8List? _pendingImageBytes;
  bool _isPickingImage = false;
  bool _isListening = false;
  bool _speechInitialized = false;

  static const _quickPrompts = [
    'Diagnostiquer tomate',
    'Quand arroser ?',
    'pH trop acide',
    'Maladie feuilles',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    unawaited(_speech.stop());
    super.dispose();
  }

  Future<void> _sendMessage([String? text]) async {
    final message = text ?? _controller.text;
    if (message.trim().isEmpty && _pendingImageBytes == null) return;

    final imageLabel = _pendingImageLabel;
    final imageBytes = _pendingImageBytes;
    _controller.clear();
    setState(() {
      _pendingImageLabel = null;
      _pendingImageBytes = null;
    });

    await context.read<AgriProvider>().addMessage(
          message,
          imageLabel: imageLabel,
          imageBytes: imageBytes,
        );

    _scrollToBottom();
  }

  void _showConversationPicker(
    BuildContext context,
    AgriProvider provider,
  ) {
    final conversations = provider.assistantConversations;
    final height = (conversations.length * 72.0 + 100)
        .clamp(220.0, MediaQuery.sizeOf(context).height * 0.75)
        .toDouble();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SizedBox(
        height: height,
        child: SafeArea(
          child: Column(
            children: [
              ListTile(
                title: const Text(
                  'Discussions IA',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                trailing: IconButton(
                  tooltip: 'Nouvelle discussion',
                  onPressed: () {
                    provider.startNewAssistantConversation();
                    Navigator.pop(sheetContext);
                  },
                  icon: const Icon(LucideIcons.plus),
                ),
              ),
              Expanded(
                child: conversations.isEmpty
                    ? Center(
                        child: Text(
                          'Aucune discussion enregistrée.',
                          style: TextStyle(color: context.appMuted),
                        ),
                      )
                    : ListView.separated(
                        itemCount: conversations.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final conversation = conversations[index];
                          return ListTile(
                            leading: const Icon(LucideIcons.messageCircle),
                            title: Text(
                              conversation.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              conversation.messages.isEmpty
                                  ? 'Aucun message'
                                  : conversation.messages.last.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            selected: conversation.id ==
                                provider.activeAssistantConversation?.id,
                            onTap: () {
                              provider.selectAssistantConversation(
                                conversation.id,
                              );
                              Navigator.pop(sheetContext);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _attachPhoto() async {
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

    setState(() => _isPickingImage = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return;
      final decoded = image.decodeImage(await picked.readAsBytes());
      if (decoded == null) {
        throw const FormatException(
            'Le fichier sélectionné n’est pas une image lisible.');
      }
      const maxDimension = 1024;
      final scale = math.min(
        1.0,
        maxDimension / math.max(decoded.width, decoded.height),
      );
      final resized = image.copyResize(
        decoded,
        width: (decoded.width * scale).round(),
        height: (decoded.height * scale).round(),
      );
      if (!mounted) return;
      setState(() {
        _pendingImageLabel = picked.name;
        _pendingImageBytes =
            Uint8List.fromList(image.encodeJpg(resized, quality: 78));
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import de la photo impossible : $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final existingText = _controller.text.trim();
    try {
      if (!_speechInitialized) {
        final available = await _speech.initialize(
          onStatus: (status) {
            if (!mounted) return;
            setState(() => _isListening = status == 'listening');
          },
          onError: (error) {
            if (!mounted) return;
            setState(() => _isListening = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'Reconnaissance vocale indisponible : ${error.errorMsg}'),
              ),
            );
          },
        );
        if (!available) {
          throw StateError(
              'Aucun service de reconnaissance vocale disponible.');
        }
        _speechInitialized = true;
      }
      // speech_to_text 7.0 exposes these options directly on listen().
      await _speech.listen(
        // ignore: deprecated_member_use
        localeId: 'fr_FR',
        // ignore: deprecated_member_use
        listenFor: const Duration(seconds: 45),
        onResult: (result) {
          final recognizedWords = result.recognizedWords;
          final text = existingText.isEmpty
              ? recognizedWords
              : '$existingText $recognizedWords';
          _controller.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(
              offset: text.length,
            ),
          );
        },
      );
      if (mounted) setState(() => _isListening = true);
    } catch (error) {
      if (mounted) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Micro indisponible : $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final messages = provider.messages;
    final isLoading = provider.isAssistantLoading;
    final weatherSummary = provider.weatherCelsius == null
        ? provider.weatherError == null
            ? 'Météo de Kinshasa en chargement…'
            : 'Météo de Kinshasa indisponible'
        : '${provider.weatherCelsius!.toStringAsFixed(1)} °C · '
            'air ${provider.weatherHumidityPercent}% · '
            'pluie hier ${provider.rainYesterdayMillimeters?.toStringAsFixed(1) ?? 'indisponible'} mm · '
            'maj ${provider.weatherObservationTimeLabel ?? '--:--'}'
            '${provider.weatherError == null ? '' : ' · actualisation en erreur'}';

    return Scaffold(
      appBar: AppBar(title: const Text('Assistant IA')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: context.appAi,
                  radius: 24,
                  child: Icon(LucideIcons.bot, color: context.appOnAi),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.activeAssistantConversation?.title ??
                            'Nouvelle discussion',
                        style: TextStyle(
                          color: context.appText,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Kinshasa • ${provider.currentSeasonLabel} • '
                        '${provider.kinshasaTimeLabel}',
                        style: TextStyle(
                          color: context.appMuted,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        weatherSummary,
                        style: TextStyle(
                          color: context.appMuted,
                          fontSize: 10,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Discussions',
                  onPressed: isLoading
                      ? null
                      : () => _showConversationPicker(context, provider),
                  icon: const Icon(LucideIcons.messagesSquare),
                ),
                IconButton.filled(
                  tooltip: 'Nouvelle discussion',
                  onPressed:
                      isLoading ? null : provider.startNewAssistantConversation,
                  icon: const Icon(LucideIcons.plus),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: _quickPrompts
                  .map(
                    (prompt) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(prompt),
                        backgroundColor: context.appAiSurface,
                        side: BorderSide.none,
                        labelStyle: TextStyle(
                          color: context.appAi,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onPressed:
                            isLoading ? null : () => _sendMessage(prompt),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Posez votre question pour démarrer cette discussion. '
                        'Chaque discussion garde son propre historique.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.appMuted),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    itemCount: messages.length + (isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (isLoading && index == messages.length) {
                        return const _TypingIndicator();
                      }
                      final message = messages[index];
                      return _ChatBubble(
                        text: message.text,
                        isUser: message.isUser,
                        imageLabel: message.imageLabel,
                        imageBytes: message.imageBytes,
                      );
                    },
                  ),
          ),
          if (_pendingImageLabel != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: context.appSoftGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_pendingImageBytes != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.memory(
                              _pendingImageBytes!,
                              width: 36,
                              height: 36,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Icon(LucideIcons.image,
                              size: 14, color: context.appPrimary),
                        const SizedBox(width: 4),
                        Text(_pendingImageLabel!,
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Retirer la photo',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => setState(() {
                            _pendingImageLabel = null;
                            _pendingImageBytes = null;
                          }),
                          icon: const Icon(LucideIcons.x, size: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            decoration: BoxDecoration(
              color: context.appCard,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton.filledTonal(
                  tooltip: 'Joindre une photo',
                  onPressed: isLoading || _isPickingImage ? null : _attachPhoto,
                  style: IconButton.styleFrom(
                    backgroundColor: context.appSoftGreen,
                    foregroundColor: context.appPrimary,
                  ),
                  icon: _isPickingImage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.camera),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  tooltip:
                      _isListening ? 'Arrêter la dictée' : 'Dicter un message',
                  onPressed: isLoading ? null : _toggleVoiceInput,
                  style: IconButton.styleFrom(
                    backgroundColor:
                        _isListening ? context.appAi : context.appAiSurface,
                    foregroundColor:
                        _isListening ? context.appOnAi : context.appAi,
                  ),
                  icon:
                      Icon(_isListening ? LucideIcons.micOff : LucideIcons.mic),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !isLoading,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: isLoading
                          ? 'Gemini réfléchit…'
                          : 'Écrire un message...',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: isLoading ? null : () => _sendMessage(),
                  icon: isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.appOnPrimary,
                          ),
                        )
                      : const Icon(LucideIcons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: context.appAiSurface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: context.appAi),
            ),
            const SizedBox(width: 10),
            Text(
              'Gemini analyse…',
              style: TextStyle(color: context.appOnAiSurface, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.text,
    required this.isUser,
    this.imageLabel,
    this.imageBytes,
  });

  final String text;
  final bool isUser;
  final String? imageLabel;
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? context.appPrimary : context.appAiBubble,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageLabel != null) ...[
              if (imageBytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    imageBytes!,
                    width: 220,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.image,
                          color: context.appOnAiBubble, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        imageLabel!,
                        style: TextStyle(
                            color: context.appOnAiBubble, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],
            Text(
              text,
              style: TextStyle(
                color: isUser ? context.appOnPrimary : context.appOnAiBubble,
                height: 1.4,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
