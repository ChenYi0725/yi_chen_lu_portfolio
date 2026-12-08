import 'package:flutter/material.dart';
import 'image_source.dart';

class PortfolioImage extends StatelessWidget {
  const PortfolioImage({
    super.key,
    required this.url,
    this.thumbnailUrl,
    this.fullResolution = false,
    this.priority = false,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alt = '',
    this.hoverTitle,
    this.onTap,
    this.onTapPosition,
    this.selected = false,
  });
  final String url;
  final String? thumbnailUrl;
  final bool fullResolution, priority;
  final bool selected;
  final BoxFit fit;
  final double? width, height;
  final String alt;
  final String? hoverTitle;
  final VoidCallback? onTap;
  final void Function(double x, double width)? onTapPosition;

  @override
  Widget build(BuildContext context) {
    final source = imageSource(url, thumbnailUrl, fullResolution);
    return SizedBox(
      width: width,
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) => GestureDetector(
          onTapUp: (details) {
            onTap?.call();
            onTapPosition?.call(details.localPosition.dx, constraints.maxWidth);
          },
          child: source.isEmpty
              ? const Center(
                  child: Text(
                    'up coming',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                )
              : Image.network(
                  source,
                  fit: fit,
                  semanticLabel: alt,
                  errorBuilder: (_, error, stack) => source != url
                      ? Image.network(
                          url,
                          fit: fit,
                          errorBuilder: (_, error, stack) =>
                              const Icon(Icons.broken_image_outlined),
                        )
                      : const Icon(Icons.broken_image_outlined),
                ),
        ),
      ),
    );
  }
}
