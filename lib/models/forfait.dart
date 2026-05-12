class Forfait {
  final dynamic id;
  final String name;
  final String description;
  final int price;
  final String category; // 'data', 'combo', 'nuit'
  final String duration;

  const Forfait({
    this.id = '',
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.duration,
  });

  factory Forfait.fromJson(Map<String, dynamic> json) {
    return Forfait(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['nom'] ?? '',
      description: json['type'] ?? '',
      price: json['price'] ?? json['prix'] ?? 0,
      category: _mapCategory(json['type'] ?? ''),
      duration: json['code'] ?? '',
    );
  }

  static String _mapCategory(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('internet seulement')) return 'data';
    if (lower.contains('nuit') || lower.contains('22h')) return 'nuit';
    if (lower.contains('appel') || lower.contains('sms')) return 'combo';
    if (lower.contains('fixe') || lower.contains('wttx')) return 'fixe';
    return 'data';
  }
}
