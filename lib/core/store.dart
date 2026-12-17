import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._();
  AppStore._();
  SharedPreferences? _prefs;
  List<HistoryEntry> history = [];
  List<VodItem> watchlist = [];
  List<SourceSite> sources = [];
  String deviceId = '';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    deviceId = _prefs!.getString('device.id') ?? '';
    if (deviceId.isEmpty) {
      final now = DateTime.now().microsecondsSinceEpoch;
      deviceId = '${now.toRadixString(16)}-${(now * 2654435761 % 0xffffffff).toRadixString(16)}-catrex';
      await _prefs!.setString('device.id', deviceId);
    }
    history = _readList('history').map((e) => HistoryEntry.fromJson(e)).toList();
    watchlist = _readList('watchlist').map((e) => VodItem.fromJson(e)).toList();
    sources = _readList('sources').map((e) => SourceSite.fromJson(e)).toList();
    notifyListeners();
  }

  List<Map<String, dynamic>> _readList(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(String key, List<Map<String, dynamic>> v) async =>
      _prefs?.setString(key, jsonEncode(v));

  Future<void> addHistory(HistoryEntry e) async {
    history.removeWhere((h) => h.item.id == e.item.id && h.item.sourceKey == e.item.sourceKey);
    history.insert(0, e);
    if (history.length > 60) history = history.sublist(0, 60);
    await _save('history', history.map((h) => h.toJson()).toList());
    notifyListeners();
  }

  bool inWatchlist(VodItem item) =>
      watchlist.any((w) => w.id == item.id && w.sourceKey == item.sourceKey);

  Future<void> toggleWatchlist(VodItem item) async {
    if (inWatchlist(item)) {
      watchlist.removeWhere((w) => w.id == item.id && w.sourceKey == item.sourceKey);
    } else {
      watchlist.insert(0, item);
    }
    await _save('watchlist', watchlist.map((w) => w.toJson()).toList());
    notifyListeners();
  }

  Future<void> addSource(SourceSite s) async {
    sources.removeWhere((x) => x.api == s.api);
    sources.insert(0, s);
    await _save('sources', sources.map((x) => x.toJson()).toList());
    notifyListeners();
  }

  Future<void> removeSource(SourceSite s) async {
    sources.removeWhere((x) => x.api == s.api);
    await _save('sources', sources.map((x) => x.toJson()).toList());
    notifyListeners();
  }
}
