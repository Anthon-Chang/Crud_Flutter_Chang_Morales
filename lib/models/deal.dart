/// DTO para una oferta devuelta por la API de CheapShark (/deals endpoint).
/// Es un objeto de solo lectura — no se persiste directamente.
class Deal {
  final String dealID;
  final String gameID;       // cheapSharkId — clave para deduplicación
  final String title;
  final String thumb;
  final double salePrice;
  final double normalPrice;
  final double savings;      // Porcentaje de descuento (ej: 75.0 = 75%)
  final String storeID;
  final String storeName;    // Se resuelve desde /stores
  final double dealRating;

  const Deal({
    required this.dealID,
    required this.gameID,
    required this.title,
    required this.thumb,
    required this.salePrice,
    required this.normalPrice,
    required this.savings,
    required this.storeID,
    this.storeName = '',
    required this.dealRating,
  });

  /// Parsea la respuesta JSON de CheapShark /deals
  factory Deal.fromJson(Map<String, dynamic> json, {String storeName = ''}) {
    return Deal(
      dealID: json['dealID'] ?? '',
      gameID: json['gameID'] ?? '',
      title: json['title'] ?? '',
      thumb: json['thumb'] ?? '',
      salePrice: double.tryParse(json['salePrice']?.toString() ?? '0') ?? 0,
      normalPrice: double.tryParse(json['normalPrice']?.toString() ?? '0') ?? 0,
      savings: double.tryParse(json['savings']?.toString() ?? '0') ?? 0,
      storeID: json['storeID'] ?? '',
      storeName: storeName,
      dealRating: double.tryParse(json['dealRating']?.toString() ?? '0') ?? 0,
    );
  }

  int get discountPercent => savings.round();
}
