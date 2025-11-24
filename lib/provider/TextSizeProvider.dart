import 'package:flutter/material.dart';

class TextSizeProvider extends ChangeNotifier {
  double _textSize = 15;

  double get textSize => _textSize;

  void updateSize(double newSize) {
    _textSize = newSize;
    notifyListeners();
  }
}
