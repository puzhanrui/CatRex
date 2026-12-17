import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_settings.dart';
import '../../core/models/site.dart';
import '../../data/live_registry.dart';
import '../../data/store.dart';
import '../../data/subscription_manager.dart';
import '../../engine/runtime.dart';
import '../../widgets/theme.dart';
import '../config/config_page.dart';
import '../config/config_qr_page.dart';
import '../home/site_home_page.dart';
import '../live/live_page.dart';
import '../music/music_keepalive.dart';
import '../music/music_resources.dart';
import '../subscribe/sources_page.dart';

/// CatRex 资源库（Rex 骨架）：大标题 + 编辑胶囊，当前源的站点
/// 以 2 列大圆角毛玻璃卡呈现（图标、绿点、名称、类型）。
/// 猫源/md5 源的添加与管理、直播、音乐、配置中心、发现页
/// 数据源切换都收在这里，发现页不再面对站点与分类。
/// 站点点按路由与原首页平台表一致（直播/网页/配置/站点首页）。
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.store});

  final Store store;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  List<SubscriptionEntry> _musicEntries = const <SubscriptionEntry>[];

  @override
  void initState() {
    super.initState();
    _loadMusic();
    MusicResources.revision.addListener(_loadMusic);
  }

  @override
  void dispose() {
    MusicResources.revision.removeListener(_loadMusic);
    super.dispose();
  }

  Future<void> _loadMusic() async {
    final entries = await MusicResources.loadEntries();
    if (mounted) setState(() => _musicEntries = entries);
  }

  void _openSources() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SourcesPage(store: widget.store),
    ));
  }

  bool _isAppleMusic(String name) =>
      name.toLowerCase().contains('apple music');

  void _openSite(Site site) {
    if (site.isLiveSite) {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => LivePage(store: widget.store, spiderSite: site),
      ));
      return;
    }
    if (site.isWebpage && site.homeUrl.trim().isNotEmpty) {
      final raw = site.homeUrl.trim();
      final port = AppRuntime.instance.manager.activePort;
      String? url;
      if (raw.startsWith('http://') || raw.startsWith('https://')) {
        url = raw;
      } else if (port > 0) {
        var path = raw.replaceAll(r'\/', '/');
        if (!path.startsWith('/')) {
          if (path.startsWith('./')) path = path.substring(2);
          path = '/$path';
        }
        url = 'http://127.0.0.1:$port$path';
      }
      if (url != null) {
        if (_isAppleMusic(site.fullName)) {
          MusicKeepAlive.instance.openNativePage(
            title: site.fullName,
            url: url,
            siteKey: site.key,
            sourceId: widget.store.activeSourceId,
          );
        } else {
          MusicKeepAlive.instance.open(
            title: site.fullName.isEmpty ? '网页' : site.fullName,
            url: url,
            siteKey: site.key,
            sourceId: widget.store.activeSourceId,
          );
        }
        return;
      }
    }
    if (!site.isMusicSite && ConfigPage.isConfigSite(site)) {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const ConfigQrPage(),
      ));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SiteHomePage(store: widget.store, site: site),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [widget.store, AppSettings.instance, LiveRegistry.instance]),
      builder: (context, _) {
        final sites = widget.store.sites;
        final sourceName = widget.store.activeSourceName;
        return Container(
          color: context.pageBg,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text('资源库',
                        style: TextStyle(
                            color: context.text1,
                            fontSize: 34,
                            fontWeight: FontWeight.w800)),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _openSources,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: context.chip,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: context.hairline),
                      ),
                      child: Text('编辑',
                          style: TextStyle(
                              color: context.text1,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                sourceName.isEmpty ? '媒体服务器' : '媒体服务器 · $sourceName',
                style: TextStyle(
                    color: context.text2,
                    fontSize: 17,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              if (sites.isEmpty)
                _emptyCard()
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.28,
                  ),
                  itemCount: sites.length,
                  itemBuilder: (context, i) => _siteCard(sites[i]),
                ),
              const SizedBox(height: 28),
              Text('更多',
                  style: TextStyle(
                      color: context.text2,
                      fontSize: 17,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _groupCard([
                _row(
                  icon: Icons.inventory_2_rounded,
                  color: const Color(0xFF8B5CF6),
                  title: '源管理',
                  subtitle: '添加 / 切换猫源、md5 源与 PY 源',
                  onTap: _openSources,
                ),
                if (LiveRegistry.instance.showLivePill)
                  _row(
                    icon: Icons.live_tv_rounded,
                    color: const Color(0xFFFF3B30),
                    title: '直播',
                    subtitle: '当前源的直播频道',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LivePage(store: widget.store),
                      ),
                    ),
                  ),
                for (final entry in _musicEntries)
                  _row(
                    icon: Icons.music_note_rounded,
                    color: const Color(0xFFFA2D55),
                    title: entry.name.isEmpty ? '音乐' : entry.name,
                    subtitle: '音乐资源',
                    onTap: () {
                      if (_isAppleMusic(entry.name)) {
                        MusicKeepAlive.instance.openNativePage(
                          title: entry.name.isEmpty
                              ? 'Apple Music'
                              : entry.name,
                          url: entry.address,
                          siteKey: 'music:${entry.id}',
                          sourceId: '',
                        );
                      } else {
                        MusicResources.openEntry(entry);
                      }
                    },
                  ),
                _row(
                  icon: Icons.tune_rounded,
                  color: const Color(0xFF0A84FF),
                  title: '配置中心',
                  subtitle: '当前源自带配置页与网盘登录',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const ConfigQrPage()),
                  ),
                ),
              ]),
              const SizedBox(height: 28),
              Text('发现页',
                  style: TextStyle(
                      color: context.text2,
                      fontSize: 17,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _groupCard([
                _row(
                  icon: Icons.explore_rounded,
                  color: const Color(0xFF34C759),
                  title: '数据源',
                  subtitle: AppSettings.instance.homeSource == 'tmdb'
                      ? 'TMDB'
                      : '豆瓣',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _sourceChip('TMDB', 'tmdb'),
                      const SizedBox(width: 8),
                      _sourceChip('豆瓣', 'douban'),
                    ],
                  ),
                  onTap: null,
                ),
              ]),
            ],
          ),
        );
      },
    );
  }

  Widget _sourceChip(String label, String value) {
    final selected = AppSettings.instance.homeSource == value ||
        (value == 'douban' && AppSettings.instance.homeSource.isEmpty);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          unawaited(AppSettings.instance.setHomeSource(value)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.pink : context.chip,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : context.text1,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _emptyCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.hairline),
      ),
      child: Column(
        children: [
          Icon(Icons.dns_outlined, size: 36, color: context.text3),
          const SizedBox(height: 12),
          Text('还没有可用站点',
              style: TextStyle(
                  color: context.text1,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('添加猫源或 md5 源后，站点会出现在这里',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.text2, fontSize: 14)),
          const SizedBox(height: 16),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openSources,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text('添加源',
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  IconData _siteIcon(Site site) {
    if (site.isLiveSite) return Icons.live_tv_rounded;
    if (site.isMusicSite) return Icons.music_note_rounded;
    if (site.isWebpage) return Icons.public_rounded;
    if (ConfigPage.isConfigSite(site)) return Icons.tune_rounded;
    return Icons.movie_rounded;
  }

  String _siteSubtitle(Site site) {
    if (site.isLiveSite) return '直播';
    if (site.isMusicSite) return '音乐';
    if (site.isWebpage) return '网页';
    if (ConfigPage.isConfigSite(site)) return '配置';
    return site.kindLabel;
  }

  Widget _siteCard(Site site) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openSite(site),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: context.surface.withOpacity(context.isDark ? 0.72 : 0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_siteIcon(site), size: 30, color: context.text1),
                const Spacer(),
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Color(0xFF30D158),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(site.fullName.isEmpty ? '未命名站点' : site.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: context.text1,
                    fontSize: 19,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(_siteSubtitle(site),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.text2, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Widget _groupCard(List<Widget> rows) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) {
        children.add(const Divider(height: 1, indent: 72));
      }
      children.add(rows[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(children: children),
    );
  }

  Widget _row({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    Widget? trailing,
  }) {
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: context.text2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              Icon(Icons.chevron_right, color: context.text3),
        ],
      ),
    );
    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: row,
      ),
    );
  }
}
