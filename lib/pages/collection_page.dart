import 'package:flutter/material.dart';
import '../db/mongo_database.dart';
import '../models/saved_game.dart';
import '../widgets/game_widgets.dart';
import 'saved_game_detail_page.dart';
import 'edit_game_page.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {

  // NO mantener estado — queremos recargar siempre al volver al tab
  @override
  bool get wantKeepAlive => false;

  late Future<List<SavedGame>> _gamesFuture;
  String _filterStatus = 'todos';

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Se llama cada vez que el widget vuelve a ser visible en el IndexedStack
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    _gamesFuture = MongoDatabase.getAllGames();
  }

  void _refresh() => setState(() => _load());

  Future<void> _confirmDelete(SavedGame game) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar juego'),
        content: Text('¿Eliminar "${game.title}" de tu colección?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await MongoDatabase.deleteGame(game.id);
      _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${game.title}" eliminado'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al eliminar: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Colección'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          _StatusFilterBar(
            selected: _filterStatus,
            onSelected: (s) => setState(() {
              _filterStatus = s;
              _load();
            }),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<SavedGame>>(
              future: _gamesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 12),
                        Text('Error: ${snapshot.error}'),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: _refresh, child: const Text('Reintentar')),
                      ],
                    ),
                  );
                }

                var games = snapshot.data ?? [];
                if (_filterStatus != 'todos') {
                  games = games.where((g) => g.status == _filterStatus).toList();
                }

                if (games.isEmpty) {
                  return EmptyState(
                    message: _filterStatus == 'todos'
                        ? 'No tienes juegos guardados.\nBusca ofertas y añádelos.'
                        : 'Sin juegos con estado "$_filterStatus".',
                    icon: Icons.collections_bookmark_outlined,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView.builder(
                    itemCount: games.length,
                    itemBuilder: (context, index) {
                      final game = games[index];
                      return SavedGameCard(
                        game: game,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SavedGameDetailPage(game: game),
                            ),
                          );
                          _refresh();
                        },
                        onEdit: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditGamePage(game: game),
                            ),
                          );
                          _refresh();
                        },
                        onDelete: () => _confirmDelete(game),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;
  const _StatusFilterBar({required this.selected, required this.onSelected});

  static const _options = ['todos', 'pendiente', 'jugando', 'completado'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final opt = _options[i];
          return FilterChip(
            label: Text(opt[0].toUpperCase() + opt.substring(1)),
            selected: selected == opt,
            onSelected: (_) => onSelected(opt),
          );
        },
      ),
    );
  }
}