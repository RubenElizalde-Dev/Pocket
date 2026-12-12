Uri? websiteUri(String website) {
  final text = website.trim();
  if (text.isEmpty || text.contains(' ')) return null;
  final hasScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(text);
  final uri = Uri.tryParse(hasScheme ? text : 'https://$text');
  if (uri == null) return null;
  if (uri.scheme != 'https' && uri.scheme != 'http') return null;
  if (!uri.host.contains('.')) return null;
  return uri;
}
