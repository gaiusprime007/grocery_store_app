class HelperMethods {
  static String fullUrl(String? path) {
    if (path == null) return '';
    if (path.startsWith('http')) return path;
    return 'baseUrl/$path';
  }
}
