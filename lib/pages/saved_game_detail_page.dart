import 'package:flutter/material.dart';
import '../models/saved_game.dart';
import 'edit_game_page.dart';

/// Pantalla 4B: Detalle de un juego guardado en la colección personal.
class SavedGameDetailPage extends StatelessWidget {
  final SavedGame game;

  const SavedGameDetailPage({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(game.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EditGamePage(game: game)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              game.thumb,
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
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      _InfoRow('Tienda', game.storeName),
                      _InfoRow('Precio de compra',
                          '\$${game.salePrice.toStringAsFixed(2)}'),
                      _InfoRow('Precio normal',
                          '\$${game.normalPrice.toStringAsFixed(2)}'),
                      _InfoRow('Ahorro',
                          '-${game.discountPercent}% (\$${(game.normalPrice - game.salePrice).toStringAsFixed(2)})'),
                      _InfoRow('Estado', game.status),
                      _InfoRow(
                        'Guardado el',
                        '${game.savedAt.day}/${game.savedAt.month}/${game.savedAt.year}',
                      ),
                      if (game.notes.isNotEmpty) ...[
                        const Divider(height: 24),
                        Text(
                          'Notas personales',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(game.notes),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
