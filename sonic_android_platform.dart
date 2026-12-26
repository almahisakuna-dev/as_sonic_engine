import 'package:just_audio/just_audio.dart';
import '../models/sonic_track.dart';
import '../utils/sonic_url_validator.dart';
import 'sonic_platform_interface.dart';
class SonicAndroidPlatform implements SonicPlatformInterface {
 final AudioPlayer _player=AudioPlayer();
 @override Future<void> load(SonicTrack track) async {
  if(track.isLocal) { await _player.setFilePath(track.localPath!); return; }
  final raw=track.url;
  if(raw==null || raw.trim().isEmpty) throw const FormatException('Audio source URL is missing.');
  await _player.setAudioSource(AudioSource.uri(SonicUrlValidator.parse(raw)));
 }
 @override Future<void> play()=>_player.play();
 @override Future<void> pause()=>_player.pause();
 @override Future<void> stop()=>_player.stop();
 @override Future<void> seek(Duration p)=>_player.seek(p);
 @override Future<void> setVolume(double v)=>_player.setVolume(v.clamp(0,1).toDouble());
 @override Future<void> setSpeed(double v)=>_player.setSpeed(v.clamp(.5,2).toDouble());
 @override Future<void> dispose()=>_player.dispose();
 @override Stream<Duration> get positionStream=>_player.positionStream;
 @override Stream<Duration?> get durationStream=>_player.durationStream;
 @override Stream<bool> get playingStream=>_player.playingStream;
 @override Duration get position=>_player.position;
 @override Duration? get duration=>_player.duration;
 @override bool get playing=>_player.playing;
}
