import 'package:flutter/material.dart';

/// Widget reutilizable para renderizar fotos de muebles (Camas, Colchones, Accesorios)
/// con manejo de carga, bordes redondeados y fallback offline en caso de no haber conexión.
class ProductImageWidget extends StatelessWidget {
  const ProductImageWidget({
    super.key,
    required this.imageUrl,
    this.width = 60,
    this.height = 60,
    this.borderRadius = 12,
    this.fallbackIcon = Icons.bed_rounded,
    this.heroTag,
  });

  final String imageUrl;
  final double width;
  final double height;
  final double borderRadius;
  final IconData fallbackIcon;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final imageContent = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4F1),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
        child: imageUrl.trim().isNotEmpty
            ? Image.network(
                imageUrl,
                width: width,
                height: height,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: width * 0.4,
                      height: width * 0.4,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                (loadingProgress.expectedTotalBytes ?? 1)
                            : null,
                        color: const Color(0xFF1B3B2B),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(
                      fallbackIcon,
                      size: width * 0.45,
                      color: const Color(0xFF4E7760),
                    ),
                  );
                },
              )
            : Center(
                child: Icon(
                  fallbackIcon,
                  size: width * 0.45,
                  color: const Color(0xFF4E7760),
                ),
              ),
      ),
    );

    if (heroTag != null && heroTag!.isNotEmpty) {
      return Hero(tag: heroTag!, child: imageContent);
    }
    return imageContent;
  }
}
