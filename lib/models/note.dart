
import 'package:flutter/material.dart';
import 'package:note_app/models/elements.dart';
import 'package:note_app/models/folder.dart';
import 'package:undo/undo.dart';

class Note {
  int id;
  String title;
  List<Elements> content;
  DateTime lastModified;
  int colorId;
  String? noteImagePath;
  List<Folder> noteFolders;
  DateTime createdTime;
  ChangeStack? changeStack;
  bool isPinned;
  bool isLocked;

  Note({
    this.noteImagePath,
    this.changeStack,
    required this.id,
    required this.title,
    required this.content,
    required this.lastModified,
    required this.createdTime,
    required this.colorId,
    required this.noteFolders,
    required this.isPinned,
    required this.isLocked,
  });
}

String pinToAccesNote = '';
List<Note> deletedNotes = [];
List<Note> notes = [];
List<Note> pinnedNotes = [];
List<Folder> folders = [];
Color noteColor = const Color(0xFFFFFFFF);
Color folderColor = Colors.yellow.shade800;
