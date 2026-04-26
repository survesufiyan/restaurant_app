class Restaurant {
  final int id;
  final String name;
  final String? imageUrl;
  final String? coverImage;
  final double? rating;
  final int? deliveryTime;
  final String? cuisineType;
  final bool? isOpen;
  final double? minOrder;
  final String? currency;

  Restaurant({
    required this.id,
    required this.name,
    this.imageUrl,
    this.coverImage,
    this.rating,
    this.deliveryTime,
    this.cuisineType,
    this.isOpen,
    this.minOrder,
    this.currency,
  });

  factory Restaurant.fromJson(Map<String, dynamic> j) {
    bool? open;
    if (j['isOpen'] != null) {
      open = j['isOpen'] is bool
          ? j['isOpen']
          : j['isOpen'].toString() == '1';
    }

    return Restaurant(
      id: int.tryParse(j['id']?.toString() ?? '') ??
          int.tryParse(j['restaurantId']?.toString() ?? '') ?? 0,
      name: j['name']?.toString() ?? j['restaurantName']?.toString() ?? '',
      imageUrl: j['image']?.toString() ?? j['logo']?.toString(),
      coverImage: j['coverImage']?.toString() ?? j['bannerImage']?.toString(),
      rating: double.tryParse(j['rating']?.toString() ?? ''),
      deliveryTime: int.tryParse(
          j['deliveryTime']?.toString() ?? j['avgDeliveryTime']?.toString() ?? ''),
      cuisineType: j['cuisineType']?.toString() ?? j['categoryName']?.toString(),
      isOpen: open,
      minOrder: double.tryParse(
          j['minimumOrder']?.toString() ?? j['minOrder']?.toString() ?? ''),
      currency: j['currencyCode']?.toString() ?? 'KD',
    );
  }
}
