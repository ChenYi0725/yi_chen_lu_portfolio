/// Requested source-image widths, independent of the image hosting provider.
enum ImageUsage {
  homeCover(1920),
  projectCover(1200),
  content(1920),
  thumbnail(400),
  about(1600);

  const ImageUsage(this.width);

  final int width;
}

/// Keep the sheet URL unchanged in the data model and size it at display time.
/// The image server must support the `width` query parameter to resize bytes.
String imageUrlFor(String source, ImageUsage usage) {
  final url = source.trim();
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !uri.hasAuthority ||
      (uri.scheme != 'http' && uri.scheme != 'https')) {
    return url;
  }

  return uri
      .replace(
        queryParameters: <String, dynamic>{
          ...uri.queryParametersAll,
          'width': usage.width.toString(),
        },
      )
      .toString();
}
