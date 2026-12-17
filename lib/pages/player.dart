import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/logger.dart';
import '../engine/source_engine.dart';
import 'widgets.dart';

class PlayerPage extends StatefulWidget {
  final VodItem item;
  final List<PlayLine> lines;
  final int lineIndex;
  final Episode episode;
  final String url;
  const PlayerPage({
    super.key,
    required this.item,
    required this.lines,
    required this.lineIndex,
    required this.episode,
    required this.url,
  });
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  VideoPlayerController? _controller;
  late Episode _episode;
  bool _showControls = true;
  bool _ready = false;
  String _error = '';
  double _speed = 1.0;
  Timer? _hideTimer;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _episode = widget.episode;
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _init(widget.url);
    _saveTimer = Timer.periodic(const Duration(seconds: 10), (_) => _saveHistory());
  }

  @override
  void dispose() {
    _saveHistory();
    _hideTimer?.cancel();
    _saveTimer?.cancel();
    _controller?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _init(String url) async {
    RexLogger.info('播放', 'open', '${widget.item.name} ${_episode.name}');
    final old = _controller;
    final c = VideoPlayerController.networkUrl(Uri.parse(url),
        httpHeaders: const {'User-Agent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X)'});
    _controller = c;
    setState(() {
      _ready = false;
      _error = '';
    });
    try {
      await c.initialize();
      await c.setPlaybackSpeed(_speed);
      await c.play();
      if (!mounted) return;
      setState(() => _ready = true);
      _armHide();
    } catch (e) {
      RexLogger.error('播放', 'init', '$e url=$url');
      if (!mounted) return;
      setState(() => _error = '播放失败：$e\n这个源的地址可能需要解析或已失效，换条线路试试。');
    }
    old?.dispose();
  }

  void _saveHistory() {
    final c = _controller;
    if (c == null || !_ready) return;
    AppStore.instance.addHistory(HistoryEntry(
      item: widget.item,
      episodeName: _episode.name,
      positionSeconds: c.value.position.inSeconds,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  void _armHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _armHide();
  }

  Future<void> _switchEpisode(Episode ep) async {
    _episode = ep;
    var url = ep.url;
    SourceSite? site;
    for (final s in AppStore.instance.sources) {
      if (s.key == widget.item.sourceKey) site = s;
    }
    if (site != null) {
      try {
        url = await engineFor(site).playUrl(widget.lines[widget.lineIndex].name, ep.url);
      } catch (e) {
        RexLogger.error('播放', 'switch', '$e');
      }
    }
    await _init(url);
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (c != null && _ready)
              Center(
                child: AspectRatio(
                  aspectRatio: c.value.aspectRatio == 0 ? 16 / 9 : c.value.aspectRatio,
                  child: VideoPlayer(c),
                ),
              )
            else if (_error.isEmpty)
              const Center(child: CircularProgressIndicator(color: Colors.white)),
            if (_error.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(_error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, height: 1.6)),
                ),
              ),
            if (_showControls) _controls(c),
          ],
        ),
      ),
    );
  }

  Widget _controls(VideoPlayerController? c) {
    return Stack(
      children: [
        Positioned(
          top: 0, left: 0, right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.55), Colors.transparent],
              ),
            ),
            child: Row(
              children: [
                GlassCircle(
                    icon: Icons.arrow_back_ios_new,
                    onTap: () => Navigator.of(context).pop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Text('${widget.item.name} · ${_episode.name}',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                ),
                _speedButton(),
                const SizedBox(width: 10),
                GlassCircle(icon: Icons.list, onTap: _showEpisodes),
              ],
            ),
          ),
        ),
        if (c != null && _ready)
          Center(
            child: GlassCircle(
              icon: c.value.isPlaying ? Icons.pause : Icons.play_arrow,
              size: 68,
              onTap: () {
                setState(() {
                  c.value.isPlaying ? c.pause() : c.play();
                });
                _armHide();
              },
            ),
          ),
        if (c != null && _ready)
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter, end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.55), Colors.transparent],
                ),
              ),
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: c,
                builder: (_, v, __) {
                  final total = v.duration.inMilliseconds;
                  final pos = v.position.inMilliseconds;
                  return Row(
                    children: [
                      Text(fmtClock(v.position.inSeconds),
                          style: const TextStyle(color: Colors.white, fontSize: 13)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                            activeTrackColor: Colors.white,
                            inactiveTrackColor: Colors.white30,
                            thumbColor: Colors.white,
                          ),
                          child: Slider(
                            value: total == 0 ? 0 : (pos / total).clamp(0.0, 1.0),
                            onChanged: (value) {
                              // 点击任意位置直接跳转
                              c.seekTo(Duration(milliseconds: (value * total).round()));
                              _armHide();
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(fmtClock(v.duration.inSeconds),
                          style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13)),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _speedButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.white.withOpacity(0.22),
          child: InkWell(
            onTap: () {
              const speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
              final next = speeds[(speeds.indexOf(_speed) + 1) % speeds.length];
              setState(() => _speed = next);
              _controller?.setPlaybackSpeed(next);
              _armHide();
            },
            child: SizedBox(
              height: 44,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text('${_speed}x',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEpisodes() {
    final eps = widget.lines[widget.lineIndex].episodes;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: const Color(0xFF17131F).withOpacity(0.88),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('选集',
                    style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 10, runSpacing: 10,
                      children: eps.map((ep) {
                        final active = ep.name == _episode.name && ep.url == _episode.url;
                        return Material(
                          color: active ? Colors.white : Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.of(ctx).pop();
                              _switchEpisode(ep);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                              child: Text(ep.name,
                                  style: TextStyle(
                                      color: active ? Colors.black : Colors.white,
                                      fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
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
