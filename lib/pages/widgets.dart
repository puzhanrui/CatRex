import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/models.dart';

class NetImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover});
  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        color: const Color(0xFF2A2438),
        child: const Center(child: Icon(Icons.movie_outlined, color: Colors.white38, size: 36)),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      httpHeaders: const {'Referer': 'https://movie.douban.com/'},
      placeholder: (_, __) => Container(color: const Color(0xFF2A2438)),
      errorWidget: (_, __, ___) => Container(
        color: const Color(0xFF2A2438),
        child: const Center(child: Icon(Icons.broken_image_outlined, color: Colors.white38)),
      ),
    );
  }
}

class GlassCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  const GlassCircle({super.key, required this.icon, this.onTap, this.size = 44});
  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.white.withOpacity(0.22),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: size, height: size,
              child: Icon(icon, color: Colors.white, size: size * 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

class PosterCard extends StatelessWidget {
  final VodItem item;
  final VoidCallback onTap;
  final bool dark;
  const PosterCard({super.key, required this.item, required this.onTap, this.dark = true});
  @override
  Widget build(BuildContext context) {
    final titleColor = dark ? Colors.white : Colors.black87;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 112,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(width: 112, height: 168, child: NetImage(item.pic)),
            ),
            const SizedBox(height: 8),
            Text(item.name,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: titleColor, fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(
              [if (item.year.isNotEmpty) item.year, if (item.remarks.isNotEmpty) item.remarks]
                  .join(' · '),
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: titleColor.withOpacity(0.55), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final bool dark;
  final VoidCallback? onMore;
  const SectionTitle({super.key, required this.title, this.dark = true, this.onMore});
  @override
  Widget build(BuildContext context) {
    final c = dark ? Colors.white : Colors.black;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: TextStyle(color: c, fontSize: 21, fontWeight: FontWeight.w700)),
          ),
          IconButton(
            onPressed: onMore,
            icon: Icon(Icons.chevron_right, color: c.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}
