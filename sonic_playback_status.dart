enum SonicStatus { idle, loading, ready, playing, paused, completed, error }
class SonicPlaybackStatus {
  const SonicPlaybackStatus({this.status=SonicStatus.idle,this.position=Duration.zero,
    this.duration=Duration.zero,this.speed=1,this.error});
  final SonicStatus status; final Duration position,duration; final double speed; final Object? error;
  bool get isPlaying => status == SonicStatus.playing;
}
