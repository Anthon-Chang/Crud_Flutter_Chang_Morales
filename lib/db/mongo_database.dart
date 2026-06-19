import 'package:mongo_dart/mongo_dart.dart';
import 'package:uuid/uuid.dart';
import '../models/saved_game.dart';

/// Capa de acceso a datos MongoDB Atlas.
/// Gestiona la colección 'saved_games' con CRUD completo y protección contra duplicados.
class MongoDatabase {
  static Db? _db;
  static DbCollection? _col;

  // ─── Reemplaza con tu connection string de MongoDB Atlas ───────────────────
  static const String _connectionString =
    'mongodb+srv://anthonchang32_db_user:SG4n9r5YxXDEEFlQ@cluster0.4lfpbie.mongodb.net/videojuegos_db?safeAtlas=true';
  // ──────────────────────────────────────────────────────────────────────────

  /// Abre la conexión. Se llama una sola vez en main.dart.
  static Future<void> connect() async {
    _db = await Db.create(_connectionString);
    await _db!.open();
    _col = _db!.collection('saved_games');

    // Índice único sobre cheapSharkId para garantizar deduplicación a nivel BD
    await _col!.createIndex(key: 'cheapSharkId', unique: true);
  }

  // ─── CREATE ───────────────────────────────────────────────────────────────

  /// Guarda un juego. Retorna `true` si se guardó, `false` si ya existía.
  static Future<bool> insertGame(SavedGame game) async {
    // Guard 1: verificación previa (más rápida para el usuario)
    if (await gameExists(game.cheapSharkId)) return false;

    final doc = game.toMap();
    // Asigna un UUID si no se proporcionó uno
    if (doc['_id'] == null || (doc['_id'] as String).isEmpty) {
      doc['_id'] = const Uuid().v4();
    }

    try {
      await _col!.insertOne(Map<String, dynamic>.from(doc));
      return true;
    } on MongoDartError catch (e) {
      // Guard 2: captura duplicado a nivel de índice único en MongoDB
      if (e.message.contains('E11000')) return false;
      rethrow;
    }
  }

  // ─── READ ─────────────────────────────────────────────────────────────────

  /// Devuelve todos los juegos guardados, ordenados por fecha descendente.
  static Future<List<SavedGame>> getAllGames() async {
    final data = await _col!.find(where.sortBy('savedAt', descending: true)).toList();
    return data.map((e) => SavedGame.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  /// Busca si un juego de CheapShark ya está en la colección.
  static Future<bool> gameExists(String cheapSharkId) async {
    final count = await _col!.count(where.eq('cheapSharkId', cheapSharkId));
    return count > 0;
  }

  // ─── UPDATE ───────────────────────────────────────────────────────────────

  /// Actualiza estado y notas de un juego guardado.
  static Future<void> updateGame(SavedGame game) async {
    await _col!.updateOne(
      where.eq('_id', game.id),
      modify
          .set('status', game.status)
          .set('notes', game.notes),
    );
  }

  // ─── DELETE ───────────────────────────────────────────────────────────────

  /// Elimina un juego por su _id de MongoDB.
  static Future<void> deleteGame(String id) async {
    await _col!.deleteOne(where.eq('_id', id));
  }

  // ─── STATS ────────────────────────────────────────────────────────────────

  /// Devuelve estadísticas agregadas: total, precio promedio, pendientes.
  static Future<GameStats> getStats() async {
    final all = await getAllGames();
    if (all.isEmpty) {
      return const GameStats(total: 0, avgPrice: 0, pending: 0, totalSaved: 0);
    }

    final prices = all.map((g) => g.salePrice).toList();
    final avg = prices.reduce((a, b) => a + b) / prices.length;
    final pending = all.where((g) => g.status == 'pendiente').length;
    final totalSaved = all
        .map((g) => g.normalPrice - g.salePrice)
        .reduce((a, b) => a + b);

    return GameStats(
      total: all.length,
      avgPrice: avg,
      pending: pending,
      totalSaved: totalSaved,
    );
  }
}

/// Objeto de estadísticas calculadas desde MongoDB.
class GameStats {
  final int total;
  final double avgPrice;
  final int pending;
  final double totalSaved;

  const GameStats({
    required this.total,
    required this.avgPrice,
    required this.pending,
    required this.totalSaved,
  });
}
