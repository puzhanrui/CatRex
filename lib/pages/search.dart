import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/logger.dart';
import '../engine/douban.dart';
import '../engine/source_engine.dart';
import 'detail.dart';
import 'widgets.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  List<VodItem> _results = [];
  bool _searching = false;
  String _hint = '';

  Future<void> _search(String keyword) async {
    final kw = keyword.trim();
    if (kw.isEmpty) return;
    setState(() {
      _searching = true;
      _hint = '';
    });
    final results = <VodItem>[];
    // 先搜已添加的源（能直接播放），再补豆瓣
    for (final site in AppStore.instance.sources) {
      try {
        results.addAll(await engineFor(site).search(kw));
      } catch (e) {
        RexLogger.error('搜索', site.name, '$e');
      }
    }
    if (results.isEmpty) {
      results.addAll(await DoubanService.search(kw));
      if (AppStore.instance.sources.isEmpty) {
        _hint = '这是豆瓣结果。去「资源库」添加源后，搜索结果可直接播放。';
      }
    }
    if (!mounted) return;
    setState(() {
      _results = results;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RexColors.lavender,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 130),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('类型：不限'),
                    const SizedBox(width: 10),
                    _filterChip('分类：不限'),
                    const SizedBox(width: 10),
                    _filterChip('年份：不限'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (_hint.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(_hint,
                      style: TextStyle(color: Colors.black.withOpacity(0.55), height: 1.5)),
                ),
              if (_searching)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_results.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Center(
                    child: Text('在下方输入片名搜索',
                        style: TextStyle(color: Colors.black.withOpacity(0.5), fontSize: 16)),
                  ),
                )
              else ...[
                const Text('搜索结果',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                ..._results.map(_resultCard),
              ],
            ],
          ),
          Positioned(
            left: 16, right: 16, bottom: 26,
            child: Row(
              children: [
                Material(
                  color: Colors.white.withOpacity(0.85),
                  shape: const CircleBorder(),
                  elevation: 4,
                  shadowColor: Colors.black.withOpacity(0.15),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                        width: 56, height: 56, child: Icon(Icons.arrow_back)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.82),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 6)),
                          ],
                        ),
                        child: TextField(
                          controller: _controller,
                          autofocus: true,
                          textInputAction: TextInputAction.search,
                          onSubmitted: _search,
                          decoration: InputDecoration(
                            hintText: '搜索',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.arrow_circle_right),
                              onPressed: () => _search(_controller.text),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down, size: 19),
        ],
      ),
    );
  }

  Widget _resultCard(VodItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => DetailPage(item: item))),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(width: 92, height: 132, child: NetImage(item.pic)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, height: 1.3)),
                      const SizedBox(height: 7),
                      Text(
                        [item.typeName, item.year, item.sourceName]
                            .where((e) => e.isNotEmpty).join(' · '),
                        style: TextStyle(color: Colors.black.withOpacity(0.5), fontSize: 14),
                      ),
                      if (item.rating > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ...List.generate(5, (i) {
                              final filled = item.rating / 2 > i + 0.5;
                              final half = !filled && item.rating / 2 > i;
                              return Icon(
                                filled ? Icons.star : (half ? Icons.star_half : Icons.star_border),
                                size: 17, color: const Color(0xFFFFB800),
                              );
                            }),
                            const SizedBox(width: 6),
                            Text(item.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                    color: Color(0xFFFFB800),
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ],
                      if (item.overview.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(item.overview,
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.black.withOpacity(0.55), fontSize: 14, height: 1.5)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
