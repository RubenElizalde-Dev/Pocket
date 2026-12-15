import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'document_repository.dart';

String maskNumber(String number) {
  final clean = number.trim();
  if (clean.length <= 4) return '•' * clean.length;
  return '•••• ${clean.substring(clean.length - 4)}';
}

class ExpiryChip extends StatelessWidget {
  const ExpiryChip({super.key, required this.expiry, this.compact = false});

  final DocumentExpiry expiry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final (Color color, IconData icon) = switch (expiry.state) {
      ExpiryState.expired => (Colors.red.shade400, Icons.error_rounded),
      ExpiryState.soon => (Colors.amber.shade700, Icons.schedule_rounded),
      ExpiryState.valid => (Colors.green.shade600, Icons.verified_rounded),
      ExpiryState.none => (colors.textSecondary, Icons.all_inclusive_rounded),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(icon, size: compact ? 14 : 16, color: color),
          Flexible(
            child: Text(
              expiry.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DocumentThumb extends StatelessWidget {
  const DocumentThumb({
    super.key,
    required this.document,
    required this.cover,
    this.size = 56,
  });

  final PocketDocument document;
  final Uint8List? cover;
  final double size;

  @override
  Widget build(BuildContext context) {
    final kind = document.kind;
    final image = cover;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: size * 1.3,
        height: size,
        child: image == null
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: kind.color.withValues(alpha: 0.16),
                ),
                child: Icon(kind.icon, color: kind.color, size: size * 0.46),
              )
            : Image.memory(
                image,
                fit: BoxFit.cover,
                cacheWidth: (pixels * 1.3).round(),
                gaplessPlayback: true,
              ),
      ),
    );
  }
}

class DocumentTile extends StatelessWidget {
  const DocumentTile({super.key, required this.summary, required this.onTap});

  final DocumentSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final document = summary.document;
    final expiry = DocumentExpiry.of(document);
    final details = [
      if (document.holder.isNotEmpty) document.holder,
      if (document.number.isNotEmpty) maskNumber(document.number),
      if (document.expiresAt != null && expiry.state == ExpiryState.valid)
        'Vence ${formatDate(document.expiresAt!)}',
    ].join(' · ');

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              DocumentThumb(document: document, cover: summary.cover),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 6),
                    ExpiryChip(expiry: expiry, compact: true),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class PhotoViewer extends StatelessWidget {
  const PhotoViewer({super.key, required this.photos, this.initial = 0});

  final List<Uint8List> photos;
  final int initial;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: PageView(
        controller: PageController(initialPage: initial),
        children: [
          for (final photo in photos)
            InteractiveViewer(
              maxScale: 5,
              child: Center(child: Image.memory(photo, gaplessPlayback: true)),
            ),
        ],
      ),
    );
  }
}
