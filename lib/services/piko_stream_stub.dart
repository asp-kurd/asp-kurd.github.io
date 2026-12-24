import 'dart:typed_data';
import 'dart:ui' as ui;

/// بێ WebCodecs (مۆبایلێ ناڤخۆیی یان براوزەرێ کەڤن) ➔ وێنەیێ ڕاوەستیای
class PikoStream {
  static bool get supported => false;
  PikoStream(Uint8List data);
  int get count => 0;
  bool get failed => true;
  bool get ready => false;
  int get last => -1;
  ui.Image? at(int k) => null;
  void dispose() {}
}
