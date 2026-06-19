import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/deal.dart';
import '../models/game_store.dart';

/// Servicio para consumir la API pública de CheapShark.
/// Documentación: https://apidocs.cheapshark.com
class CheapSharkService {
  static const String _base = 'https://www.cheapshark.com/api/1.0';

  // Cache de tiendas para evitar llamadas repetidas
  static List<GameStore>? _storesCache;

  // ─── STORES ───────────────────────────────────────────────────────────────

  /// Devuelve la lista de tiendas activas (con caché).
  static Future<List<GameStore>> getStores() async {
    if (_storesCache != null) return _storesCache!;

    final response = await http
        .get(Uri.parse('$_base/stores'))
        .timeout(const Duration(seconds: 10));

    _handleError(response);

    final List<dynamic> json = jsonDecode(response.body);
    _storesCache = json
        .map((e) => GameStore.fromJson(e as Map<String, dynamic>))
        .where((s) => s.isActive)
        .toList();

    return _storesCache!;
  }

  /// Busca el nombre de una tienda por su ID.
  static Future<String> getStoreName(String storeID) async {
    final stores = await getStores();
    return stores.firstWhere(
      (s) => s.storeID == storeID,
      orElse: () => const GameStore(storeID: '', storeName: 'Desconocida', isActive: true, bannerUrl: ''),
    ).storeName;
  }

  // ─── DEALS (con paginación para Infinite Scroll) ──────────────────────────

  /// Devuelve una página de ofertas.
  ///
  /// [page] empieza en 0 (parámetro `pageNumber` de la API).
  /// [storeID] filtra por tienda; null = todas las tiendas.
  /// [title] busca por nombre de juego; null = todos.
  /// [pageSize] cantidad de items por página (máx recomendado: 60).
  ///
  /// Retorna lista vacía cuando no hay más resultados (fin de paginación).
  static Future<List<Deal>> getDeals({
    int page = 0,
    String? storeID,
    String? title,
    int pageSize = 20,
    String sortBy = 'DealRating',
  }) async {
    final params = <String, String>{
      'pageNumber': page.toString(),
      'pageSize': pageSize.toString(),
      'sortBy': sortBy,
      'onSale': '1',
    };
    if (storeID != null && storeID.isNotEmpty) params['storeID'] = storeID;
    if (title != null && title.isNotEmpty) params['title'] = title;

    final uri = Uri.parse('$_base/deals').replace(queryParameters: params);
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    _handleError(response);

    final List<dynamic> json = jsonDecode(response.body);

    // Resuelve nombre de tienda en paralelo para la lista devuelta
    final stores = await getStores();
    final storeMap = {for (final s in stores) s.storeID: s.storeName};

    return json
        .map((e) => Deal.fromJson(
              e as Map<String, dynamic>,
              storeName: storeMap[e['storeID']] ?? '',
            ))
        .toList();
  }

  // ─── SEARCH ───────────────────────────────────────────────────────────────

  /// Busca juegos por título. Retorna resultados del endpoint /games.
  static Future<List<Map<String, dynamic>>> searchGames(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse('$_base/games').replace(
      queryParameters: {'title': query.trim(), 'limit': '20'},
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    _handleError(response);

    final List<dynamic> json = jsonDecode(response.body);
    return json.cast<Map<String, dynamic>>();
  }

  // ─── ERROR HANDLING ───────────────────────────────────────────────────────

  static void _handleError(http.Response response) {
    if (response.statusCode == 200) return;
    throw ApiException(
      'Error ${response.statusCode}: ${response.reasonPhrase}',
      response.statusCode,
    );
  }
}

/// Excepción personalizada para errores de la API.
class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
