import 'sonic_track.dart';
import 'sonic_playback_status.dart';
sealed class SonicEvent { const SonicEvent(); }
class SonicTrackChanged extends SonicEvent { const SonicTrackChanged(this.track); final SonicTrack? track; }
class SonicStatusChanged extends SonicEvent { const SonicStatusChanged(this.status); final SonicPlaybackStatus status; }
class SonicQueueChanged extends SonicEvent { const SonicQueueChanged(this.tracks); final List<SonicTrack> tracks; }
