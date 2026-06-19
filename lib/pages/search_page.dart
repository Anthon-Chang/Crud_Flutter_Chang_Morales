import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../db/mongo_database.dart';
import '../models/deal.dart';
import '../models/game_store.dart';
import '../models/saved_game.dart';
import '../providers/search_provider.dart';
import '../services/cheapshark_service.dart';
import '../widgets/game_widgets.dart';
import 'package:uuid/uuid.dart';
import 'deal_detail_page.dart';

/// Pantalla 2: Búsqueda de ofertas con API de CheapShark, filtro por tienda
/// e infinite scrolling.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  // Set local de IDs ya guardados (para actualizar el ícono sin llamar a BD)
  final Set<String> _savedIds = {};

  @override
  void initState() {
    super.initState();
    // Inicia la primera carga
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchProvider>().reset();
      _loadSavedIds();
    });

    // Listener para infinite scroll: carga cuando el scroll llega al 80%
    _scrollCtrl.addListener(() {
      final provider = context.read<SearchProvider>();
      final threshold = _scrollCtrl.position.maxScrollExtent * 0.8;
      if (_scrollCtrl.position.pixels >= threshold) {
        provider.loadNextPage();
      }
    });
  }

  Future<void> _loadSavedIds() async {
    final games = await MongoDatabase.getAllGames();
    if (!mounted) return;
    setState(() {
      _savedIds.addAll(games.map((g) => g.cheapSharkId));
    });
  }

  Future<void> _saveGame(Deal deal) async {
    final game = SavedGame(
      id: const Uuid().v4(),
      cheapSharkId: deal.gameID,
      title: deal.title,
      thumb: deal.thumb,
      salePrice: deal.salePrice,
      normalPrice: deal.normalPrice,
      storeName: deal.storeName,
      savedAt: DateTime.now(),
    );

    final saved = await MongoDatabase.insertGame(game);

    if (!mounted) return;
    if (saved) {
      setState(() => _savedIds.add(deal.gameID));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ "${deal.title}" guardado en tu colección'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green.shade700,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${deal.title}" ya está en tu colección'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar ofertas'),
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: SearchBar(
              controller: _searchCtrl,
              hintText: 'Buscar por título...',
              leading: const Icon(Icons.search),
              trailing: [
                if (_searchCtrl.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchCtrl.clear();
                      context.read<SearchProvider>().setQuery('');
                    },
                  ),
              ],
              onChanged: (q) => context.read<SearchProvider>().setQuery(q),
            ),
          ),

          // Filtro de tiendas
          _StoreFilterBar(),

          const Divider(height: 1),

          // Lista de deals
          Expanded(
            child: Consumer<SearchProvider>(
              builder: (context, provider, _) {
                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text('Error: ${provider.error}'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => provider.reset(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.deals.isEmpty && !provider.isLoading) {
                  return const EmptyState(
                    message: 'Sin resultados.\nIntenta otro término o tienda.',
                    icon: Icons.inbox_outlined,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => provider.reset(),
                  child: ListView.builder(
                    controller: _scrollCtrl,
                    // +1 para el loader al final
                    itemCount: provider.deals.length + 1,
                    itemBuilder: (context, index) {
                      // Loader / indicador de fin al final de la lista
                      if (index == provider.deals.length) {
                        return InfiniteScrollLoader(
                          hasMore: provider.hasMore,
                          isLoading: provider.isLoading,
                          onLoadMore: provider.loadNextPage,
                        );
                      }

                      final deal = provider.deals[index];
                      return DealCard(
                        deal: deal,
                        isSaved: _savedIds.contains(deal.gameID),
                        onSave: () => _saveGame(deal),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DealDetailPage(
                                deal: deal,
                                isSaved: _savedIds.contains(deal.gameID),
                                onSave: () => _saveGame(deal),
                              ),
                            ),
                          );
                        },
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

// ─── Filtro horizontal de tiendas ────────────────────────────────────────────

class _StoreFilterBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<GameStore>>(
      future: CheapSharkService.getStores(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 48,
            child: Center(child: LinearProgressIndicator()),
          );
        }

        final stores = snapshot.data!;
        final provider = context.watch<SearchProvider>();

        return SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: stores.length + 1, // +1 para "Todas"
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final isAll = index == 0;
              final store = isAll ? null : stores[index - 1];
              final isSelected = isAll
                  ? provider.storeID.isEmpty
                  : provider.storeID == store!.storeID;

              return FilterChip(
                label: Text(isAll ? 'Todas' : store!.storeName),
                selected: isSelected,
                onSelected: (_) {
                  if (isAll) {
                    provider.setStore('', 'Todas las tiendas');
                  } else {
                    provider.setStore(store!.storeID, store.storeName);
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}
