import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/store.dart';
import '../core/models.dart';
import '../core/logger.dart';
import '../engine/source_engine.dart';
import 'detail.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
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

  Future<void> _addSource() async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('添加源'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('支持猫源/md5 源（.js.md5）、JS 源和 CMS JSON 源，粘贴地址即可。',
                style: TextStyle(height: 1.5)),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'https://…/index.js.md5',
                filled: true,
                fillColor: RexColors.lavender,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('取消')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
              child: const Text('添加')),
        ],
      ),
    );
    if (url == null || url.isEmpty || !mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final sites = await parseSourceConfig(url);
      for (final s in sites) {
        await AppStore.instance.addSource(s);
      }
      RexLogger.info('源', 'add', '添加 ${sites.length} 个站点: ${sites.map((s) => s.name).join(',')}');
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('已添加 ${sites.length} 个站点')));
    } catch (e) {
      RexLogger.error('源', 'add', '$e');
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('添加失败：$e')));
    }
  }

  Future<void> _openSite(SourceSite site) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final items = await engineFor(site).home();
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => SiteHomePage(site: site, items: items),
      ));
    } catch (e) {
      RexLogger.error('源', 'home', '${site.name}: $e');
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('打开失败：$e'), duration: const Duration(seconds: 5)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sources = AppStore.instance.sources;
    return Scaffold(
      backgroundColor: RexColors.lavender,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 140),
            children: [
              Row(
                children: [
                  const Spacer(),
                  TextButton(
                    onPressed: () {},
                    child: const Text('编辑', style: TextStyle(color: Colors.black, fontSize: 16)),
                  ),
                ],
              ),
              const Text('资源库',
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800)),
              const SizedBox(height: 26),
              Row(
                children: [
                  Text('模块',
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Colors.black.withOpacity(0.55))),
                  const SizedBox(width: 6),
                  Icon(Icons.unfold_more, size: 18, color: Colors.black.withOpacity(0.45)),
                ],
              ),
              const SizedBox(height: 16),
              if (sources.isEmpty)
                Container(
                  padding: const EdgeInsets.all(26),
                  decoration: rexCard(radius: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('还没有源',
                          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Text('点右下角加号，添加猫源/md5 源或 CMS 源，就能搜索和播放了。',
                          style: TextStyle(color: Colors.black.withOpacity(0.55), height: 1.55)),
                    ],
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: sources.length,
                  itemBuilder: (_, i) => _moduleCard(sources[i]),
                ),
            ],
          ),
          Positioned(
            right: 20, bottom: 118,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 6,
              shadowColor: Colors.black.withOpacity(0.18),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _addSource,
                child: const SizedBox(
                  width: 62, height: 62,
                  child: Icon(Icons.add, size: 30),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moduleCard(SourceSite site) {
    return Material(
      color: Colors.white.withOpacity(0.92),
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => _openSite(site),
        onLongPress: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text('删除「${site.name}」？'),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('取消')),
                FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('删除')),
              ],
            ),
          );
          if (ok == true) await AppStore.instance.removeSource(site);
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color: RexColors.lavender,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.grid_view, size: 24),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(site.type == 'js' ? 'JS' : 'CMS',
                        style: TextStyle(
                            fontSize: 12, color: Colors.black.withOpacity(0.55),
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const Spacer(),
              Text(site.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text(site.api,
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.black.withOpacity(0.5), fontSize: 13, height: 1.4)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Color(0xFF34C759)),
                  ),
                  const SizedBox(width: 6),
                  Text('已添加',
                      style: TextStyle(color: Colors.black.withOpacity(0.5), fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SiteHomePage extends StatelessWidget {
  final SourceSite site;
  final List<VodItem> items;
  const SiteHomePage({super.key, required this.site, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RexColors.lavender,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        title: Text(site.name, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: items.isEmpty
          ? const Center(child: Text('这个站点首页没有返回内容'))
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 18,
                crossAxisSpacing: 14,
                childAspectRatio: 0.52,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return GestureDetector(
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DetailPage(item: item))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox.expand(
                            child: Image.network(
                              item.pic,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: const Color(0xFF2A2438)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(item.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      Text([item.year, item.remarks].where((e) => e.isNotEmpty).join(' · '),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.black.withOpacity(0.5), fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
