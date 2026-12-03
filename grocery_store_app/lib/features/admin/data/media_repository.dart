import 'dart:io';

import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/products/product_media_model.dart';

/// Result of an upload batch — the server validates each file individually,
/// so a batch can partially succeed.
class MediaUploadResult {
  final List<ProductMediaModel> uploaded;

  /// Files the server refused, with a human-readable reason each.
  final List<({String name, String reason})> rejected;

  const MediaUploadResult({this.uploaded = const [], this.rejected = const []});

  bool get hasRejections => rejected.isNotEmpty;
}

/// Uploads product images/video to `POST /media/upload` (multipart).
class MediaRepository {
  MediaRepository({required this.api});

  final ApiClient api;

  /// Upload [files] in one multipart request. The server caps images at 10MB
  /// and video at 50MB and returns per-file rejections rather than failing
  /// the whole batch.
  Future<MediaUploadResult> upload(List<File> files) async {
    if (files.isEmpty) return const MediaUploadResult();

    final payload = <UploadFile>[];
    for (final f in files) {
      payload.add(await UploadFile.fromFile(fieldName: 'files', file: f));
    }

    final res = await api.post(path: ApiConstants.mediaUpload, files: payload);
    final body = res.asMap;

    final uploaded = (body['media'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ProductMediaModel.fromJson)
        .toList();

    final rejected = (body['rejected'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (r) => (
            name: (r['name'] ?? 'File').toString(),
            reason: (r['reason'] ?? 'Rejected').toString(),
          ),
        )
        .toList();

    return MediaUploadResult(uploaded: uploaded, rejected: rejected);
  }

  /// Delete a file that was uploaded but never attached to a saved product.
  Future<void> discard(String storageKey) =>
      api.delete(path: ApiConstants.mediaByKey(storageKey));
}
