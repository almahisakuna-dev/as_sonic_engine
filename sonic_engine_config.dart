import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';
class SonicEngineConfig {
  const SonicEngineConfig({this.backgroundPlayback=true,this.volume=1,this.speed=1,
    this.shuffle=false,this.repeat='off',this.cacheEnabled=true,this.notifications=true,
    this.notificationChannelId='as_sonic_engine.playback',this.notificationChannelName='AS Music Playback',this.notificationIcon='mipmap/ic_launcher',this.maxRetries=2,this.retryDelayMs=700});
  final String notificationChannelId, notificationChannelName, notificationIcon;
  final bool backgroundPlayback,shuffle,cacheEnabled,notifications;
  final double volume,speed; final String repeat; final int maxRetries,retryDelayMs;
  factory SonicEngineConfig.fromYaml(String source) {
    final root=loadYaml(source) as YamlMap;
    final p=root['playback'] as YamlMap?; final q=root['queue'] as YamlMap?;
    final c=root['cache'] as YamlMap?; final n=root['notification'] as YamlMap?;
    final e=root['error_handling'] as YamlMap?;
    return SonicEngineConfig(backgroundPlayback:p?['background_playback'] != false,
      volume:(p?['default_volume'] as num?)?.toDouble() ?? 1,
      speed:(p?['default_speed'] as num?)?.toDouble() ?? 1,
      shuffle:q?['shuffle']==true,repeat:'${q?['repeat'] ?? 'off'}',
      cacheEnabled:c?['enabled'] != false,notifications:n?['enabled'] != false,
      maxRetries:(e?['max_retries'] as int?) ?? 2,retryDelayMs:(e?['retry_delay_ms'] as int?) ?? 700);
  }
  static Future<SonicEngineConfig> loadAsset([String path='config/as_sonic_engine.yaml']) async =>
    SonicEngineConfig.fromYaml(await rootBundle.loadString(path));
}
