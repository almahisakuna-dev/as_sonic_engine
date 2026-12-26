import 'sonic_engine_config.dart';
import 'sonic_engine_factory.dart';
import 'sonic_engine_state.dart';
import 'sonic_engine_initializer.dart';
import '../player/sonic_player.dart';
import '../player/sonic_audio_handler.dart';

class SonicEngine {
  SonicEngine._(this.config, this.state, this.player, this.handler);

  static SonicEngine? _instance;

  static SonicEngine get instance => _instance ??
      (throw StateError('SonicEngine.initialize() must be called first.'));

  final SonicEngineConfig config;
  final SonicEngineState state;
  final SonicPlayer player;
  final SonicAudioHandler? handler;

  static Future<SonicEngine> initialize({SonicEngineConfig? config}) async {
    if (_instance != null) {
      return _instance!;
    }

    final engineConfig = config ?? const SonicEngineConfig();
    final audioHandler = await SonicEngineInitializer.initialize(
      config: engineConfig,
      enabled: engineConfig.notifications && engineConfig.backgroundPlayback,
    );
    final engineState = SonicEngineState();
    final sonicPlayer = SonicPlayer(
      SonicEngineFactory.create(),
      engineConfig,
      engineState,
      handler: audioHandler,
    );

    audioHandler?.bindControls(
      onPlay: sonicPlayer.play,
      onPause: sonicPlayer.pause,
      onStop: sonicPlayer.stop,
      onSeek: sonicPlayer.seek,
      onNext: sonicPlayer.next,
      onPrevious: sonicPlayer.previous,
    );

    return _instance = SonicEngine._(
      engineConfig,
      engineState,
      sonicPlayer,
      audioHandler,
    );
  }

  Future<void> dispose() async {
    await player.dispose();
    state.dispose();
    _instance = null;
  }
}
