import 'dart:async';
import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../engine/douban.dart';
import 'detail.dart';
import 'widgets.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});
  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  List<VodItem> _hero = [];
  List<VodItem> _movies = [];
  List<VodItem> _tvs = [];
  bool _loading = true;
  int _page = 0;
  final _controller = PageController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    AppStore.instance.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    AppStore.instance.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _load() async {
    final movies = await DoubanService.chart('movie');
    final tvs = await DoubanService.chart('tv');
    if (!mounted) return;
    setState(() {
      _movies = movies;
      _tvs = tvs;
      _hero = [...movies.take(5), ...tvs.take(5)];
      _loading = false;
    });
    _timer?.cancel();
    if (_hero.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!mounted || !_controller.hasClients) return;
        final next = (_page + 1) % _hero.length;
        _controller.animateToPage(next,
            duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
      });
    }
  }

  void _open(VodItem item) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailPage(item: item)));
  }

  @override
  Widget build(BuildContext context) {
    final history = AppStore.instance.history;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0B14),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildHero(),
                  if (history.isNotEmpty) ...[
                    const SectionTitle(title: '继续观看'),
                    SizedBox(
                      height: 190,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: history.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (_, i) => _continueCard(history[i]),
                      ),
                    ),
                  ],
                  if (_movies.isNotEmpty) ...[
                    const SectionTitle(title: '热门电影'),
                    _posterRow(_movies),
                  ],
                  if (_tvs.isNotEmpty) ...[
                    const SectionTitle(title: '热门剧集'),
                    _posterRow(_tvs),
                  ],
                  if (_hero.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('暂时拉不到发现数据，下拉刷新试试；也可以去资源库添加源后搜索观看。',
                          style: TextStyle(color: Colors.white70, height: 1.6)),
                    ),
                  const SizedBox(height: 130),
                ],
              ),
            ),
    );
  }

  Widget _posterRow(List<VodItem> items) {
    return SizedBox(
      height: 216,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => PosterCard(item: items[i], onTap: () => _open(items[i])),
      ),
    );
  }

  Widget _continueCard(HistoryEntry h) {
    return GestureDetector(
      onTap: () => _open(h.item),
      child: SizedBox(
        width: 248,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  SizedBox(width: 248, height: 140, child: NetImage(h.item.heroImage)),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withOpacity(0.65)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14, bottom: 16,
                    child: Text('看到 ${fmtClock(h.positionSeconds)}',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                  Positioned(
                    left: 14, right: 14, bottom: 8,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: 0.35, minHeight: 3,
                        backgroundColor: Colors.white30,
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              h.episodeName.isEmpty ? h.item.name : '${h.item.name} · ${h.episodeName}',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    final height = (MediaQuery.of(context).size.height * 0.68).clamp(500.0, 700.0);
    if (_hero.isEmpty) return SizedBox(height: height * 0.6);
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _hero.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final item = _hero[i];
              return GestureDetector(
                onTap: () => _open(item),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetImage(item.heroImage),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.35, 0.75, 1],
                          colors: [
                            Colors.transparent,
                            const Color(0xFF0D0B14).withOpacity(0.55),
                            const Color(0xFF0D0B14),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 28, right: 28, bottom: 54,
                      child: Column(
                        children: [
                          Text(item.name,
                              textAlign: TextAlign.center, maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 34,
                                  fontWeight: FontWeight.w800, height: 1.15)),
                          const SizedBox(height: 10),
                          Text(
                            [item.typeName, if (item.year.isNotEmpty) item.year].join(' · '),
                            style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15),
                          ),
                          if (item.overview.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(item.overview,
                                textAlign: TextAlign.center, maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.8), fontSize: 14, height: 1.5)),
                          ],
                          if (item.rating > 0) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFF00B51D),
                                      borderRadius: BorderRadius.circular(4)),
                                  child: const Text('豆',
                                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(width: 6),
                                Text(item.rating.toStringAsFixed(1),
                                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            left: 0, right: 0, bottom: 22,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_hero.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 9 : 7, height: active ? 9 : 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? Colors.white : Colors.white.withOpacity(0.35),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
