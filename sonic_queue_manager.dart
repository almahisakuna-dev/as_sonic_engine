import 'dart:math';

import '../models/sonic_track.dart';
import 'sonic_queue.dart';

class SonicQueueManager {
  final SonicQueue queue = SonicQueue();
  int index = 0;
  bool shuffle = false;
  String repeat = 'off';
  final Random _random = Random();

  void set(List<SonicTrack> tracks, int start) {
    queue.replace(tracks);
    index = tracks.isEmpty ? 0 : start.clamp(0, tracks.length - 1).toInt();
  }

  SonicTrack? get current =>
      queue.items.isEmpty ? null : queue.items[index];

  int? nextIndex() {
    final length = queue.items.length;
    if (length == 0) {
      return null;
    }

    if (shuffle && length > 1) {
      var candidate = _random.nextInt(length);
      // Avoid selecting the same item when another queue item is available.
      if (candidate == index) {
        candidate = (candidate + 1 + _random.nextInt(length - 1)) % length;
      }
      return candidate;
    }

    if (index < length - 1) {
      return index + 1;
    }
    if (repeat == 'all') {
      return 0;
    }
    return null;
  }

  int? previousIndex() {
    final length = queue.items.length;
    if (length == 0) {
      return null;
    }
    if (index > 0) {
      return index - 1;
    }
    return repeat == 'all' ? length - 1 : null;
  }
}
