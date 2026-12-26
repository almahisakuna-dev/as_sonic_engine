import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

import '../player/sonic_audio_handler.dart';
import 'sonic_engine_config.dart';

class SonicEngineInitializer {
  static Future<SonicAudioHandler?> initialize({required bool enabled, required SonicEngineConfig config}) async {
    if (!enabled || kIsWeb) {
      return null;
    }

    return AudioService.init<SonicAudioHandler>(
      builder: SonicAudioHandler.new,
      config: AudioServiceConfig(
        androidNotificationChannelId: config.notificationChannelId,
        androidNotificationChannelName: config.notificationChannelName,
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: config.notificationIcon,
      ),
    );
  }
}
