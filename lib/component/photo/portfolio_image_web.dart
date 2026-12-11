import 'dart:js_interop';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import 'image_source.dart';
import 'upcoming_placeholder.dart';

/// A real DOM image: browser caching, cross-origin display and native menus.
class PortfolioImage extends StatefulWidget {
  const PortfolioImage({
    super.key,
    required this.url,
    this.thumbnailUrl,
    this.fullResolution = false,
    this.priority = false,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alt = '',
    this.hoverTitle,
    this.onTap,
    this.onTapPosition,
    this.selected = false,
  });
  final String url;
  final String? thumbnailUrl;
  final bool fullResolution, priority;
  final bool selected;
  final BoxFit fit;
  final double? width, height;
  final String alt;
  final String? hoverTitle;
  final VoidCallback? onTap;
  final void Function(double x, double width)? onTapPosition;
  @override
  State<PortfolioImage> createState() => _PortfolioImageState();
}

class _PortfolioImageState extends State<PortfolioImage> {
  web.IntersectionObserver? _observer;
  web.ResizeObserver? _placeholderObserver;
  web.HTMLDivElement? _root;
  final List<(web.EventTarget, String, JSFunction)> _listeners = [];

  void _listen(
    web.EventTarget target,
    String type,
    void Function(web.Event) fn,
  ) {
    final listener = fn.toJS;
    target.addEventListener(type, listener);
    _listeners.add((target, type, listener));
  }

  void _clean() {
    _observer?.disconnect();
    _observer = null;
    _placeholderObserver?.disconnect();
    _placeholderObserver = null;
    for (final (target, type, listener) in _listeners) {
      target.removeEventListener(type, listener);
    }
    _listeners.clear();
  }

