import 'package:flutter_test/flutter_test.dart';
import 'package:yi_chen_lu_protfolio/component/photo/image_source.dart';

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
}
