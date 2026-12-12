import 'package:flutter/material.dart';

abstract class Elements {
  final String elementType;

  Elements({required this.elementType});
}

class TextElement extends Elements {
  final TextEditingController controller;
  TextElement({required this.controller}) : super(elementType: 'text');
}

class TodoElement extends Elements {
  final TextEditingController controller;
  bool isCompleted;

  TodoElement({required this.controller, required this.isCompleted})
      : super(elementType: 'todo');
}

class ImageElement extends Elements {
  final String imagePath;

  ImageElement({required this.imagePath}) : super(elementType: 'image');
}

class AudioElement extends Elements {
  final String audioPath;

  AudioElement({required this.audioPath}) : super(elementType: 'audio');
}
