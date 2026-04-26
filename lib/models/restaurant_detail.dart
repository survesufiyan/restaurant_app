class RestaurantDetail {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? coverImage;
  final double? rating;
  final int? ratingCount;
  final int? deliveryTime;
  final String? cuisineType;
  final bool? isOpen;
  final double? minOrder;
  final String? currency;
  final String? address;
  final String? phone;
  final double? deliveryFee;
  final String? workingHours;
  final List<String> gallery;
  final List<MenuCategory> menuCategories;

  RestaurantDetail({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.coverImage,
    this.rating,
    this.ratingCount,
    this.deliveryTime,
    this.cuisineType,
    this.isOpen,
    this.minOrder,
    this.currency,
    this.address,
    this.phone,
    this.deliveryFee,
    this.workingHours,
    this.gallery = const [],
    this.menuCategories = const [],
  });

  factory RestaurantDetail.fromJson(Map<String, dynamic> json) {
    final j = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    bool? open;
    if (j['isOpen'] != null) {
      open = j['isOpen'] is bool ? j['isOpen'] : j['isOpen'].toString() == '1';
    }

    final images = <String>[];
    final cover = j['coverImage']?.toString() ?? j['bannerImage']?.toString();
    final logo = j['image']?.toString() ?? j['logo']?.toString();
    if (cover != null) images.add(cover);
    if (logo != null && !images.contains(logo)) images.add(logo);

    if (j['gallery'] is List) {
      for (final item in j['gallery'] as List) {
        final src = item is String
            ? item
            // ignore: unnecessary_cast
            : (item as Map)['image']?.toString() ??
                (item as Map)['url']?.toString();
        if (src != null && src.isNotEmpty && !images.contains(src)) {
          images.add(src);
        }
      }
    }

    final cats = <MenuCategory>[];
    final rawCats = j['categories'] ?? j['menuCategories'];
    if (rawCats is List) {
      for (final c in rawCats) {
        if (c is Map<String, dynamic>) cats.add(MenuCategory.fromJson(c));
      }
    }

    return RestaurantDetail(
      id: int.tryParse(j['id']?.toString() ?? '') ?? 0,
      name: j['name']?.toString() ?? j['restaurantName']?.toString() ?? '',
      description: j['description']?.toString(),
      imageUrl: logo,
      coverImage: cover,
      rating: double.tryParse(j['rating']?.toString() ?? ''),
      ratingCount: int.tryParse(
          j['totalRatings']?.toString() ?? j['ratingsCount']?.toString() ?? ''),
      deliveryTime: int.tryParse(j['deliveryTime']?.toString() ??
          j['avgDeliveryTime']?.toString() ??
          ''),
      cuisineType:
          j['cuisineType']?.toString() ?? j['categoryName']?.toString(),
      isOpen: open,
      minOrder: double.tryParse(
          j['minimumOrder']?.toString() ?? j['minOrder']?.toString() ?? ''),
      currency: j['currencyCode']?.toString() ?? 'KD',
      address: j['address']?.toString(),
      phone: j['phone']?.toString() ?? j['phoneNumber']?.toString(),
      deliveryFee: double.tryParse(
          j['deliveryFee']?.toString() ?? j['deliveryCost']?.toString() ?? ''),
      workingHours: j['workingHours']?.toString() ?? j['timing']?.toString(),
      gallery: images,
      menuCategories: cats,
    );
  }
}

class MenuCategory {
  final String name;
  final List<MenuItem> items;

  MenuCategory({required this.name, this.items = const []});

  factory MenuCategory.fromJson(Map<String, dynamic> j) {
    final items = <MenuItem>[];
    final raw = j['items'] ?? j['products'];
    if (raw is List) {
      for (final i in raw) {
        if (i is Map<String, dynamic>) items.add(MenuItem.fromJson(i));
      }
    }
    return MenuCategory(
      name: j['name']?.toString() ?? '',
      items: items,
    );
  }
}

class MenuItem {
  final String name;
  final String? description;
  final double? price;
  final String? imageUrl;
  final int? calories;

  MenuItem({
    required this.name,
    this.description,
    this.price,
    this.imageUrl,
    this.calories,
  });

  factory MenuItem.fromJson(Map<String, dynamic> j) {
    return MenuItem(
      name: j['name']?.toString() ?? '',
      description: j['description']?.toString(),
      price: double.tryParse(j['price']?.toString() ?? ''),
      imageUrl: j['image']?.toString() ?? j['imageUrl']?.toString(),
      calories: int.tryParse(j['calories']?.toString() ?? ''),
    );
  }
}
