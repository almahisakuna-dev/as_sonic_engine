import 'package:flutter/foundation.dart';
import '../models/sonic_track.dart';
import '../models/sonic_playback_status.dart';
class SonicEngineState extends ChangeNotifier {
  SonicTrack? current; List<SonicTrack> queue=[]; int index=0;
  SonicPlaybackStatus playback=const SonicPlaybackStatus();
  bool shuffle=false; String repeat='off';
  void setCurrent(SonicTrack? t){current=t;notifyListeners();}
  void setQueue(List<SonicTrack> q,int i){queue=List.unmodifiable(q);index=i;notifyListeners();}
  void setPlayback(SonicPlaybackStatus s){playback=s;notifyListeners();}
}
