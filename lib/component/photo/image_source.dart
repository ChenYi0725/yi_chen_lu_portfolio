/// Select a real thumbnail URL before any network request is made.
String imageSource(String original, String? thumbnail, bool fullResolution) {
  final small = thumbnail?.trim() ?? '';
  return !fullResolution && small.isNotEmpty ? small : original.trim();
}
