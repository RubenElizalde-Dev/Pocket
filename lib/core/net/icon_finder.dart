import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

class IconCandidate {
  const IconCandidate({
    required this.bytes,
    required this.label,
    required this.width,
  });

  final Uint8List bytes;
  final String label;
  final int width;
}

class IconFinder {
  IconFinder({HttpClient? client}) : _client = client ?? HttpClient() {
    _client
      ..connectionTimeout = const Duration(seconds: 5)
      ..userAgent = 'Pocket';
  }

  static const iconSize = 128;
  static const guessedEndings = ['.com', '.app', '.io', '.net', '.com.mx'];
  static const _maxBytes = 1024 * 1024;
  static const _goodSize = 64;
  static const _minSize = 32;
  static const _storeMatches = 3;

  final HttpClient _client;

  static String normalize(String text) {
    const accents = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    return text
        .trim()
        .toLowerCase()
        .split('')
        .map((c) => accents[c] ?? c)
        .where((c) => RegExp('[a-z0-9]').hasMatch(c))
        .join();
  }

  static String? domainFrom(String website) {
    final text = website.trim().toLowerCase();
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    final host = uri?.host ?? '';
    if (!host.contains('.')) return null;
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  static List<String> guessDomains(String title) {
    final slug = normalize(title);
    if (slug.length < 2) return const [];
    return [for (final ending in guessedEndings) '$slug$ending'];
  }

  static List<String> domainsFor({
    required String title,
    required String website,
  }) {
    final domain = domainFrom(website);
    return domain != null ? [domain] : guessDomains(title);
  }

  static Uri? storeSearch(String title) {
    final name = title.trim();
    if (name.isEmpty) return null;
    return Uri.https('itunes.apple.com', '/search', {
      'term': name,
      'entity': 'software',
      'limit': '10',
      'country': 'mx',
    });
  }

  static int? matchScore(String title, String appName) {
    final wanted = normalize(title);
    final found = normalize(appName);
    if (wanted.isEmpty || found.isEmpty) return null;
    if (found == wanted) return 0;
    if (found.startsWith(wanted)) return 1;
    if (found.contains(wanted)) return 2;
    return null;
  }

  Future<IconCandidate?> find({
    required String title,
    required String website,
  }) async {
    return pickBest(await findAll(title: title, website: website));
  }

  static IconCandidate? pickBest(List<IconCandidate> candidates) {
    for (final c in candidates) {
      if (c.width >= _goodSize) return c;
    }
    return candidates.isEmpty ? null : candidates.first;
  }

  Future<List<IconCandidate>> findAll({
    required String title,
    required String website,
  }) async {
    final explicit = domainFrom(website) != null;
    final domainTasks = [
      for (final domain in domainsFor(title: title, website: website)) ...[
        _fromUrl(
          Uri.https('www.google.com', '/s2/favicons', {
            'domain': domain,
            'sz': '128',
          }),
          domain,
        ),
        if (explicit)
          _fromUrl(Uri.https(domain, '/apple-touch-icon.png'), domain),
        _fromUrl(Uri.https('icons.duckduckgo.com', '/ip3/$domain.ico'), domain),
      ],
    ];
    final storeTask = _fromStore(title);
    final tasks = explicit
        ? [...domainTasks.map(_asList), storeTask]
        : [storeTask, ...domainTasks.map(_asList)];

    final results = await Future.wait(tasks);
    final seen = <String>{};
    return [
      for (final group in results)
        for (final candidate in group)
          if (seen.add(base64.encode(candidate.bytes))) candidate,
    ];
  }

  void close() => _client.close(force: true);

  Future<List<IconCandidate>> _asList(Future<IconCandidate?> task) async {
    final candidate = await task;
    return candidate == null ? const [] : [candidate];
  }

  Future<IconCandidate?> _fromUrl(Uri url, String label) async {
    try {
      final bytes = await _download(url);
      if (bytes == null) return null;
      return await _normalize(bytes, label);
    } catch (_) {
      return null;
    }
  }

  Future<List<IconCandidate>> _fromStore(String title) async {
    final search = storeSearch(title);
    if (search == null) return const [];
    try {
      final bytes = await _download(search);
      if (bytes == null) return const [];
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final results = (json['results'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      final matches = <({int score, String name, Uri art})>[];
      for (final app in results) {
        final name = app['trackName'] as String? ?? '';
        final score = matchScore(title, name);
        final art = (app['artworkUrl512'] ?? app['artworkUrl100']) as String?;
        final url = art == null ? null : Uri.tryParse(art);
        if (score != null && url != null) {
          matches.add((score: score, name: name, art: url));
        }
      }
      matches.sort((a, b) => a.score.compareTo(b.score));
      final icons = await Future.wait([
        for (final m in matches.take(_storeMatches))
          _fromUrl(m.art, 'App: ${m.name}'),
      ]);
      return icons.whereType<IconCandidate>().toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Uint8List?> _download(Uri url) async {
    if (url.scheme != 'https') return null;
    final request = await _client
        .getUrl(url)
        .timeout(const Duration(seconds: 6));
    final response = await request.close().timeout(const Duration(seconds: 8));
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      return null;
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(const Duration(seconds: 8))) {
      builder.add(chunk);
      if (builder.length > _maxBytes) return null;
    }
    return builder.takeBytes();
  }

  Future<IconCandidate?> _normalize(Uint8List bytes, String label) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final source = frame.image;
    final width = source.width;
    final height = source.height;
    source.dispose();
    codec.dispose();
    if (width < _minSize || height < _minSize) return null;

    final size = width < iconSize ? width : iconSize;
    final resized = await ui.instantiateImageCodec(
      bytes,
      targetWidth: size,
      targetHeight: size,
    );
    final image = (await resized.getNextFrame()).image;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    resized.dispose();
    if (png == null) return null;
    return IconCandidate(
      bytes: png.buffer.asUint8List(),
      label: label,
      width: width,
    );
  }
}
