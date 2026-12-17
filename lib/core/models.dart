class VodItem {
  final String id;
  final String name;
  final String pic;
  final String backdrop;
  final String year;
  final String area;
  final String typeName;
  final String remarks;
  final String overview;
  final double rating;
  final String sourceKey;
  final String sourceName;
  const VodItem({
    required this.id,
    required this.name,
    this.pic = '',
    this.backdrop = '',
    this.year = '',
    this.area = '',
    this.typeName = '',
    this.remarks = '',
    this.overview = '',
    this.rating = 0,
    this.sourceKey = '',
    this.sourceName = '',
  });
  String get heroImage => backdrop.isNotEmpty ? backdrop : pic;
  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'pic': pic, 'backdrop': backdrop,
        'year': year, 'area': area, 'typeName': typeName,
        'remarks': remarks, 'overview': overview, 'rating': rating,
        'sourceKey': sourceKey, 'sourceName': sourceName,
      };
  factory VodItem.fromJson(Map<String, dynamic> j) => VodItem(
        id: '${j['id'] ?? ''}',
        name: '${j['name'] ?? ''}',
        pic: '${j['pic'] ?? ''}',
        backdrop: '${j['backdrop'] ?? ''}',
        year: '${j['year'] ?? ''}',
        area: '${j['area'] ?? ''}',
        typeName: '${j['typeName'] ?? ''}',
        remarks: '${j['remarks'] ?? ''}',
        overview: '${j['overview'] ?? ''}',
        rating: (j['rating'] as num?)?.toDouble() ?? 0,
        sourceKey: '${j['sourceKey'] ?? ''}',
        sourceName: '${j['sourceName'] ?? ''}',
      );
}

class Episode {
  final String name;
  final String url;
  const Episode(this.name, this.url);
}

class PlayLine {
  final String name;
  final List<Episode> episodes;
  const PlayLine(this.name, this.episodes);
}

class VodDetail {
  final VodItem item;
  final List<PlayLine> lines;
  const VodDetail(this.item, this.lines);
}

class SourceSite {
  final String key;
  final String name;
  final String type; // cms | js
  final String api;
  const SourceSite({required this.key, required this.name, required this.type, required this.api});
  Map<String, dynamic> toJson() => {'key': key, 'name': name, 'type': type, 'api': api};
  factory SourceSite.fromJson(Map<String, dynamic> j) => SourceSite(
        key: '${j['key'] ?? ''}', name: '${j['name'] ?? ''}',
        type: '${j['type'] ?? 'cms'}', api: '${j['api'] ?? ''}');
}

class HistoryEntry {
  final VodItem item;
  final String episodeName;
  final int positionSeconds;
  final int updatedAt;
  const HistoryEntry({required this.item, this.episodeName = '', this.positionSeconds = 0, this.updatedAt = 0});
  Map<String, dynamic> toJson() => {
        'item': item.toJson(), 'episodeName': episodeName,
        'positionSeconds': positionSeconds, 'updatedAt': updatedAt,
      };
  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        item: VodItem.fromJson(Map<String, dynamic>.from(j['item'] as Map)),
        episodeName: '${j['episodeName'] ?? ''}',
        positionSeconds: (j['positionSeconds'] as num?)?.toInt() ?? 0,
        updatedAt: (j['updatedAt'] as num?)?.toInt() ?? 0,
      );
}

String fmtClock(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
