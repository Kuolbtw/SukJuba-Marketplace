import 'dart:typed_data';

class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.location,
    required this.imageUrl,
    required this.sellerName,
    required this.sellerPhone,
    required this.sellerEmail,
    required this.sellerCity,
    required this.time,
    required this.description,
    this.sellerId,
    this.imageUrls = const [],
    this.localImageBytes,
    this.galleryBytes = const [],
    this.details = const {},
    this.promoted = false,
  });

  final String id;
  final String title;
  final String category;
  final String price;
  final String location;
  final String imageUrl;
  final String sellerName;
  final String sellerPhone;
  final String sellerEmail;
  final String sellerCity;
  final String time;
  final String description;
  final String? sellerId;
  final List<String> imageUrls;
  final Uint8List? localImageBytes;
  final List<Uint8List> galleryBytes;
  final Map<String, String> details;
  final bool promoted;

  bool matches(String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return '$title $category $price $location $sellerName $description ${details.values.join(' ')}'
        .toLowerCase()
        .contains(value);
  }

  Listing copyWith({
    String? title,
    String? category,
    String? price,
    String? location,
    String? imageUrl,
    String? sellerName,
    String? sellerPhone,
    String? sellerEmail,
    String? sellerCity,
    String? time,
    String? description,
    String? sellerId,
    List<String>? imageUrls,
    Uint8List? localImageBytes,
    List<Uint8List>? galleryBytes,
    Map<String, String>? details,
    bool? promoted,
  }) {
    return Listing(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      price: price ?? this.price,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      sellerName: sellerName ?? this.sellerName,
      sellerPhone: sellerPhone ?? this.sellerPhone,
      sellerEmail: sellerEmail ?? this.sellerEmail,
      sellerCity: sellerCity ?? this.sellerCity,
      time: time ?? this.time,
      description: description ?? this.description,
      sellerId: sellerId ?? this.sellerId,
      imageUrls: imageUrls ?? this.imageUrls,
      localImageBytes: localImageBytes ?? this.localImageBytes,
      galleryBytes: galleryBytes ?? this.galleryBytes,
      details: details ?? this.details,
      promoted: promoted ?? this.promoted,
    );
  }
}
