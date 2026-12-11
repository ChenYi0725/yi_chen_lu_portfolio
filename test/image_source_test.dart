import 'package:flutter_test/flutter_test.dart';
import 'package:yi_chen_lu_protfolio/component/photo/image_source.dart';
import 'package:yi_chen_lu_protfolio/utils/image_url.dart';

void main() {
  test('list chooses a real thumbnail before making a request', () {
    expect(imageSource('original.jpg', ' small.jpg ', false), 'small.jpg');
  });
  test('expanded image always chooses the original', () {
    expect(imageSource('original.jpg', 'small.jpg', true), 'original.jpg');
  });
  test('missing thumbnail falls back directly to original', () {
    expect(imageSource('original.jpg', null, false), 'original.jpg');
    expect(imageSource('original.jpg', '  ', false), 'original.jpg');
    expect(imageSource('', null, false), '');
  });

  test('thumbnail selection and fallback keep the requested usage width', () {
    const original = 'https://images.example/photo.jpg?width=2000&quality=80';
    const thumbnail = 'https://other.example/small.jpg?width=800';
    final sizedOriginal = imageUrlFor(original, ImageUsage.thumbnail);
    final sizedThumbnail = imageUrlFor(thumbnail, ImageUsage.thumbnail);
    final selected = Uri.parse(
      imageSource(sizedOriginal, sizedThumbnail, false),
    );
    expect(selected.host, 'other.example');
    expect(selected.queryParameters['width'], '400');

    final fallback = Uri.parse(imageSource(sizedOriginal, '', false));
    expect(fallback.host, 'images.example');
    expect(fallback.queryParameters['width'], '400');
    expect(fallback.queryParameters['quality'], '80');

    final expanded = Uri.parse(
      imageSource(
        imageUrlFor(original, ImageUsage.content),
        sizedThumbnail,
        true,
      ),
    );
    expect(expanded.host, 'images.example');
    expect(expanded.queryParameters['width'], '1920');
  });
}
