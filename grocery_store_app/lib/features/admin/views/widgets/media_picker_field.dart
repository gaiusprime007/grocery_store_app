import 'dart:io';
import '../../../../core/theme/theme_x.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../constants/app_colors.dart';
import '../../../../core/di/locator.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../models/products/product_media_model.dart';
import '../../data/media_repository.dart';
import 'video_preview_screen.dart';

/// Server-side caps, mirrored here so we can reject before spending the
/// user's data allowance on an upload that would bounce. Keep in sync with
/// MAX_IMAGE_MB / MAX_VIDEO_MB in the backend .env.
const _maxImageBytes = 10 * 1024 * 1024;
const _maxVideoBytes = 50 * 1024 * 1024;
const _maxVideoDuration = Duration(seconds: 60);
const _maxItems = 12;

/// Product gallery editor: capture from camera, pick multiple images from the
/// gallery, or attach a short video. Uploads immediately on selection so the
/// product form only ever submits already-hosted URLs.
///
/// The first image is used as the product's cover.
class MediaPickerField extends StatefulWidget {
  const MediaPickerField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final List<ProductMediaModel> value;
  final ValueChanged<List<ProductMediaModel>> onChanged;

  @override
  State<MediaPickerField> createState() => _MediaPickerFieldState();
}

class _MediaPickerFieldState extends State<MediaPickerField> {
  final _picker = ImagePicker();
  bool _busy = false;

  List<ProductMediaModel> get _items => widget.value;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  int get _remaining => _maxItems - _items.length;

  Future<void> _pickImages({required ImageSource source}) async {
    if (_remaining <= 0)
      return _snack('You can attach up to $_maxItems files.');
    try {
      final List<XFile> picked;
      if (source == ImageSource.camera) {
        final shot = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 2000,
        );
        picked = shot == null ? [] : [shot];
      } else {
        picked = await _picker.pickMultiImage(imageQuality: 85, maxWidth: 2000);
      }
      if (picked.isEmpty) return;

      final files = <File>[];
      for (final x in picked.take(_remaining)) {
        final f = File(x.path);
        if (await f.length() > _maxImageBytes) {
          _snack('"${x.name}" is over 10MB and was skipped.');
          continue;
        }
        files.add(f);
      }
      if (picked.length > _remaining) {
        _snack(
          'Only the first $_remaining file(s) were added — $_maxItems max.',
        );
      }
      await _upload(files);
    } catch (e) {
      _snack(
        'Could not open ${source == ImageSource.camera ? 'the camera' : 'your photos'}.',
      );
    }
  }

  Future<void> _pickVideo({required ImageSource source}) async {
    if (_remaining <= 0)
      return _snack('You can attach up to $_maxItems files.');
    try {
      final shot = await _picker.pickVideo(
        source: source,
        maxDuration: _maxVideoDuration,
      );
      if (shot == null) return;

      final f = File(shot.path);
      final size = await f.length();
      if (size > _maxVideoBytes) {
        return _snack(
          'That clip is ${(size / 1024 / 1024).toStringAsFixed(0)}MB — videos must be under 50MB. '
          'Try a shorter clip.',
        );
      }
      await _upload([f]);
    } catch (e) {
      _snack('Could not attach that video.');
    }
  }

  Future<void> _upload(List<File> files) async {
    if (files.isEmpty) return;
    setState(() => _busy = true);
    try {
      final result = await sl<MediaRepository>().upload(files);
      if (result.hasRejections) {
        _snack(result.rejected.first.reason);
      }
      if (result.uploaded.isNotEmpty) {
        widget.onChanged([..._items, ...result.uploaded]);
      }
    } catch (e) {
      _snack('Upload failed. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _remove(int index) {
    final next = [..._items]..removeAt(index);
    widget.onChanged(next);
  }

  /// Promote an item to first position — the first image becomes the cover.
  void _makeCover(int index) {
    if (index == 0) return;
    final next = [..._items];
    next.insert(0, next.removeAt(index));
    widget.onChanged(next);
  }

  void _openSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            _sourceTile(
              sheetCtx,
              Icons.photo_camera_outlined,
              'Take a photo',
              () => _pickImages(source: ImageSource.camera),
            ),
            _sourceTile(
              sheetCtx,
              Icons.photo_library_outlined,
              'Choose photos',
              () => _pickImages(source: ImageSource.gallery),
              subtitle: 'Select several at once',
            ),
            const Divider(height: 1, indent: 20, endIndent: 20),
            _sourceTile(
              sheetCtx,
              Icons.videocam_outlined,
              'Record a video',
              () => _pickVideo(source: ImageSource.camera),
              subtitle: 'Up to 60 seconds',
            ),
            _sourceTile(
              sheetCtx,
              Icons.video_library_outlined,
              'Choose a video',
              () => _pickVideo(source: ImageSource.gallery),
              subtitle: 'Max 50MB',
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _sourceTile(
    BuildContext sheetCtx,
    IconData icon,
    String label,
    Future<void> Function() action, {
    String? subtitle,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: context.mint, shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.primaryDark, size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 15),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: TextStyle(color: context.textSecondary, fontSize: 12.5),
            ),
      onTap: () {
        Navigator.of(sheetCtx).pop();
        action();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Photos & video',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(width: 6),
            Text(
              '${_items.length}/$_maxItems',
              style: TextStyle(color: context.textSecondary, fontSize: 12.5),
            ),
            const Spacer(),
            if (_busy)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'The first photo is used as the cover image. Tap a tile to make it the cover.',
          style: TextStyle(color: context.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: _items.length + (_remaining > 0 ? 1 : 0),
          itemBuilder: (_, i) {
            if (i == _items.length) return _addTile();
            return _mediaTile(_items[i], i);
          },
        ),
      ],
    );
  }

  Widget _addTile() {
    return InkWell(
      onTap: _busy ? null : _openSourceSheet,
      borderRadius: BorderRadius.circular(14),
      child: DottedBorderBox(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              color: _busy ? context.textDisabled : AppColors.primary,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              _busy ? 'Uploading…' : 'Add',
              style: TextStyle(
                color: _busy ? context.textDisabled : AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mediaTile(ProductMediaModel m, int index) {
    final isCover = index == 0;
    return GestureDetector(
      onTap: () {
        if (m.isVideo) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => VideoPreviewScreen(url: m.url)),
          );
        } else {
          _makeCover(index);
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: m.isVideo && m.thumbnailUrl == null
                ? Container(
                    color: const Color(0xFF1B1B1B),
                    child: const Center(
                      child: Icon(
                        Icons.play_circle_outline,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  )
                : AppImage(url: m.previewUrl, fit: BoxFit.cover),
          ),
          if (m.isVideo)
            const Positioned(
              left: 6,
              bottom: 6,
              child: _Chip(icon: Icons.videocam, label: 'Video'),
            ),
          if (isCover && !m.isVideo)
            const Positioned(
              left: 6,
              bottom: 6,
              child: _Chip(icon: Icons.star, label: 'Cover'),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: () => _remove(index),
              customBorder: const CircleBorder(),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 11),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dashed "add" placeholder tile.
class DottedBorderBox extends StatelessWidget {
  const DottedBorderBox({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.mint.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryLight, width: 1.4),
      ),
      child: child,
    );
  }
}
