import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../models/gig.dart';
import '../widgets/gig_image.dart';

class DetailScreen extends StatelessWidget {
  final Gig? gig;
  final String? title;
  final String? seller;
  final String? image;
  final String? category;
  final int? price;
  final double? rating;
  final int? deliveryDays;
  final String? description;
  final Future<void> Function()? onEdit;
  final Future<void> Function()? onDelete;

  const DetailScreen({
    super.key,
    this.gig,
    this.title,
    this.seller,
    this.image,
    this.category,
    this.price,
    this.rating,
    this.deliveryDays,
    this.description,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final gigTitle = gig?.title ?? title ?? '';
    final gigSeller = gig?.seller ?? seller ?? '';
    final gigImage = gig?.image ?? image ?? '';
    final gigImageBytes = gig?.imageBytes;
    final gigCategory = gig?.category ?? category ?? '';
    final gigPrice = gig?.price ?? price ?? 0;
    final gigRating = gig?.rating ?? rating ?? 0;
    final gigDeliveryDays = gig?.deliveryDays ?? deliveryDays ?? 1;
    final gigDescription = gig?.description ?? description ?? '';
    final heroTag = gig == null ? null : 'gig-image-${gig!.title}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Gig Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heroTag == null
                ? GigImage(
                    assetPath: gigImage,
                    imageBytes: gigImageBytes,
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                  )
                : Hero(
                    tag: heroTag,
                    child: GigImage(
                      assetPath: gigImage,
                      imageBytes: gigImageBytes,
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                    ),
                  ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gigTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person),
                      const SizedBox(width: 6),
                      Text(gigSeller),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber),
                      Text(' $gigRating'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.attach_money),
                          Text('$gigPrice'),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.category),
                          Text(' $gigCategory'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Delivery: $gigDeliveryDays day(s)'),
                  if (gigDescription.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(gigDescription, style: const TextStyle(fontSize: 16)),
                  ],
                  const SizedBox(height: 24),
                  if (onEdit != null) ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Gig'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onDelete == null
                          ? () {}
                          : () async {
                              try {
                                await onDelete!();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Gig deleted'),
                                    ),
                                  );
                                  Navigator.pop(context);
                                }
                              } on FirebaseException catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        error.message ?? 'Could not delete the gig. Please try again.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: Icon(
                        onDelete == null ? Icons.shopping_cart : Icons.delete,
                      ),
                      label: Text(onDelete == null ? 'Hire Now' : 'Delete Gig'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
