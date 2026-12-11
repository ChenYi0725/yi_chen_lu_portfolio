import 'package:flutter/material.dart';
import 'portfolio_image.dart';
import '../../utils/image_url.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yi_chen_lu_protfolio/controller/carousel_controller.dart';

class CarouselDisplayImage extends StatelessWidget {
  const CarouselDisplayImage({
    super.key,
    required this.displayImageWidth,
    required this.displayImageHeight,
    required this.provider,
    required this.arrowTapArea,
  });
  final double displayImageWidth;
  final double displayImageHeight;
  final CarouselProvider provider;
  final double arrowTapArea;
  @override
  Widget build(BuildContext context) {
    if (provider.images.isEmpty) {
      return Center(
        child: Text(
          'up coming',
          style: GoogleFonts.reemKufi(color: Colors.white, fontSize: 48),
        ),
      );
    }
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 3000),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              );
            },
            child: SizedBox(
              width: displayImageWidth,
              height: displayImageHeight,
              child: ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: PortfolioImage(
                    url: imageUrlFor(provider.currentImage, ImageUsage.content),
                    fullResolution: true,
                    priority: true,
                    width: displayImageWidth,
                    onTapPosition: (x, width) {
                      if (x < arrowTapArea) {
                        provider.goToPrevious();
                      } else if (x > width - arrowTapArea) {
                        provider.goToNext();
                      }
                    },
                    key: ValueKey(provider.currentImage),
                    height: displayImageHeight,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
