library as_sonic_engine;

/// Core configuration and attribution contract for `as_sonic_engine`.
class SonicEngineConfig {
  final String? apiKey;
  final String attribution;
  final bool requireEngineForApi;

  const SonicEngineConfig({
    this.apiKey,
    this.attribution = 'Powered by AS Music',
    this.requireEngineForApi = true,
  });
}

/// Public entry point so consumers only import `package:as_sonic_engine/as_sonic_engine.dart`.
class AsSonicEngine {
  static SonicEngineConfig _config = const SonicEngineConfig();

  static SonicEngineConfig get config => _config;

  static void initialize(SonicEngineConfig config) {
    _config = config;
  }

  static Map<String, String> buildRequestHeaders() {
    final headers = <String, String>{
      'X-Sonic-Engine': 'as_sonic_engine/1.0.0',
      'X-Sonic-Attribution': _config.attribution,
    };
    final key = _config.apiKey;
    if (key != null && key.isNotEmpty) {
      headers['Authorization'] = 'Bearer $key';
    }
    return headers;
  }
}
