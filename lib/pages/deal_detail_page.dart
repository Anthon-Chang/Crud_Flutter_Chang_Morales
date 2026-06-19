import 'package:flutter/material.dart';
import '../models/deal.dart';

/// Pantalla 4A: Detalle de una oferta de CheapShark.
class DealDetailPage extends StatelessWidget {
  final Deal deal;
  final bool isSaved;
  final VoidCallback onSave;

  const DealDetailPage({
    super.key,
    required this.deal,
    required this.isSaved,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(deal.title),
        actions: [
          if (!isSaved)
            IconButton(
              icon: const Icon(Icons.bookmark_add_outlined),
              tooltip: 'Guardar en colección',
              onPressed: onSave,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen grande del juego
            Image.network(
              deal.thumb,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 220,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.videogame_asset, size: 80),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deal.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    deal.storeName,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Precios
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _PriceBox(
                            label: 'Precio normal',
                            value: '\$${deal.normalPrice.toStringAsFixed(2)}',
                            struck: true,
                          ),
                          _PriceBox(
                            label: 'Precio oferta',
                            value: deal.salePrice == 0
                                ? 'GRATIS'
                                : '\$${deal.salePrice.toStringAsFixed(2)}',
                            color: Colors.green.shade700,
                          ),
                          _PriceBox(
                            label: 'Descuento',
                            value: '-${deal.discountPercent}%',
                            color: Colors.orange.shade700,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Rating
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        'Rating de oferta: ${deal.dealRating.toStringAsFixed(1)} / 10',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (!isSaved)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          onSave();
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.bookmark_add),
                        label: const Text('Guardar en mi colección'),
                      ),
                    )
                  else
                    const Center(
                      child: Chip(
                        avatar: Icon(Icons.check, size: 16),
                        label: Text('Ya en tu colección'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  final String label;
  final String value;
  final bool struck;
  final Color? color;

  const _PriceBox({
    required this.label,
    required this.value,
    this.struck = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color ?? Theme.of(context).colorScheme.onSurface,
            decoration: struck ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    );
  }
}
