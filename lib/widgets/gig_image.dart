import 'dart:typed_data';

import 'package:flutter/material.dart';

class GigImage extends StatelessWidget {
  final String? assetPath;
  final Uint8List? imageBytes;
  final double? width;
  final double? height;
  final BoxFit fit;

  const GigImage({
    super.key,
    this.assetPath,
    this.imageBytes,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return Image.memory(imageBytes!, width: width, height: height, fit: fit);
    }

    if (assetPath != null && assetPath!.isNotEmpty) {
      return Image.asset(assetPath!, width: width, height: height, fit: fit);
    }

    final placeholder = Container(
      width: width,
      height: height,
      color: const Color(0xFFE0F2F1),
      alignment: Alignment.center,
      child: const Icon(Icons.work_outline, size: 40, color: Colors.teal),
    );

    return Semantics(
      label: 'Default gig image',
      child: height == null
          ? AspectRatio(aspectRatio: 16 / 9, child: placeholder)
          : placeholder,
    );
  }
}
