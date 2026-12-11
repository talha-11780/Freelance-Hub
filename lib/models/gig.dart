import 'dart:typed_data';

class Gig {
  final String title;
  final String seller;
  final String? image;
  final Uint8List? imageBytes;
  final String category;
  final int price;
  final double rating;

  const Gig({
    required this.title,
    required this.seller,
    this.image,
    this.imageBytes,
    required this.category,
    required this.price,
    required this.rating,
  });
}
