import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/store.dart';
import '../core/models.dart';
import 'detail.dart';
import 'widgets.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key});
  @override
  State<MinePage> createState() => _MinePageState();
}

class _MinePageState extends State<MinePage> {
  int _selectedDayOffset = 0;

  @override
  void initState() {
    super.initState();
    AppStore.instance.addListener(_refresh);
  }

  @override
  void dispose() {
    AppStore.instance.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    const weekNames = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    final todaySeconds = store.history
        .where((h) => DateTime.fromMillisecondsSinceEpoch(h.updatedAt).day == now.day)
        .fold<int>(0, (sum, h) => sum + h.positionSeconds);
    return Scaffold(
      backgroundColor: RexColors.pink,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 130),
        children: [
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFFF0A6D8), RexColors.violet]),
                ),
                child: const Icon(Icons.pets, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Text('默认环境',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
              const Icon(Icons.unfold_more, size: 20),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text('编辑', style: TextStyle(color: Colors.black, fontSize: 16)),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              for (var i = 0; i < 7; i++) ...[
                Expanded(child: _dayCell(monday.add(Duration(days: i)), weekNames[i], i)),
              ],
              const SizedBox(width: 6),
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.north_east, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
            decoration: rexCard(radius: 28, color: Colors.white.withOpacity(0.55)),
            child: Column(
              children: [
                Icon(Icons.tv_outlined, size: 44, color: Colors.black.withOpacity(0.45)),
                const SizedBox(height: 16),
                const Text('这天没有播出的剧',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('换一天看看，或者去日历里添加追剧',
                    style: TextStyle(color: Colors.black.withOpacity(0.45), fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: rexCard(radius: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('今天', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text('${now.year}年${now.month}月${now.day}日',
                        style: TextStyle(color: Colors.black.withOpacity(0.6))),
                  ],
                ),
                const SizedBox(height: 18),
                _statLine((todaySeconds / 3600).toStringAsFixed(1), '小时'),
                _statLine('${store.history.length}', '部看过'),
                _statLine('${store.watchlist.length}', '部待看'),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                      24,
                      (i) => Container(
                            width: 5, height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i <= now.hour
                                  ? RexColors.violet
                                  : Colors.black.withOpacity(0.18),
                            ),
                          )),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('00:00', style: TextStyle(color: Colors.black.withOpacity(0.45), fontSize: 12)),
                    Text('12:00', style: TextStyle(color: Colors.black.withOpacity(0.45), fontSize: 12)),
                    Text('24:00', style: TextStyle(color: Colors.black.withOpacity(0.45), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                3,
                (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0 ? Colors.black : Colors.black.withOpacity(0.25),
                      ),
                    )),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: rexCard(radius: 28, color: Colors.white.withOpacity(0.55)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('历史观看',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lock, size: 12, color: Colors.black.withOpacity(0.55)),
                          const SizedBox(width: 4),
                          Text('近 7 天',
                              style: TextStyle(color: Colors.black.withOpacity(0.55), fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (store.history.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      child: Column(
                        children: [
                          Icon(Icons.grid_view, size: 44, color: Colors.black.withOpacity(0.3)),
                          const SizedBox(height: 12),
                          Text('暂无观看记录',
                              style: TextStyle(color: Colors.black.withOpacity(0.45))),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: store.history.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (_, i) {
                        final h = store.history[i];
                        return GestureDetector(
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => DetailPage(item: h.item))),
                          child: SizedBox(
                            width: 104,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: SizedBox(
                                      width: 104, height: 146, child: NetImage(h.item.pic)),
                                ),
                                const SizedBox(height: 6),
                                Text(h.item.name,
                                    maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                Text('看到 ${fmtClock(h.positionSeconds)}',
                                    style: TextStyle(
                                        color: Colors.black.withOpacity(0.5), fontSize: 12)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Text('待看  ${store.watchlist.length}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const Icon(Icons.chevron_right),
              const Spacer(),
              Icon(Icons.more_horiz, color: Colors.black.withOpacity(0.5)),
            ],
          ),
          const SizedBox(height: 14),
          if (store.watchlist.isEmpty)
            Text('还没有待看的影片',
                style: TextStyle(color: Colors.black.withOpacity(0.5)))
          else
            SizedBox(
              height: 216,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: store.watchlist.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) => PosterCard(
                  item: store.watchlist[i],
                  dark: false,
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DetailPage(item: store.watchlist[i]))),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dayCell(DateTime day, String name, int index) {
    final now = DateTime.now();
    final isToday = day.day == now.day && day.month == now.month;
    final selected = index == (now.weekday - 1) + _selectedDayOffset;
    return GestureDetector(
      onTap: () => setState(() => _selectedDayOffset = index - (now.weekday - 1)),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10)]
              : null,
        ),
        child: Column(
          children: [
            Text('${day.day}',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(name,
                style: TextStyle(
                    fontSize: 12,
                    color: isToday ? const Color(0xFFE5484D) : Colors.black.withOpacity(0.65),
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }

  Widget _statLine(String value, String unit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(value, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, height: 1.1)),
          const SizedBox(width: 8),
          Text(unit, style: TextStyle(fontSize: 16, color: Colors.black.withOpacity(0.45))),
        ],
      ),
    );
  }
}
