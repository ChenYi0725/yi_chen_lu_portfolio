class Photo {
  final String coverImagePath;
  final String? coverThumbnailUrl;
  final List<String> contentThumbnails;
  final String title;
  final String description;

  final List<String> contentImages;

  final String? url;

  Photo({
    required this.coverImagePath,
    this.coverThumbnailUrl,
    this.contentThumbnails = const [],
    required this.title,
    required this.description,
    List<String>? contentImages,
    this.url,
  }) : contentImages = contentImages ?? [];
}
