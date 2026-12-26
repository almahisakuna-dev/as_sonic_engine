import 'package:audio_service/audio_service.dart';
import '../models/sonic_track.dart';
class SonicNotificationManager {
 static MediaItem mediaItem(SonicTrack t)=>MediaItem(id:t.id,title:t.title,artist:t.artist,
  artUri:t.artworkUrl==null?null:Uri.tryParse(t.artworkUrl!),
  duration:t.durationMs==null?null:Duration(milliseconds:t.durationMs!));
}
