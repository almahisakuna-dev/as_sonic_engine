import '../models/sonic_track.dart';
abstract interface class SonicPlatformInterface {
 Future<void> load(SonicTrack track); Future<void> play(); Future<void> pause();
 Future<void> stop(); Future<void> seek(Duration position); Future<void> setVolume(double value);
 Future<void> setSpeed(double value); Future<void> dispose();
 Stream<Duration> get positionStream; Stream<Duration?> get durationStream;
 Stream<bool> get playingStream; Duration get position; Duration? get duration; bool get playing;
}
