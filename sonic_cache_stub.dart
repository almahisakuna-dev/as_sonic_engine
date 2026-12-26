class SonicCacheManager {
  Future<Never> directory() async => throw UnsupportedError('Local cache is unavailable on web.');
  Future<Null> find(String id) async => null;
}
