import 'package:flutter/foundation.dart';
import '../models/deal.dart';
import '../services/cheapshark_service.dart';

/// Provider de estado para la búsqueda y el infinite scrolling.
/// Gestiona: query, filtro de tienda, lista de deals, paginación y errores.
class SearchProvider extends ChangeNotifier {
  static const int _pageSize = 20;

  final List<Deal> _deals = [];
  String _query = '';
  String _storeID = '';   // '' = todas las tiendas
  String _storeName = 'Todas las tiendas';
  int _currentPage = 0;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;

  // ─── Getters ──────────────────────────────────────────────────────────────
  List<Deal> get deals => List.unmodifiable(_deals);
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String get query => _query;
  String get storeID => _storeID;
  String get storeName => _storeName;

  // ─── Acciones públicas ────────────────────────────────────────────────────

  /// Cambia el filtro de tienda y reinicia la búsqueda.
  void setStore(String id, String name) {
    if (_storeID == id) return;
    _storeID = id;
    _storeName = name;
    reset();
  }

  /// Cambia el query de búsqueda y reinicia.
  void setQuery(String q) {
    if (_query == q) return;
    _query = q;
    reset();
  }

  /// Limpia el estado y carga la primera página.
  void reset() {
    _deals.clear();
    _currentPage = 0;
    _hasMore = true;
    _error = null;
    notifyListeners();
    loadNextPage();
  }

  /// Carga la siguiente página de deals (llamada por el scroll listener).
  Future<void> loadNextPage() async {
    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newDeals = await CheapSharkService.getDeals(
        page: _currentPage,
        storeID: _storeID.isNotEmpty ? _storeID : null,
        title: _query.isNotEmpty ? _query : null,
        pageSize: _pageSize,
      );

      if (newDeals.isEmpty) {
        _hasMore = false;
      } else {
        _deals.addAll(newDeals);
        _currentPage++;
        // Si devolvió menos del tamaño de página, no hay más
        if (newDeals.length < _pageSize) _hasMore = false;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
