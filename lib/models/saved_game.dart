/// Modelo para un juego guardado en la colección personal (MongoDB).
/// Incluye campos propios del usuario (notas, estado) y del juego (desde CheapShark).
class SavedGame {
  final String id;          // UUID propio (MongoDB _id)
  final String cheapSharkId; // ID del juego en CheapShark (evita duplicados)
  final String title;
  final String thumb;       // URL de miniatura
  final double salePrice;
  final double normalPrice;
  final String storeName;
  final String status;      // 'pendiente' | 'jugando' | 'completado'
  final String notes;       // Notas personales del usuario
  final DateTime savedAt;

  const SavedGame({
    required this.id,
    required this.cheapSharkId,
    required this.title,
    required this.thumb,
    required this.salePrice,
    required this.normalPrice,
    required this.storeName,
    this.status = 'pendiente',
    this.notes = '',
    required this.savedAt,
  });

  /// Crea desde un Map de MongoDB
  factory SavedGame.fromMap(Map<String, dynamic> map) {
    return SavedGame(
      id: map['_id']?.toString() ?? '',
      cheapSharkId: map['cheapSharkId']?.toString() ?? '',
      title: map['title'] ?? '',
      thumb: map['thumb'] ?? '',
      salePrice: (map['salePrice'] ?? 0).toDouble(),
      normalPrice: (map['normalPrice'] ?? 0).toDouble(),
      storeName: map['storeName'] ?? '',
      status: map['status'] ?? 'pendiente',
      notes: map['notes'] ?? '',
      savedAt: map['savedAt'] != null
          ? DateTime.parse(map['savedAt'])
          : DateTime.now(),
    );
  }

  /// Convierte a Map para MongoDB
  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'cheapSharkId': cheapSharkId,
      'title': title,
      'thumb': thumb,
      'salePrice': salePrice,
      'normalPrice': normalPrice,
      'storeName': storeName,
      'status': status,
      'notes': notes,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  /// Retorna una copia con campos modificados (inmutabilidad)
  SavedGame copyWith({
    String? status,
    String? notes,
  }) {
    return SavedGame(
      id: id,
      cheapSharkId: cheapSharkId,
      title: title,
      thumb: thumb,
      salePrice: salePrice,
      normalPrice: normalPrice,
      storeName: storeName,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      savedAt: savedAt,
    );
  }

  /// Porcentaje de descuento calculado
  int get discountPercent {
    if (normalPrice <= 0) return 0;
    return (((normalPrice - salePrice) / normalPrice) * 100).round();
  }
}
