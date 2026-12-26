import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/market_offer_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';
import '../widgets/app_card.dart';
import '../widgets/common_widgets.dart';
import '../widgets/edit_market_offer_sheet.dart';
import '../widgets/sell_harvest_sheet.dart';
import 'marketplace_conversations_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offers = context.watch<AgriProvider>().searchOffers(_query);

    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace Directe')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            'Offres locales C2C à Kinshasa.',
            style: TextStyle(color: context.appMuted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(LucideIcons.search),
              hintText: 'Rechercher un produit, vendeur, commune…',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => SellHarvestSheet.show(context),
            icon: const Icon(LucideIcons.plus),
            label: const Text('Vendre ma récolte'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Offres disponibles'),
          if (offers.isEmpty)
            AppCard(
              child: Text(
                'Aucune offre trouvée.',
                style: TextStyle(color: context.appMuted),
              ),
            )
          else
            for (final offer in offers)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _OfferCard(
                  offer: offer,
                  onChatTap: () => _openConversation(context, offer),
                  onEditTap: () => EditMarketOfferSheet.show(context, offer),
                ),
              ),
        ],
      ),
    );
  }

  void _openConversation(BuildContext context, MarketOfferModel offer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MarketplaceConversationScreen(offer: offer),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.onChatTap,
    required this.onEditTap,
  });

  final MarketOfferModel offer;
  final VoidCallback onChatTap;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.decimalPattern('fr').format(offer.priceCdf);
    final provider = context.watch<AgriProvider>();
    final isMine = provider.user?.fullName == offer.sellerName;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: context.appSoftGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  LucideIcons.shoppingBag,
                  color: context.appPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.cropName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(LucideIcons.mapPin,
                            size: 13, color: context.appMuted),
                        const SizedBox(width: 3),
                        Text(
                          '${offer.quantity} • ${offer.location}',
                          style:
                              TextStyle(color: context.appMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                '$price CDF',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: context.appPrimary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          if (offer.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              offer.description,
              style:
                  TextStyle(fontSize: 12, color: context.appMuted, height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (offer.photoLabels.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(LucideIcons.image, size: 14, color: context.appPrimary),
                const SizedBox(width: 4),
                Text(
                  '${offer.photoLabels.length} photo(s)',
                  style: TextStyle(fontSize: 12, color: context.appPrimary),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: context.appCard,
                child:
                    Icon(LucideIcons.user, size: 14, color: context.appPrimary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isMine ? 'Votre offre' : 'Vendeur : ${offer.sellerName}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: isMine ? onEditTap : onChatTap,
            icon: Icon(
              isMine ? LucideIcons.pencil : LucideIcons.messageCircle,
            ),
            label: Text(isMine ? 'Modifier mon offre' : 'Acheter / Discuter'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              backgroundColor: context.appSoftGreen,
              foregroundColor: context.appPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
