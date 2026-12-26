class SonicTrack {
  const SonicTrack({required this.id, required this.title, required this.artist,
    this.url, this.localPath, this.artworkUrl, this.durationMs, this.extras = const {}});
  final String id, title, artist;
  final String? url, localPath, artworkUrl;
  final int? durationMs;
  final Map<String, Object?> extras;
  bool get isLocal => localPath != null && localPath!.isNotEmpty;
  factory SonicTrack.fromMap(Map<String, Object?> m) => SonicTrack(
    id: (m['id'] ?? m['songId'] ?? '').toString(),
    title: (m['title'] ?? 'Unknown title').toString(),
    artist: (m['artist'] ?? m['artistName'] ?? '').toString(),
    url: m['url']?.toString(), localPath: m['localPath']?.toString(),
    artworkUrl: (m['artworkUrl'] ?? m['coverUrl'])?.toString(),
    durationMs: int.tryParse('${m['durationMs'] ?? ''}'), extras: m);
  Map<String,Object?> toMap() => {'id':id,'title':title,'artist':artist,'url':url,
    'localPath':localPath,'artworkUrl':artworkUrl,'durationMs':durationMs,'extras':extras};
}
