import 'package:flutter/material.dart';
import '../../model/photo_model.dart';
import 'portfolio_image.dart';
import '../../utils/image_url.dart';

class AnimatedPhoto extends StatelessWidget {
  const AnimatedPhoto({
    super.key,
    required this.photo,
    this.onTap,
    this.priority = false,
  });
  final Photo photo;
  final VoidCallback? onTap;
  final bool priority;

  @override
  Widget build(BuildContext context) => PortfolioImage(
    url: imageUrlFor(photo.coverImagePath, ImageUsage.projectCover),
    thumbnailUrl: imageUrlFor(
      photo.coverThumbnailUrl ?? '',
      ImageUsage.projectCover,
    ),
    alt: photo.title,
    hoverTitle: photo.title,
    onTap: onTap,
    priority: priority,
    fit: BoxFit.cover,
  );
}
