import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/market_offer_model.dart';
import '../providers/agri_provider.dart';
import '../theme/app_theme_colors.dart';

class EditMarketOfferSheet extends StatefulWidget {
  const EditMarketOfferSheet({
    super.key,
    required this.offer,
  });

  final MarketOfferModel offer;

  static Future<void> show(BuildContext context, MarketOfferModel offer) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => EditMarketOfferSheet(offer: offer),
    );
  }

  @override
  State<EditMarketOfferSheet> createState() => _EditMarketOfferSheetState();
}

class _EditMarketOfferSheetState extends State<EditMarketOfferSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: widget.offer.quantity);
    _priceController =
        TextEditingController(text: widget.offer.priceCdf.toString());
    _descriptionController =
        TextEditingController(text: widget.offer.description);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    context.read<AgriProvider>().updateMarketOffer(
          offerId: widget.offer.id,
          quantity: _quantityController.text,
          priceCdf: int.parse(_priceController.text),
          description: _descriptionController.text,
        );
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Votre offre a été modifiée.')),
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
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Modifier mon offre',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.offer.cropName,
                style: TextStyle(
                  color: context.appMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                key: const ValueKey('edit-offer-quantity'),
                controller: _quantityController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Quantité',
                  hintText: 'Ex. : 25 kg',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Indiquez la quantité.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('edit-offer-price'),
                controller: _priceController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Prix total (CDF)',
                ),
                validator: (value) {
                  final price = int.tryParse(value ?? '');
                  return price == null || price <= 0
                      ? 'Indiquez un prix supérieur à zéro.'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('edit-offer-description'),
                controller: _descriptionController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Enregistrer les modifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
