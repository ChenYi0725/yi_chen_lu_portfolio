import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controller/photo_expansion_controller.dart';
import '../../model/photo_model.dart';
import '../../provider/responsive_provider.dart';
import 'animated_photo.dart';
import 'photo_detail.dart';
import 'package:url_launcher/url_launcher.dart';

class Gallery extends StatefulWidget {
  const Gallery({
    super.key,
    required this.photoList,
    this.initialExpandIndex,
    this.linksOnly = false,
  });

  final List<Photo> photoList;
  final int? initialExpandIndex;
  final bool linksOnly;

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> with TickerProviderStateMixin {
  late final PhotoExpansionController _controller;

  int _getImagePerRow() {
    final isMobile = context.read<ResponsiveProvider>().isMobile;
    return isMobile ? 2 : 3;
  }

  @override
  void initState() {
    super.initState();
    _controller = PhotoExpansionController();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });

    if (!widget.linksOnly && widget.initialExpandIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.toggle(
          index: widget.initialExpandIndex!,
          row:
              widget.initialExpandIndex! ~/
              _getImagePerRow() *
              _getImagePerRow(),
        );
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imagePerRow = _getImagePerRow();

    return LayoutBuilder(
      builder: (context, constraints) {
        final constraintWidth = constraints.maxWidth;
        final paddingHorizontal = 8.0 * (imagePerRow + 1) * 2;
        final photoWidth = (constraintWidth - paddingHorizontal) / imagePerRow;
        final photoHeight = photoWidth * 2 / imagePerRow;

        final rowCount = (widget.photoList.length / imagePerRow).ceil();

        return ListView.builder(
          itemCount: rowCount,
          itemBuilder: (context, rowIndex) {
            final i = rowIndex * imagePerRow;
            final rowItems = widget.photoList.sublist(
              i,
              (i + imagePerRow > widget.photoList.length)
                  ? widget.photoList.length
                  : i + imagePerRow,
            );

            // 圖片列
            final photoRow = Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(imagePerRow, (j) {
                  if (j >= rowItems.length) {
                    return const Expanded(child: SizedBox());
                  }

                  int actualIndex = i + j;
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      color: Colors.grey[700],
                      height: photoHeight,
                      width: photoWidth,
                      child: AnimatedPhoto(
                        photo: widget.photoList[actualIndex],
                        priority: rowIndex == 0,
                        onTap: () async {
                          final photo = widget.photoList[actualIndex];

                          if (photo.url != null && photo.url!.isNotEmpty) {
                            final uri = Uri.parse(photo.url!);

                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                              webOnlyWindowName: '_self',
                            );

                            return;
                          }

                          if (!widget.linksOnly) {
                            _controller.toggle(index: actualIndex, row: i);
                          }
                        },
                      ),
                    ),
                  );
                }),
              ),
            );

            // 展開 detail
            final tappedIndexInRow = _controller.expandedIndex != null
                ? _controller.expandedIndex! - i
                : 0;
            final shouldShowDetail =
                _controller.expandedIndex != null &&
                _controller.expandedIndex! >= i &&
                _controller.expandedIndex! < i + imagePerRow;

            final detail = Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: shouldShowDetail
                    ? SingleChildScrollView(
                        child: PhotoDetail(
                          photo: widget.photoList[_controller.expandedIndex!],
                          indicatorOffset:
                              tappedIndexInRow * photoWidth +
                              photoWidth / 2 -
                              10,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            );

            return Column(children: [photoRow, detail]);
          },
        );
      },
    );
  }
}

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
