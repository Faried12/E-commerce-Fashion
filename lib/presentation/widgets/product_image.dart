import 'dart:io';

import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.shopping_bag,
    this.borderRadius,
  });

  final String imageUrl;
  final BoxFit fit;
  final IconData placeholderIcon;
  final BorderRadius? borderRadius;

  bool get _isNetwork => imageUrl.startsWith('http');

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _placeholder();
    }
    final imageWidget = _isNetwork
        ? Image.network(
            imageUrl,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _placeholder(),
          )
        : Image.file(
            File(imageUrl),
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _placeholder(),
          );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _placeholder() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(
        placeholderIcon,
        size: 40,
        color: Colors.grey,
      ),
    );
  }
}


