import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../core/store.dart';
import '../core/logger.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return Scaffold(
      backgroundColor: RexColors.pink,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 40, 20, 140),
        children: [
          const Text('设置', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: rexCard(radius: 28, color: Colors.white.withOpacity(0.65)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('空间占用',
                        style: TextStyle(color: Colors.black.withOpacity(0.55), fontSize: 16)),
                    const Spacer(),
                    const Text('12.9 MB', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    children: [
                      _segment(46, const Color(0xFFFF9500)),
                      _segment(2, const Color(0xFF0A84FF)),
                      _segment(2, const Color(0xFF30D158)),
                      _segment(50, const Color(0xFF8E8E93)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16, runSpacing: 8,
                  children: [
                    _legend(const Color(0xFF8B5CF6), '视频'),
                    _legend(const Color(0xFFFF9500), '图片'),
                    _legend(const Color(0xFF0A84FF), '资源库'),
                    _legend(const Color(0xFF30D158), '下载'),
                    _legend(const Color(0xFF64D2FF), 'AI 模型'),
                    _legend(const Color(0xFF8E8E93), '其他'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _syncCard(Icons.cloud, const Color(0xFF64D2FF), 'iCloud 同步', '正常', true)),
              const SizedBox(width: 16),
              Expanded(child: _syncCard(Icons.check_box, RexColors.violet, 'Trakt', '未登录', false)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: rexCard(radius: 28, color: Colors.white.withOpacity(0.65)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, size: 24),
                    const SizedBox(width: 10),
                    const Text('认识 CatRex',
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text('了解更多', style: TextStyle(color: Colors.black.withOpacity(0.45))),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('让影片发现、观看记录和媒体资源，在 CatRex 相遇。',
                    style: TextStyle(fontSize: 16, height: 1.55)),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('查看计划', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('播放体验',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600,
                  color: Colors.black.withOpacity(0.55))),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _tile(Icons.tune, '播放')),
              const SizedBox(width: 12),
              Expanded(child: _tile(Icons.smart_display_outlined, '音画')),
              const SizedBox(width: 12),
              Expanded(child: _tile(Icons.touch_app_outlined, '操控')),
              const SizedBox(width: 12),
              Expanded(child: _tile(Icons.subtitles_outlined, 'AI 字幕')),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            decoration: rexCard(radius: 26, color: Colors.white.withOpacity(0.65)),
            child: Column(
              children: [
                _row(context, Icons.cloud_upload_outlined, '远程日志', '设备号 ${store.deviceId}',
                    () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const LogCenterPage()))),
                const Divider(height: 1, indent: 62),
                _row(context, Icons.source_outlined, '源管理', '已添加 ${store.sources.length} 个站点', () {}),
                const Divider(height: 1, indent: 62),
                _row(context, Icons.info_outline, '关于 CatRex', '版本 1.0.0（从零重写）', () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _segment(int flex, Color color) =>
      Expanded(flex: flex, child: Container(height: 20, color: color));

  Widget _legend(Color color, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 9, height: 9,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 14)),
        ],
      );

  Widget _syncCard(IconData icon, Color color, String title, String state, bool ok) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: rexCard(radius: 28, color: Colors.white.withOpacity(0.65)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 46, color: color),
          const SizedBox(height: 34),
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 9, height: 9,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ok ? const Color(0xFF30D158) : const Color(0xFFAEAEB2)),
              ),
              const SizedBox(width: 7),
              Text(state, style: TextStyle(color: Colors.black.withOpacity(0.65))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: rexCard(radius: 22, color: Colors.white.withOpacity(0.65)),
      child: Column(
        children: [
          Icon(icon, size: 32),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: Icon(icon, color: RexColors.violet),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Icon(Icons.chevron_right, color: Colors.black.withOpacity(0.35)),
      onTap: onTap,
    );
  }
}

class LogCenterPage extends StatelessWidget {
  const LogCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceId = AppStore.instance.deviceId;
    return Scaffold(
      backgroundColor: RexColors.pink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text('日志中心', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: rexCard(radius: 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('设备号（远程日志按此查询）',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 10),
                SelectableText(deviceId, style: const TextStyle(fontSize: 14, height: 1.5)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: deviceId));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(content: Text('设备号已复制')));
                        }
                      },
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('复制设备号'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () async {
                        await RexLogger.flush();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(content: Text('日志已上报')));
                        }
                      },
                      child: const Text('立即上报'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('日志自动上报到你的日志服务器，标记 CatRex-new-1.0.0。出问题时把设备号发给我，我自己查。',
                    style: TextStyle(color: Colors.black.withOpacity(0.55), height: 1.55)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('本地最近日志', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (RexLogger.recent.isEmpty)
            Text('暂无', style: TextStyle(color: Colors.black.withOpacity(0.5)))
          else
            ...RexLogger.recent.take(50).map((line) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(line,
                      style: TextStyle(
                          fontSize: 12, height: 1.45, color: Colors.black.withOpacity(0.75))),
                )),
        ],
      ),
    );
  }
}
