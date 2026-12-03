import 'package:flutter/material.dart';
import '../utils/media_url.dart';
import 'package:video_player/video_player.dart';

import '../../constants/app_colors.dart';
import '../../models/products/product_media_model.dart';
import '../theme/theme_x.dart';
import 'app_widgets.dart';

/// A product's gallery: swipeable, mixing images and video in one strip.
///
/// Both apps showed a single `image_url` while products could already carry
/// several media items, so everything after the first was invisible.
///
/// Videos are loaded lazily — only when their page is reached — so opening a
/// product doesn't spin up a decoder for clips the viewer may never scroll to.
class MediaCarousel extends StatefulWidget {
  const MediaCarousel({
    super.key,
    required this.media,
    this.fallbackUrl,
    this.aspectRatio = 16 / 10,
    this.borderRadius = 18,
  });

  final List<ProductMediaModel> media;

  /// Shown when the product has no media rows yet — older products only have
  /// the flat `image_url`.
  final String? fallbackUrl;

  final double aspectRatio;
  final double borderRadius;

  @override
  State<MediaCarousel> createState() => _MediaCarouselState();
}

class _MediaCarouselState extends State<MediaCarousel> {
  final _controller = PageController();
  int _index = 0;

  List<ProductMediaModel> get _items {
    if (widget.media.isNotEmpty) {
      final sorted = [...widget.media]
        ..sort((a, b) => a.position.compareTo(b.position));
      return sorted;
    }
    if (widget.fallbackUrl != null) {
      return [ProductMediaModel(url: widget.fallbackUrl!)];
    }
    return const [];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    if (items.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: AppImage(url: null, fit: BoxFit.cover),
        ),
      );
    }

    // Two layouts, decided by the space we're given.
    //
    // Where height is free (a scrolling page) the gallery takes its aspect
    // ratio and the thumbnail strip sits under it. Where height is fixed —
    // the collapsing app bar on product details — that same Column wanted
    // ratio + 68px of strip and overflowed the bottom. There the gallery
    // gives way instead: it shrinks to whatever is left once the strip has
    // its room, and the strip is only dropped when there isn't room for both.
    const stripHeight = 68.0; // 58 strip + 10 gap
    const minGallery = 90.0;

    final thumbs = items.length > 1
        ? _Thumbnails(
            items: items,
            index: _index,
            onTap: (i) => _controller.animateToPage(
              i,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            ),
          )
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final gallery = ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: _gallery(items),
        );

        if (constraints.hasBoundedHeight) {
          final roomForStrip =
              thumbs != null &&
              constraints.maxHeight - stripHeight >= minGallery;

          if (!roomForStrip) {
            // The "2/5" counter still says there is more to swipe.
            return SizedBox.expand(child: gallery);
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(child: gallery),
              const SizedBox(height: 10),
              thumbs,
            ],
          );
        }

        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: _gallery(items),
              ),
            ),
            if (thumbs != null) ...[const SizedBox(height: 10), thumbs],
          ],
        );
      },
    );
  }

  /// The swipeable media itself, sized by whatever wraps it.
  Widget _gallery(List<ProductMediaModel> items) {
    return Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: items.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) {
            final m = items[i];
            return m.isVideo
                ? _VideoPage(media: m, active: i == _index)
                : AppImage(url: m.url, fit: BoxFit.cover);
          },
        ),

        // Position counter — more useful than dots once a product has
        // more than a handful of items.
        if (items.length > 1)
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_index + 1}/${items.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Thumbnail strip. Videos show their poster with a play badge, so the strip
/// makes clear which entries are clips before you swipe to them.
class _Thumbnails extends StatelessWidget {
  const _Thumbnails({
    required this.items,
    required this.index,
    required this.onTap,
  });

  final List<ProductMediaModel> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final m = items[i];
          final selected = i == index;
          return GestureDetector(
            onTap: () => onTap(i),
            child: Container(
              width: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? AppColors.primary : context.border,
                  width: selected ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(url: m.previewUrl, fit: BoxFit.cover),
                  if (m.isVideo)
                    Container(
                      color: Colors.black.withValues(alpha: 0.3),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One video page. Initialises only while it is the visible page, and pauses
/// as soon as it isn't.
class _VideoPage extends StatefulWidget {
  const _VideoPage({required this.media, required this.active});
  final ProductMediaModel media;
  final bool active;

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  VideoPlayerController? _c;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _init();
  }

  @override
  void didUpdateWidget(_VideoPage old) {
    super.didUpdateWidget(old);
    if (widget.active && _c == null) {
      _init();
    } else if (!widget.active) {
      _c?.pause();
    }
  }

  Future<void> _init() async {
    // Videos are stored relative too, so resolve before handing the URL to
    // the player — it has no notion of the API base.
    final resolved = resolveMediaUrl(widget.media.url);
    if (resolved == null) return;
    final uri = Uri.tryParse(resolved);
    if (uri == null) return;
    final c = VideoPlayerController.networkUrl(uri);
    _c = c;
    try {
      await c.initialize();
      await c.setLooping(true);
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      // A clip that won't load shouldn't take the page down — show its poster.
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;

    if (_failed || c == null || !_ready) {
      return Stack(
        fit: StackFit.expand,
        children: [
          AppImage(url: widget.media.previewUrl, fit: BoxFit.cover),
          if (!_failed)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        ],
      );
    }

    return GestureDetector(
      onTap: () => setState(() {
        c.value.isPlaying ? c.pause() : c.play();
      }),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: c.value.size.width,
              height: c.value.size.height,
              child: VideoPlayer(c),
            ),
          ),
          if (!c.value.isPlaying)
            Container(
              color: Colors.black.withValues(alpha: 0.25),
              child: const Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 54,
              ),
            ),
        ],
      ),
    );
  }
}
