import 'package:flutter_test/flutter_test.dart';
import 'package:yi_chen_lu_protfolio/utils/image_url.dart';

void main() {
  test('each display usage requests its designated source width', () {
    const expected = {
      ImageUsage.homeCover: '1920',
      ImageUsage.projectCover: '1200',
      ImageUsage.content: '1920',
      ImageUsage.thumbnail: '400',
      ImageUsage.about: '1600',
    };
    for (final entry in expected.entries) {
      final uri = Uri.parse(
        imageUrlFor('https://images.example.com/photo.jpg', entry.key),
      );
      expect(uri.queryParameters['width'], entry.value);
    }
  });

  test('replaces existing width and retains parameters and fragment', () {
    final uri = Uri.parse(
      imageUrlFor(
        'https://other-host.example/photo.jpg?quality=80&width=800&width=600&tag=a&tag=b#preview',
        ImageUsage.thumbnail,
      ),
    );
    expect(uri.queryParametersAll['width'], ['400']);
    expect(uri.queryParameters['quality'], '80');
    expect(uri.queryParametersAll['tag'], ['a', 'b']);
    expect(uri.fragment, 'preview');
  });

  test('preserves decoded query values and is safe to apply repeatedly', () {
    const source =
        'https://example.com/photo%20one.jpg?label=hello%20world&token=a%2Bb%26c';
    final resized = imageUrlFor(source, ImageUsage.content);
    final uri = Uri.parse(resized);
    expect(uri.queryParameters['label'], 'hello world');
    expect(uri.queryParameters['token'], 'a+b&c');
    expect(imageUrlFor(resized, ImageUsage.content), resized);
    expect(
      Uri.parse(
        imageUrlFor(resized, ImageUsage.thumbnail),
      ).queryParameters['width'],
      '400',
    );
  });

  test('empty, malformed and non-HTTP sources remain usable as before', () {
    for (final source in [
      '',
      '   ',
      'data:image/png;base64,abc',
      'blob:test',
      'assets/photo.jpg',
      'https://[invalid',
    ]) {
      expect(imageUrlFor(source, ImageUsage.about), source.trim());
    }
  });
}
