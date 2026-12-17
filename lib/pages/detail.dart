import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/logger.dart';
import '../engine/source_engine.dart';
import 'player.dart';
import 'widgets.dart';

class DetailPage extends StatefulWidget {
  final VodItem item;
  const DetailPage({super.key, required this.item});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  VodDetail? _detail;
  String _error = '';
  bool _loading = true;
  int _lineIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  SourceSite? _site() {
    for (final s in AppStore.instance.sources) {
      if (s.key == widget.item.sourceKey) return s;
    }
    return AppStore.instance.sources.isEmpty ? null : AppStore.instance.sources.first;
  }

  Future<void> _load() async {
    final site = _site();
    if (widget.item.sourceKey == 'douban' || site == null) {
      // 豆瓣条目：去已添加的源里按片名搜索匹配
      if (site == null) {
        setState(() {
          _loading = false;
          _error = '还没有添加源。去「资源库」添加猫源/md5 源或 CMS 源后，就能播放了。';
        });
        return;
      }
      try {
        final results = await engineFor(site).search(widget.item.name);
        if (results.isEmpty) throw Exception('源「${site.name}」没搜到《${widget.item.name}》');
        final detail = await engineFor(site).detail(results.first);
        if (!mounted) return;
        setState(() {
          _detail = VodDetail(
            VodItem(
              id: detail.item.id, name: widget.item.name,
              pic: widget.item.pic.isNotEmpty ? widget.item.pic : detail.item.pic,
              backdrop: widget.item.backdrop,
              year: widget.item.year.isNotEmpty ? widget.item.year : detail.item.year,
              area: detail.item.area, typeName: detail.item.typeName,
              remarks: detail.item.remarks,
              overview: detail.item.overview, rating: widget.item.rating,
              sourceKey: detail.item.sourceKey, sourceName: detail.item.sourceName,
            ),
            detail.lines,
          );
          _loading = false;
        });
      } catch (e) {
        RexLogger.error('详情', 'match', '$e');
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = '$e';
        });
      }
      return;
    }
    try {
      final detail = await engineFor(site).detail(widget.item);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
    } catch (e) {
      RexLogger.error('详情', 'load', '$e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _play(Episode ep) async {
    final detail = _detail;
    if (detail == null) return;
    final line = detail.lines[_lineIndex];
    var url = ep.url;
    final site = _site();
    if (site != null) {
      try {
        url = await engineFor(site).playUrl(line.name, ep.url);
      } catch (e) {
        RexLogger.error('详情', 'play-url', '$e');
      }
    }
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PlayerPage(
        item: detail.item,
        lines: detail.lines,
        lineIndex: _lineIndex,
        episode: ep,
        url: url,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final item = _detail?.item ?? widget.item;
    final height = (MediaQuery.of(context).size.height * 0.72).clamp(520.0, 720.0);
    final inWatch = AppStore.instance.inWatchlist(item);
    return Scaffold(
      backgroundColor: const Color(0xFF0D0B14),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                NetImage(item.heroImage),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.4, 0.8, 1],
                      colors: [
                        Colors.transparent,
                        const Color(0xFF0D0B14).withOpacity(0.6),
                        const Color(0xFF0D0B14),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10, left: 16,
                  child: GlassCircle(
                      icon: Icons.arrow_back_ios_new, onTap: () => Navigator.of(context).pop()),
                ),
                Positioned(
                  left: 24, right: 24, bottom: 26,
                  child: Column(
                    children: [
                      Text(item.name,
                          textAlign: TextAlign.center, maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 32,
                              fontWeight: FontWeight.w800, height: 1.15)),
                      const SizedBox(height: 10),
                      Text(
                        [if (item.year.isNotEmpty) item.year, item.area, item.typeName]
                            .where((e) => e.isNotEmpty).join(' · '),
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: FilledButton.icon(
                                onPressed: (_detail != null && _detail!.lines.isNotEmpty)
                                    ? () => _play(_detail!.lines[_lineIndex].episodes.first)
                                    : null,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  disabledBackgroundColor: Colors.white.withOpacity(0.35),
                                  shape: const StadiumBorder(),
                                ),
                                icon: const Icon(Icons.play_arrow, size: 26),
                                label: Text(
                                  _loading
                                      ? '加载中…'
                                      : (_detail != null && _detail!.lines.isNotEmpty)
                                          ? '开始播放'
                                          : '暂无播放资源',
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                              child: Material(
                                color: Colors.white.withOpacity(0.22),
                                child: InkWell(
                                  onTap: () async {
                                    await AppStore.instance.toggleWatchlist(item);
                                    if (mounted) setState(() {});
                                  },
                                  child: SizedBox(
                                    height: 56,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 18),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(inWatch ? Icons.favorite : Icons.favorite_border,
                                              color: inWatch ? Colors.pinkAccent : Colors.white),
                                          const SizedBox(width: 6),
                                          Text(inWatch ? '已待看' : '待看',
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (item.rating > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: const Color(0xFF00B51D), borderRadius: BorderRadius.circular(4)),
                    child: const Text('豆瓣',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 6),
                  Text(item.rating.toStringAsFixed(1),
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          if (item.overview.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
              child: Text(item.overview,
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15, height: 1.65)),
            ),
          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_error,
                    style: TextStyle(color: Colors.white.withOpacity(0.9), height: 1.6)),
              ),
            ),
          if (_detail != null && _detail!.lines.isNotEmpty) ...[
            const SectionTitle(title: '播放资源'),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _detail!.lines.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final selected = i == _lineIndex;
                  return ChoiceChip(
                    label: Text(_detail!.lines[i].name),
                    selected: selected,
                    onSelected: (_) => setState(() => _lineIndex = i),
                    selectedColor: Colors.white,
                    backgroundColor: Colors.white.withOpacity(0.12),
                    labelStyle: TextStyle(
                        color: selected ? Colors.black : Colors.white,
                        fontWeight: FontWeight.w600),
                    shape: const StadiumBorder(),
                    side: BorderSide.none,
                    showCheckmark: false,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 10, runSpacing: 10,
                children: _detail!.lines[_lineIndex].episodes.map((ep) {
                  return Material(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _play(ep),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text(ep.name,
                            style: const TextStyle(color: Colors.white, fontSize: 14)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 60),
        ],
      ),
    );
  }
}
