/// Modelo para una tienda de CheapShark (/stores endpoint).
/// Se usa para los filtros y para resolver el nombre desde el storeID.
class GameStore {
  final String storeID;
  final String storeName;
  final bool isActive;
  final String bannerUrl;

  const GameStore({
    required this.storeID,
    required this.storeName,
    required this.isActive,
    required this.bannerUrl,
  });

  factory GameStore.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as Map<String, dynamic>? ?? {};
    return GameStore(
      storeID: json['storeID']?.toString() ?? '',
      storeName: json['storeName'] ?? '',
      isActive: (json['isActive'] ?? 0) == 1,
      bannerUrl: images['banner'] != null
          ? 'https://www.cheapshark.com${images['banner']}'
          : '',
    );
  }
}
