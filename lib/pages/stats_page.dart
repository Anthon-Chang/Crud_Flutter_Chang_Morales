import 'package:flutter/material.dart';
import '../db/mongo_database.dart';
import '../models/saved_game.dart';
import '../widgets/game_widgets.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  late Future<_StatsData> _dataFuture;

  @override
  void initState() {
    super.initState();
    // Se llama cada vez que el widget se crea — y con ValueKey
    // se crea de nuevo en cada cambio de tab
    _dataFuture = _loadData();
  }

  Future<_StatsData> _loadData() async {
    final games = await MongoDatabase.getAllGames();
    final stats = await MongoDatabase.getStats();
    return _StatsData(games: games, stats: stats);
  }

  void _refresh() => setState(() => _dataFuture = _loadData());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: FutureBuilder<_StatsData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data!;

          if (data.stats.total == 0) {
            return const EmptyState(
              message: 'Aún no tienes juegos guardados.\nEmpieza explorando ofertas.',
              icon: Icons.bar_chart,
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Resumen de tu colección',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStatCard(
                        label: 'Total',
                        value: data.stats.total.toString(),
                        icon: Icons.videogame_asset,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStatCard(
                        label: 'Prom. precio',
                        value: '\$${data.stats.avgPrice.toStringAsFixed(2)}',
                        icon: Icons.attach_money,
                        color: Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStatCard(
                        label: 'Pendientes',
                        value: data.stats.pending.toString(),
                        icon: Icons.pending_actions,
                        color: Colors.orange.shade600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStatCard(
                        label: 'Ahorrado',
                        value: '\$${data.stats.totalSaved.toStringAsFixed(2)}',
                        icon: Icons.savings,
                        color: Colors.purple.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Distribución por estado',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                _StatusDistribution(games: data.games),
                const SizedBox(height: 24),
                Text(
                  'Tus mejores descuentos',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ..._topDiscounts(data.games),
                const SizedBox(height: 24),
                Text(
                  'Juegos por tienda',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                _StoreBreakdown(games: data.games),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _topDiscounts(List<SavedGame> games) {
    final sorted = [...games]
      ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    return sorted.take(5).map((g) {
      return ListTile(
        dense: true,
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Text(
            '-${g.discountPercent}%',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade800,
            ),
          ),
        ),
        title: Text(g.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(
          '\$${g.salePrice.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }).toList();
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: c, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: c,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDistribution extends StatelessWidget {
  final List<SavedGame> games;
  const _StatusDistribution({required this.games});

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{
      'pendiente': 0,
      'jugando': 0,
      'completado': 0,
    };
    for (final g in games) {
      counts[g.status] = (counts[g.status] ?? 0) + 1;
    }
    final total = games.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: counts.entries.map((e) {
            final percent = total > 0 ? e.value / total : 0.0;
            final color = switch (e.key) {
              'completado' => Colors.green,
              'jugando' => Colors.orange,
              _ => Colors.grey,
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key[0].toUpperCase() + e.key.substring(1)),
                      Text('${e.value} (${(percent * 100).round()}%)'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: percent,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                    minHeight: 8.0,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _StoreBreakdown extends StatelessWidget {
  final List<SavedGame> games;
  const _StoreBreakdown({required this.games});

  @override
  Widget build(BuildContext context) {
    final Map<String, int> storeCounts = {};
    for (final g in games) {
      storeCounts[g.storeName] = (storeCounts[g.storeName] ?? 0) + 1;
    }
    final sorted = storeCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Column(
        children: sorted.map((e) {
          return ListTile(
            dense: true,
            leading: const Icon(Icons.store, size: 20),
            title: Text(e.key.isEmpty ? 'Desconocida' : e.key),
            trailing: Chip(
              label: Text('${e.value}'),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatsData {
  final List<SavedGame> games;
  final GameStats stats;
  const _StatsData({required this.games, required this.stats});
}