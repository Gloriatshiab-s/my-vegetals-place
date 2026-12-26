import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/market_offer_model.dart';
import '../models/chat_message_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import 'marketplace_screen.dart';

class MarketplaceConversationsScreen extends StatelessWidget {
  const MarketplaceConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgriProvider>();
    final conversations = provider.marketplaceConversations;

    return Scaffold(
      appBar: AppBar(title: const Text('Toutes les conversations')),
      body: conversations.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.messagesSquare,
                      size: 48,
                      color: context.appMuted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aucune conversation pour le moment',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Vos discussions avec les vendeurs apparaîtront ici.',
                      style: TextStyle(color: context.appMuted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Scaffold(
                            appBar: AppBar(title: const Text('Marketplace')),
                            body: const MarketplaceScreen(),
                          ),
                        ),
                      ),
                      icon: const Icon(LucideIcons.shoppingBag),
                      label: const Text('Voir les offres'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: conversations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final offer = conversations[index];
                final messages = provider.marketplaceMessagesFor(offer.id);
                final latestMessage = messages.last;

                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: context.appSoftGreen,
                      child: Icon(
                        LucideIcons.messageCircle,
                        color: context.appPrimary,
                      ),
                    ),
                    title: Text(
                      offer.sellerName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${offer.cropName} · Vous : ${latestMessage.text}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      DateFormat('dd/MM HH:mm').format(latestMessage.createdAt),
                      style: TextStyle(
                        color: context.appMuted,
                        fontSize: 11,
                      ),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MarketplaceConversationScreen(
                          offer: offer,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class MarketplaceConversationScreen extends StatefulWidget {
  const MarketplaceConversationScreen({
    super.key,
    required this.offer,
  });

  final MarketOfferModel offer;

  @override
  State<MarketplaceConversationScreen> createState() =>
      _MarketplaceConversationScreenState();
}

class _MarketplaceConversationScreenState
    extends State<MarketplaceConversationScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    context.read<AgriProvider>().addMarketplaceMessage(widget.offer.id, text);
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages =
        context.watch<AgriProvider>().marketplaceMessagesFor(widget.offer.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.offer.sellerName),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: context.appSoftGreen,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              '${widget.offer.cropName} · ${widget.offer.quantity} · '
              '${widget.offer.location}',
              style: TextStyle(
                color: context.appPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Écrivez au vendeur pour démarrer la conversation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.appMuted),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) =>
                        _MarketplaceMessageBubble(message: messages[index]),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Votre message...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Envoyer',
                    onPressed: _sendMessage,
                    icon: const Icon(LucideIcons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketplaceMessageBubble extends StatelessWidget {
  const _MarketplaceMessageBubble({required this.message});

  final ChatMessageModel message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: message.isUser ? context.appPrimary : context.appCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: message.isUser ? context.appOnPrimary : context.appText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm').format(message.createdAt),
              style: TextStyle(
                color: message.isUser ? context.appOnPrimary : context.appMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
