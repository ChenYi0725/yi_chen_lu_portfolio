import 'package:flutter_test/flutter_test.dart';
import 'package:yi_chen_lu_protfolio/controller/carousel_controller.dart';

void main() {
  test('empty carousel can be read and navigated safely', () {
    final provider = CarouselProvider([]);
    addTearDown(provider.dispose);
    provider.goToNext();
    provider.goToPrevious();
    provider.goToIndex(0);
    expect(provider.currentImage, isEmpty);
  });

  test('single image stays selected and invalid indices are ignored', () {
    final provider = CarouselProvider(['cover.jpg']);
    addTearDown(provider.dispose);
    provider.goToNext();
    provider.goToPrevious();
    provider.goToIndex(1);
    provider.goToIndex(-1);
    expect(provider.currentIndex, 0);
    expect(provider.currentImage, 'cover.jpg');
  });
}
