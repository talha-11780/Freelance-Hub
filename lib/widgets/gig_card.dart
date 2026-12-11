import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'gig_image.dart';

class GigCard extends StatelessWidget {
  final String title, seller;
  final String? image;
  final Uint8List? imageBytes;
  final int price;
  final double rating;
  final VoidCallback? onTap;
  final String? heroTag;

  const GigCard({
    super.key,
    required this.title,
    required this.seller,
    this.image,
    this.imageBytes,
    required this.price,
    required this.rating,
    this.onTap,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: heroTag == null
                    ? GigImage(
                        assetPath: image,
                        imageBytes: imageBytes,
                        width: 80,
                        height: 80,
                      )
                    : Hero(
                        tag: heroTag!,
                        child: GigImage(
                          assetPath: image,
                          imageBytes: imageBytes,
                          width: 80,
                          height: 80,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.person, size: 16),
                        const SizedBox(width: 4),
                        Text(seller),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        Text(' $rating'),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                '\$$price',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
