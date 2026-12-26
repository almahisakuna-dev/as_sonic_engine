import 'dart:async';

import '../core/sonic_engine_config.dart';
import '../core/sonic_engine_state.dart';
import '../events/sonic_engine_errors.dart';
import '../models/sonic_track.dart';
import '../models/sonic_playback_status.dart';
import '../platform/sonic_platform_interface.dart';
import '../queue/sonic_queue_manager.dart';
import '../utils/sonic_logger.dart';
import '../utils/sonic_retry_policy.dart';
import 'sonic_audio_handler.dart';

class SonicPlayer {
  SonicPlayer(
    this.platform,
    this.config,
    this.state, {
    this.handler,
    SonicLogger logger = const SonicLogger(),
  })  : _logger = logger,
        _retry = SonicRetryPolicy(
          maxRetries: config.maxRetries,
          delay: Duration(milliseconds: config.retryDelayMs),
        ) {
    _subs.add(platform.positionStream.listen(_onPosition));
    _subs.add(platform.durationStream.listen((duration) {
      _emit(duration: duration ?? Duration.zero);
    }));
    _subs.add(platform.playingStream.listen(_onPlayingChanged));
  }

  final SonicPlatformInterface platform;
  final SonicEngineConfig config;
  final SonicEngineState state;
  final SonicAudioHandler? handler;
  final SonicLogger _logger;
  final SonicRetryPolicy _retry;
  final List<StreamSubscription<dynamic>> _subs = [];
  final SonicQueueManager queueManager = SonicQueueManager();

  bool _busy = false;
  bool _completionHandled = false;

  void _onPosition(Duration position) {
    _emit(position: position);
    final duration = platform.duration;
    if (_completionHandled ||
        state.playback.status != SonicStatus.playing ||
        duration == null ||
        duration <= const Duration(seconds: 1) ||
        position < duration - const Duration(milliseconds: 450)) {
      return;
    }
    _beginTrackCompletion();
  }

  void _onPlayingChanged(bool isPlaying) {
    final wasPlaying = state.playback.status == SonicStatus.playing;
    _emit(status: isPlaying ? SonicStatus.playing : SonicStatus.paused);
    if (!isPlaying && wasPlaying) {
      final duration = platform.duration;
      final position = platform.position;
      if (duration != null &&
          duration > const Duration(seconds: 1) &&
          position >= duration - const Duration(milliseconds: 600)) {
        _beginTrackCompletion();
      }
    }
  }

  void _beginTrackCompletion() {
    if (_completionHandled) {
      return;
    }
    _completionHandled = true;
    unawaited(_handleTrackCompletion());
  }

  Future<void> _handleTrackCompletion() async {
    try {
      if (queueManager.repeat == 'one') {
        await platform.seek(Duration.zero);
        unawaited(_startPlatformPlayback());
        _emit(status: SonicStatus.playing, position: Duration.zero);
        _completionHandled = false;
        return;
      }

      final next = queueManager.nextIndex();
      if (next == null) {
        _emit(status: SonicStatus.completed);
        return;
      }

      queueManager.index = next;
      final track = queueManager.current;
      if (track != null) {
        await playTrack(
          track,
          queue: queueManager.queue.items,
          startIndex: next,
        );
      }
    } catch (error, stackTrace) {
      _logger.error(error, stackTrace);
      _emit(status: SonicStatus.error, error: error);
    }
  }

  void _emit({
    Duration? position,
    Duration? duration,
    SonicStatus? status,
    Object? error,
  }) {
    final previous = state.playback;
    state.setPlayback(
      SonicPlaybackStatus(
        status: status ?? previous.status,
        position: position ?? previous.position,
        duration: duration ?? previous.duration,
        speed: previous.speed,
        error: error,
      ),
    );
    refreshNotificationState();
  }

  void refreshNotificationState() {
    final current = state.current;
    handler?.publishQueue(queueManager.queue.items);
    handler?.publishTrack(current);
    handler?.publishPlaybackState(
      status: state.playback,
      playing: state.playback.status == SonicStatus.playing,
      queueIndex: queueManager.index,
      shuffle: queueManager.shuffle,
      repeat: queueManager.repeat,
    );
  }

  Future<void> playTrack(
    SonicTrack track, {
    List<SonicTrack>? queue,
    int startIndex = 0,
  }) async {
    if (_busy) {
      throw const SonicEngineException(
        'A playback operation is already running.',
      );
    }

    _busy = true;
    _completionHandled = false;
    try {
      if (queue != null) {
        queueManager.set(queue, startIndex);
      } else {
        queueManager.set([track], 0);
      }
      state.setQueue(queueManager.queue.items, queueManager.index);
      _emit(status: SonicStatus.loading, position: Duration.zero);

      await _retry.run(() => platform.load(track));
      state.setCurrent(track);
      await platform.setVolume(config.volume);
      await platform.setSpeed(state.playback.speed == 1
          ? config.speed
          : state.playback.speed);
      unawaited(_startPlatformPlayback());
      _emit(status: SonicStatus.playing);
    } catch (error, stackTrace) {
      _logger.error(error, stackTrace);
      _emit(status: SonicStatus.error, error: error);
      throw SonicEngineException(
        'Could not start playback.',
        cause: error,
      );
    } finally {
      _busy = false;
    }
  }

  Future<void> play() async {
    unawaited(_startPlatformPlayback());
    _emit(status: SonicStatus.playing);
  }

  Future<void> _startPlatformPlayback() async {
    try {
      await platform.play();
    } catch (error, stackTrace) {
      _logger.error(error, stackTrace);
      _emit(status: SonicStatus.error, error: error);
    }
  }

  Future<void> pause() async {
    await platform.pause();
    _emit(status: SonicStatus.paused);
  }

  Future<void> toggle() async {
    if (platform.playing) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> stop() async {
    await platform.stop();
    _emit(status: SonicStatus.idle, position: Duration.zero);
  }

  Future<void> seek(Duration position) => platform.seek(position);

  Future<void> setSpeed(double value) async {
    await platform.setSpeed(value);
    final old = state.playback;
    state.setPlayback(
      SonicPlaybackStatus(
        status: old.status,
        position: old.position,
        duration: old.duration,
        speed: value,
        error: old.error,
      ),
    );
    refreshNotificationState();
  }

  Future<void> next() async {
    final nextIndex = queueManager.nextIndex();
    if (nextIndex == null) {
      return;
    }
    queueManager.index = nextIndex;
    final track = queueManager.current;
    if (track != null) {
      await playTrack(
        track,
        queue: queueManager.queue.items,
        startIndex: nextIndex,
      );
    }
  }

  Future<void> previous() async {
    if (platform.position > const Duration(seconds: 3)) {
      await platform.seek(Duration.zero);
      return;
    }
    final previousIndex = queueManager.previousIndex();
    if (previousIndex == null) {
      await platform.seek(Duration.zero);
      return;
    }
    queueManager.index = previousIndex;
    final track = queueManager.current;
    if (track != null) {
      await playTrack(
        track,
        queue: queueManager.queue.items,
        startIndex: previousIndex,
      );
    }
  }

  Future<void> dispose() async {
    for (final subscription in _subs) {
      await subscription.cancel();
    }
    await platform.dispose();
  }
}
