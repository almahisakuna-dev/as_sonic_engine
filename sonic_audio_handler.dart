import 'package:audio_service/audio_service.dart';

import '../models/sonic_playback_status.dart';
import '../models/sonic_track.dart';
import 'sonic_media_item.dart';

class SonicAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  Future<void> Function()? _playCallback;
  Future<void> Function()? _pauseCallback;
  Future<void> Function()? _stopCallback;
  Future<void> Function(Duration position)? _seekCallback;
  Future<void> Function()? _nextCallback;
  Future<void> Function()? _previousCallback;

  void bindControls({
    required Future<void> Function() onPlay,
    required Future<void> Function() onPause,
    required Future<void> Function() onStop,
    required Future<void> Function(Duration position) onSeek,
    required Future<void> Function() onNext,
    required Future<void> Function() onPrevious,
  }) {
    _playCallback = onPlay;
    _pauseCallback = onPause;
    _stopCallback = onStop;
    _seekCallback = onSeek;
    _nextCallback = onNext;
    _previousCallback = onPrevious;
  }

  void publishTrack(SonicTrack? track) {
    mediaItem.add(track == null ? null : SonicMediaItem.fromTrack(track));
  }

  void publishQueue(List<SonicTrack> tracks) {
    queue.add(tracks.map(SonicMediaItem.fromTrack).toList(growable: false));
  }

  void publishPlaybackState({
    required SonicPlaybackStatus status,
    required bool playing,
    required int queueIndex,
    required bool shuffle,
    required String repeat,
  }) {
    final controls = <MediaControl>[
      MediaControl.skipToPrevious,
      playing ? MediaControl.pause : MediaControl.play,
      MediaControl.skipToNext,
    ];

    playbackState.add(
      PlaybackState(
        controls: controls,
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0, 1, 2],
        processingState: _audioProcessingState(status.status),
        playing: playing,
        updatePosition: status.position,
        bufferedPosition: status.position,
        speed: status.speed,
        queueIndex: queueIndex,
        shuffleMode: shuffle
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
        repeatMode: switch (repeat) {
          'one' => AudioServiceRepeatMode.one,
          'all' => AudioServiceRepeatMode.all,
          _ => AudioServiceRepeatMode.none,
        },
      ),
    );
  }

  @override
  Future<void> play() async {
    await _playCallback?.call();
  }

  @override
  Future<void> pause() async {
    await _pauseCallback?.call();
  }

  @override
  Future<void> stop() async {
    await _stopCallback?.call();
  }

  @override
  Future<void> seek(Duration position) async {
    await _seekCallback?.call(position);
  }

  @override
  Future<void> skipToNext() async {
    await _nextCallback?.call();
  }

  @override
  Future<void> skipToPrevious() async {
    await _previousCallback?.call();
  }

  static AudioProcessingState _audioProcessingState(SonicStatus status) =>
      switch (status) {
        SonicStatus.idle => AudioProcessingState.idle,
        SonicStatus.loading => AudioProcessingState.loading,
        SonicStatus.ready || SonicStatus.paused || SonicStatus.playing =>
          AudioProcessingState.ready,
        SonicStatus.completed => AudioProcessingState.completed,
        SonicStatus.error => AudioProcessingState.error,
      };
}
