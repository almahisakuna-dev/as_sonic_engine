import '../models/sonic_track.dart';
class SonicQueue {
 final List<SonicTrack> _items=[];
 List<SonicTrack> get items=>List.unmodifiable(_items);
 void replace(List<SonicTrack> tracks){_items..clear()..addAll(tracks);}
 void add(SonicTrack track)=>_items.add(track);
 void removeAt(int index){if(index>=0&&index<_items.length)_items.removeAt(index);}
 void move(int from,int to){if(from<0||from>=_items.length)return;if(to>from)to--;to=to.clamp(0,_items.length-1).toInt();final v=_items.removeAt(from);_items.insert(to,v);}
}
