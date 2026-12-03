import '../../constants/api_constants.dart';

/// Resolves a media URL that may be stored relative.
///
/// Uploads are stored as `/uploads/<key>` rather than an absolute URL, because
/// an absolute one bakes in whatever host the server had at upload time —
/// every existing file was saved as `http://localhost:4000/...`, which a phone
/// resolves to *itself*, so none of them ever loaded on a device.
///
/// Anything already absolute (the Wikipedia product photos, an S3 or CDN URL)
/// is returned untouched.
String? resolveMediaUrl(String? url) {
  if (url == null) return null;
  final u = url.trim();
  if (u.isEmpty) return null;
  if (u.startsWith('http://') || u.startsWith('https://')) return u;

  final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/$'), '');
  return u.startsWith('/') ? '$base$u' : '$base/$u';
}
