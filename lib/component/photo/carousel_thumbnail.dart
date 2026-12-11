import 'dart:math';
import 'portfolio_image.dart';
import '../../utils/image_url.dart';
import 'package:flutter/material.dart';
import '../../controller/carousel_controller.dart';

class CarouselThumbnail extends StatelessWidget {
  final List<String> imageList;
  final List<String> thumbnailList;
  final CarouselProvider provider;
  final double thumbnailWidth;
  final double thumbnailHeight;
  final double screenWidth;

  const CarouselThumbnail({
    super.key,
    required this.imageList,
    this.thumbnailList = const [],
    required this.thumbnailWidth,
    required this.thumbnailHeight,
    required this.screenWidth,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        // height: thumbnailHeight * 1.5,
        // width: thumbnailWidth * 6.5, // 5 thumbnails + 2 arrows with spacing
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black26),
            BoxShadow(
              color: Colors.grey[700]!,
              blurRadius: 5,
              spreadRadius: -5.0,
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _arrowButton(left: true, onTap: provider.goToPrevious),
              SizedBox(
                width: min(4 * thumbnailWidth, screenWidth),
                height: thumbnailHeight,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  scrollDirection: Axis.horizontal,
                  itemCount: 4,
                  itemBuilder: (context, i) {
                    int index;

                    if (provider.currentIndex <= 1) {
                      index = i;
                    } else if (provider.currentIndex >= imageList.length - 2) {
                      index = imageList.length - 4 + i;
                    } else {
                      index = provider.currentIndex - 1 + i;
                    }

                    if (index < 0 || index >= imageList.length) {
                      return SizedBox(width: thumbnailWidth);
                    }

                    return Container(
                      width: thumbnailWidth,
                      height: thumbnailHeight,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                      child: PortfolioImage(
                        url: imageUrlFor(
                          imageList[index],
                          ImageUsage.thumbnail,
                        ),
                        thumbnailUrl: index < thumbnailList.length
                            ? imageUrlFor(
                                thumbnailList[index],
                                ImageUsage.thumbnail,
                              )
                            : null,
                        onTap: () => provider.goToIndex(index),
                        selected: index == provider.currentIndex,
                        width: thumbnailWidth,
                        height: thumbnailHeight,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),
              _arrowButton(left: false, onTap: provider.goToNext),
            ],
          ),
        ),
      ),
    );
  }

  Widget _arrowButton({required bool left, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: thumbnailHeight,
        color: Colors.black12,
        child: Icon(
          left ? Icons.arrow_back_ios_new : Icons.arrow_forward_ios,
          color: Colors.grey,
        ),
      ),
    );
  }
}
