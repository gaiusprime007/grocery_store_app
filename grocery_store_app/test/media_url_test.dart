import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/constants/api_constants.dart';
import 'package:grocery_store_app/core/utils/media_url.dart';

void main() {
  test('a stored relative upload resolves against the API base', () {
    // Uploads are saved as "/uploads/<key>" precisely so they are not tied to
    // whatever host the server had at upload time.
    expect(
      resolveMediaUrl('/uploads/abc.jpg'),
      '${ApiConstants.baseUrl}/uploads/abc.jpg',
    );
  });

  test('absolute URLs are left alone', () {
    const wiki = 'https://thumb.wikimedia.org/x/y.jpg';
    expect(resolveMediaUrl(wiki), wiki);
    expect(
      resolveMediaUrl('http://cdn.example/z.mp4'),
      'http://cdn.example/z.mp4',
    );
  });

  test('handles a key with no leading slash', () {
    expect(
      resolveMediaUrl('uploads/abc.jpg'),
      '${ApiConstants.baseUrl}/uploads/abc.jpg',
    );
  });

  test('null and empty stay null', () {
    expect(resolveMediaUrl(null), isNull);
    expect(resolveMediaUrl('   '), isNull);
  });
}
