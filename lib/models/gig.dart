import 'dart:convert';
import 'dart:typed_data';

class Gig {
  static const int maxStoredImageBytes = 512 * 1024;

  final String? id;
  final String title;
  final String seller;
  final String? image;
  final Uint8List? imageBytes;
  final String category;
  final int price;
  final double rating;
  final int deliveryDays;
  final String description;

  const Gig({
    this.id,
    required this.title,
    required this.seller,
    this.image,
    this.imageBytes,
    required this.category,
    required this.price,
    required this.rating,
    this.deliveryDays = 1,
    this.description = '',
  });

  Map<String, Object?> toMap({required String ownerId}) {
    if (imageBytes != null && imageBytes!.lengthInBytes > maxStoredImageBytes) {
      throw ArgumentError.value(
        imageBytes!.lengthInBytes,
        'imageBytes',
        'Gig images must be 512 KB or smaller.',
      );
    }

    return {
      'ownerId': ownerId,
      'title': title,
      'seller': seller,
      'image': image,
      'imageBase64': imageBytes == null ? null : base64Encode(imageBytes!),
      'category': category,
      'price': price,
      'rating': rating,
      'deliveryDays': deliveryDays,
      'description': description,
    };
  }

  factory Gig.fromMap(Map<String, dynamic> map, {required String id}) {
    final imageBase64 = map['imageBase64'] as String?;
    return Gig(
      id: id,
      title: map['title'] as String,
      seller: map['seller'] as String,
      image: map['image'] as String?,
      imageBytes: imageBase64 == null ? null : base64Decode(imageBase64),
      category: map['category'] as String,
      price: (map['price'] as num).toInt(),
      rating: (map['rating'] as num).toDouble(),
      deliveryDays: (map['deliveryDays'] as num?)?.toInt() ?? 1,
      description: map['description'] as String? ?? '',
    );
  }

  Gig copyWith({
    String? id,
    String? title,
    String? seller,
    String? image,
    Uint8List? imageBytes,
    String? category,
    int? price,
    double? rating,
    int? deliveryDays,
    String? description,
  }) {
    return Gig(
      id: id ?? this.id,
      title: title ?? this.title,
      seller: seller ?? this.seller,
      image: image ?? this.image,
      imageBytes: imageBytes ?? this.imageBytes,
      category: category ?? this.category,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      deliveryDays: deliveryDays ?? this.deliveryDays,
      description: description ?? this.description,
    );
  }
}
