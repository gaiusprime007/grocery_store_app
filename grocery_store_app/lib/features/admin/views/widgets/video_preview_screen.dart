import 'package:flutter/material.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/theme/theme_x.dart';
import 'package:video_player/video_player.dart';

import '../../../../constants/app_colors.dart';

/// Inline playback for an uploaded product clip.
class VideoPreviewScreen extends StatefulWidget {
  const VideoPreviewScreen({super.key, required this.url});
  final String url;

  @override
  State<VideoPreviewScreen> createState() => _VideoPreviewScreenState();
}

class _VideoPreviewScreenState extends State<VideoPreviewScreen> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final c = VideoPlayerController.networkUrl(
        Uri.parse(resolveMediaUrl(widget.url) ?? widget.url),
      );
      await c.initialize();
      await c.setLooping(true);
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _controller = c);
      await c.play();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: context.surface,
        elevation: 0,
        title: const Text('Product video'),
      ),
      body: Center(
        child: _failed
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  "This video couldn't be played.",
                  style: TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              )
            : c == null
            ? const CircularProgressIndicator(color: Colors.white)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AspectRatio(
                    aspectRatio: c.value.aspectRatio == 0
                        ? 16 / 9
                        : c.value.aspectRatio,
                    child: VideoPlayer(c),
                  ),
                  const SizedBox(height: 12),
                  VideoProgressIndicator(
                    c,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(
                      playedColor: AppColors.primary,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                  ),
                  IconButton(
                    iconSize: 44,
                    color: context.surface,
                    icon: Icon(
                      c.value.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_fill,
                    ),
                    onPressed: () => setState(
                      () => c.value.isPlaying ? c.pause() : c.play(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