  @override
  void didUpdateWidget(PortfolioImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_root != null &&
        (oldWidget.url != widget.url ||
            oldWidget.thumbnailUrl != widget.thumbnailUrl ||
            oldWidget.fullResolution != widget.fullResolution ||
            oldWidget.priority != widget.priority ||
            oldWidget.fit != widget.fit ||
            oldWidget.alt != widget.alt ||
            oldWidget.hoverTitle != widget.hoverTitle)) {
      _populate(_root!);
    }
    if (_root != null) {
      final image = _root!.querySelector('img') as web.HTMLImageElement?;
      image?.style.outline = widget.selected ? '2px solid grey' : 'none';
    }
  }

  void _populate(web.HTMLDivElement root) {
    _clean();
    root.textContent = '';
    root.style.cssText =
        'width:100%;height:100%;position:relative;overflow:hidden;'
        'color:white;display:flex;align-items:center;justify-content:center;';
    final source = imageSource(
      widget.url,
      widget.thumbnailUrl,
      widget.fullResolution,
    );
    root.style.backgroundColor = source.isEmpty ? '#616161' : 'transparent';
    final status = web.HTMLSpanElement()
      ..textContent = source.isEmpty ? upcomingLabel : '';
    status.style.cssText =
        'pointer-events:none;font:24px "Reem Kufi",sans-serif;';
    root.append(status);
    if (source.isEmpty) {
      status.style.whiteSpace = 'nowrap';
      status.style.flexShrink = '0';
      status.style.lineHeight = '1';
      void fitPlaceholder() {
        if (root.clientWidth <= 0 || root.clientHeight <= 0) return;
        status.style.fontSize = '100px';
        final textWidth = status.offsetWidth;
        final textHeight = status.offsetHeight;
        if (textWidth <= 0 || textHeight <= 0) return;
        final available = 1 - upcomingPaddingFraction * 2;
        final scale = math.min(
          root.clientWidth * available / textWidth,
          root.clientHeight * available / textHeight,
        );
        status.style.fontSize = '${100 * scale}px';
      }

      _placeholderObserver = web.ResizeObserver(
        ((
              JSArray<web.ResizeObserverEntry> entries,
              web.ResizeObserver observer,
            ) {
              fitPlaceholder();
            })
            .toJS,
      )..observe(root);
      _listen(web.document.fonts, 'loadingdone', (_) => fitPlaceholder());
      fitPlaceholder();
    }
    if (source.isNotEmpty) {
      final img = web.HTMLImageElement()..alt = widget.alt;
      img.setAttribute('data-portfolio-image', 'true');
      img.setAttribute('decoding', 'async');
      img.setAttribute('fetchpriority', widget.priority ? 'high' : 'auto');
      img.style.cssText =
          'position:absolute;top:0;left:0;width:100%;height:100%;display:block;'
          'object-fit:${widget.fit == BoxFit.cover ? 'cover' : 'contain'};object-position:center;';
      if (widget.fit == BoxFit.fitWidth) img.style.height = 'auto';
      img.style.outline = widget.selected ? '2px solid grey' : 'none';
      img.style.outlineOffset = '-2px';
      // Deliberately omit crossorigin: displaying and saving an external image
      // does not require permission to read its pixels through a canvas.
      _listen(img, 'error', (_) {
        final original = widget.url.trim();
        if (img.getAttribute('src') != original && original.isNotEmpty) {
          img.src = original;
        } else {
          img.style.visibility = 'hidden';
          status.textContent = '▧';
        }
      });
      root.append(img);
      void load() {
        if (!img.hasAttribute('src')) img.src = source;
        _observer?.disconnect();
      }

      if (widget.priority) {
        load();
      } else {
        // No src is assigned until near the viewport, including cached rows.
        _observer = web.IntersectionObserver(
          ((
                JSArray<web.IntersectionObserverEntry> entries,
                web.IntersectionObserver observer,
              ) {
                if (entries.toDart.any((entry) => entry.isIntersecting)) load();
              })
              .toJS,
          web.IntersectionObserverInit(rootMargin: '240px'),
        );
        _observer!.observe(root);
      }
    }
    if (widget.hoverTitle != null) {
      final overlay = web.HTMLDivElement()..textContent = widget.hoverTitle!;
      overlay.style.cssText =
          'position:absolute;inset:0;display:flex;align-items:center;'
          'justify-content:center;text-align:center;background:rgba(0,0,0,.6);'
          'color:white;font:24px "Reem Kufi",sans-serif;pointer-events:none;'
          'opacity:0;transition:opacity 300ms,transform 300ms;';
      root.append(overlay);
      String direction(web.Event event) {
        final e = event as web.MouseEvent;
        final r = root.getBoundingClientRect();
        final x = (e.clientX - r.left - r.width / 2) / r.width;
        final y = (e.clientY - r.top - r.height / 2) / r.height;
        return x.abs() > y.abs()
            ? 'translateX(${x < 0 ? -100 : 100}%)'
            : 'translateY(${y < 0 ? -100 : 100}%)';
      }

      _listen(root, 'mouseenter', (e) {
        overlay.style.transition = 'none';
        overlay.style.transform = direction(e);
        overlay.getBoundingClientRect();
        overlay.style.transition = 'opacity 300ms,transform 300ms';
        overlay.style.opacity = '1';
        overlay.style.transform = 'translate(0,0)';
      });
      _listen(root, 'mouseleave', (e) {
        overlay.style.opacity = '0';
        overlay.style.transform = direction(e);
      });
    }
    if (widget.onTap != null || widget.onTapPosition != null) {
      root.style.cursor = 'pointer';
      _listen(root, 'click', (event) {
        final e = event as web.MouseEvent;
        if (e.button != 0) return;
        widget.onTap?.call();
        final r = root.getBoundingClientRect();
        widget.onTapPosition?.call(e.clientX - r.left, r.width);
      });
    }
    // Never preventDefault on contextmenu: the target remains the actual img.
  }

  @override
  void dispose() {
    _clean();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    height: widget.height,
    child: HtmlElementView.fromTagName(
      tagName: 'div',
      onElementCreated: (element) {
        _root = element as web.HTMLDivElement;
        _populate(_root!);
      },
    ),
  );
}
