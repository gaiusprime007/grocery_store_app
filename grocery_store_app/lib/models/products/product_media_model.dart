import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';

enum MediaKind { image, video }

/// One entry in a product's gallery — an uploaded image or short video clip.
///
/// Two shapes flow through here:
///   • **uploaded** — returned by `POST /media/upload`, carries [storageKey]
///     so the backend can delete the underlying file later.
///   • **persisted** — returned inside a product's `media[]`, carries [id].
class ProductMediaModel extends Equatable {
  final String? id;
  final String url;
  final String? storageKey;
  final MediaKind kind;
  final String? thumbnailUrl;
  final int position;

  const ProductMediaModel({
    this.id,
    required this.url,
    this.storageKey,
    this.kind = MediaKind.image,
    this.thumbnailUrl,
    this.position = 0,
  });

  bool get isVideo => kind == MediaKind.video;

  /// Best image to show in a grid tile — videos fall back to their poster.
  String? get previewUrl => isVideo ? thumbnailUrl : url;

  factory ProductMediaModel.fromJson(Map<String, dynamic> json) {
    return ProductMediaModel(
      id: json['id']?.toString(),
      url: (json['url'] ?? '').toString(),
      storageKey: json['storage_key']?.toString() ?? json['key']?.toString(),
      kind: (json['kind']?.toString() == 'video') ? MediaKind.video : MediaKind.image,
      thumbnailUrl: json['thumbnail_url']?.toString(),
      position: asInt(json['position']) ?? 0,
    );
  }

  /// Body shape the product create/update endpoints expect.
  Map<String, dynamic> toJson() => {
    'url': url,
    if (storageKey != null) 'storage_key': storageKey,
    'kind': kind.name,
    if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
  };

  @override
  List<Object?> get props => [id, url, storageKey, kind, thumbnailUrl, position];
}
