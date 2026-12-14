import 'package:flutter/material.dart';

class BoardGameCover extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String category;
  final double? height;
  final double? width;
  final BorderRadius borderRadius;

  const BoardGameCover({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.category,
    this.height,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
  });

  Color _accentForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'strategy':
        return const Color(0xFF3F51B5);
      case 'party':
        return const Color(0xFFE65100);
      case 'family':
        return const Color(0xFF2E7D32);
      case 'co-op':
        return const Color(0xFF00838F);
      default:
        return const Color(0xFF5E35B1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentForCategory(category);

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.16),
              accent.withValues(alpha: 0.34),
            ],
          ),
        ),
        child: (imageUrl != null && imageUrl!.trim().isNotEmpty)
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                width: width ?? double.infinity,
                height: height,
                errorBuilder: (_, __, ___) => _FallbackCover(
                  title: title,
                  accent: accent,
                ),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accent,
                      ),
                    ),
                  );
                },
              )
            : _FallbackCover(title: title, accent: accent),
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  final String title;
  final Color accent;

  const _FallbackCover({required this.title, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.casino_rounded, size: 32, color: accent),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
