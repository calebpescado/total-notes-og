import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:note_app/constants/colors.dart';
import 'package:note_app/models/elements.dart';
import 'package:note_app/models/folder.dart';
import 'package:note_app/models/note.dart';

class HiveDataBase {
  //reference our box
  final _myBox = Hive.box("notesBox");

  // ...

  void saveData(List<Note> allNote) {
    List<List<dynamic>> allNotesFormatted = [];

    for (var note in allNote) {
      List<dynamic> noteFormatted = [
        note.id,
        note.title,
        note.content
            .map((element) {
              if (element is TextElement) {
                // Convierte el elemento de texto a un formato adecuado
                return {
                  'type': 'text',
                  'text': element.controller.text,
                };
              } else if (element is TodoElement) {
                // Convierte el elemento de texto a un formato adecuado
                return {
                  'type': 'todo',
                  'text': element.controller.text,
                  'isCompleted': element.isCompleted
                };
              } else if (element is ImageElement) {
                // Convierte el elemento de texto a un formato adecuado
                return {
                  'type': 'image',
                  'imagePath': element.imagePath,
                };
              } else if (element is AudioElement) {
                return {'type': 'audio', 'audioPath': element.audioPath};
              }
              // Maneja otros tipos de elementos aquí si es necesario
              return null;
            })
            .where((element) => element != null)
            .toList(),
        note.lastModified,
        note.colorId,
        note.noteFolders
            .map((folder) => {'name': folder.name, 'colorId': folder.colorId})
            .toList(),
        note.createdTime,
        note.noteImagePath,
        note.isPinned,
        note.isLocked,
      ];
      allNotesFormatted.add(noteFormatted);
    }

    _myBox.put('ALL_NOTES', allNotesFormatted);
  }

  List<Note> readData() {
    List savedNotes = _myBox.get('ALL_NOTES') ?? [];
    List<Note> allNotes = [];

    for (var i = 0; i < savedNotes.length; i++) {
      int id = savedNotes[i][0];
      String title = savedNotes[i][1];
      List<Elements> content = savedNotes[i][2]
          .map((elementData) {
            if (elementData['type'] == 'text') {
              // Convierte el elemento de texto a un TextElement
              return TextElement(
                  controller: TextEditingController(text: elementData['text']));
            } else if (elementData['type'] == 'todo') {
              return TodoElement(
                  controller: TextEditingController(text: elementData['text']),
                  isCompleted: elementData['isCompleted']);
            } else if (elementData['type'] == 'image') {
              return ImageElement(imagePath: elementData['imagePath']);
            } else if (elementData['type'] == 'audio') {
              return AudioElement(audioPath: elementData['audioPath']);
            }
            // Maneja otros tipos de elementos aquí si es necesario
            return null;
          })
          .cast<Elements>()
          .toList();
      DateTime lastModified = savedNotes[i][3];
      int colorId = savedNotes[i][4];
      List<Folder> folders = savedNotes[i][5]
          .map((folder) {
            return Folder(name: folder['name'], colorId: folder['colorId']);
          })
          .cast<Folder>()
          .toList();
      DateTime createdTime =
          savedNotes[i][6] is DateTime ? savedNotes[i][6] : DateTime.now();
      String noteImagePath = savedNotes[i][7];
      bool isPinned = savedNotes[i].length == 9 ? savedNotes[i][8] : false;
      bool isLocked = savedNotes[i].length == 10 ? savedNotes[i][9] : false;

      Note note = Note(
        id: id,
        title: title,
        content: content,
        lastModified: lastModified,
        createdTime: createdTime,
        colorId: colorId,
        noteFolders: folders,
        noteImagePath: noteImagePath,
        isPinned: isPinned,
        isLocked: isLocked,
      );

      allNotes.add(note);
    }

    return allNotes;
  }

  void saveFolders(List<Folder> allFolders) {
    List<List<dynamic>> allFoldersFormatted = [];

    for (var folder in allFolders) {
      List<dynamic> folderFormatted = [folder.name, folder.colorId];

      allFoldersFormatted.add(folderFormatted);
    }
    _myBox.put('ALL_FOLDERS', allFoldersFormatted);
  }

  List<Folder> readFolders() {
    List savedFolders = _myBox.get('ALL_FOLDERS') ?? [];
    List<Folder> allFolders = [];

    for (var i = 0; i < savedFolders.length; i++) {
      String name = savedFolders[i][0];
      int colorId = savedFolders[i][1];

      Folder folder = Folder(name: name, colorId: colorId);

      allFolders.add(folder);
    }

    return allFolders;
  }

  void saveNoteColor(int colorId) {
    _myBox.put('NOTE_COLOR', colorId);
  }

  Color readNoteColor() {
    final int colorId = _myBox.get('NOTE_COLOR') ??
        backgroundColors.indexOf(backgroundColors[0]);
    if (backgroundColors.indexOf(backgroundColors[colorId]) == colorId) {
      return backgroundColors[colorId];
    } else {
      return backgroundColors[colorId];
    }
  }

  void saveFolderColor(int colorId) {
    _myBox.put('FOLDER_COLOR', colorId);
  }

  Color readFolderColor() {
    final int colorId = _myBox.get('FOLDER_COLOR') ??
        backgroundColors.indexOf(backgroundColors[0]);
    if (backgroundColors.indexOf(backgroundColors[colorId]) == colorId) {
      return backgroundColors[colorId];
    } else {
      return backgroundColors[colorId];
    }
  }

  void savePin(String newPin) {
    _myBox.put('PIN', newPin);
  }

  String readPin() {
    return _myBox.get('PIN') ?? '';
  }

  //write deleted data
  void saveDeletedData(List<Note> allNote) {
    List<List<dynamic>> allNotesFormatted = [];

    for (var note in allNote) {
      List<dynamic> noteFormatted = [
        note.id,
        note.title,
        note.content
            .map((element) {
              if (element is TextElement) {
                // Convierte el elemento de texto a un formato adecuado
                return {
                  'type': 'text',
                  'text': element.controller.text,
                };
              } else if (element is TodoElement) {
                // Convierte el elemento de texto a un formato adecuado
                return {
                  'type': 'todo',
                  'text': element.controller.text,
                  'isCompleted': element.isCompleted
                };
              }
              // Maneja otros tipos de elementos aquí si es necesario
              return null;
            })
            .where((element) => element != null)
            .toList(),
        note.lastModified,
        note.colorId,
        note.noteFolders
            .map((folder) => {'name': folder.name, 'colorId': folder.colorId})
            .toList(),
        note.createdTime,
        note.noteImagePath,
        note.isPinned,
        note.isLocked,
      ];
      allNotesFormatted.add(noteFormatted);
    }

    _myBox.put('ALL_DELETED_NOTES', allNotesFormatted);
  }

  List<Note> readDeletedData() {
    List savedNotes = _myBox.get('ALL_DELETED_NOTES') ?? [];
    List<Note> allNotes = [];

    for (var i = 0; i < savedNotes.length; i++) {
      int id = savedNotes[i][0];
      String title = savedNotes[i][1];
      List<Elements> content = savedNotes[i][2]
          .map((elementData) {
            if (elementData['type'] == 'text') {
              // Convierte el elemento de texto a un TextElement
              return TextElement(
                  controller: TextEditingController(text: elementData['text']));
            } else if (elementData['type'] == 'todo') {
              return TodoElement(
                  controller: TextEditingController(text: elementData['text']),
                  isCompleted: elementData['isCompleted']);
            }
            // Maneja otros tipos de elementos aquí si es necesario
            return null;
          })
          .cast<Elements>()
          .toList();
      DateTime lastModified = savedNotes[i][3];
      int colorId = savedNotes[i][4];
      List<Folder> folders = savedNotes[i][5]
          .map((folder) {
            return Folder(name: folder['name'], colorId: folder['colorId']);
          })
          .cast<Folder>()
          .toList();
      DateTime createdTime =
          savedNotes[i][6] is DateTime ? savedNotes[i][6] : DateTime.now();
      String noteImagePath = savedNotes[i][7];
      bool isPinned = savedNotes[i][8] ?? false;
      bool isLocked = savedNotes[i].length == 10 ? savedNotes[i][9] : false;

      Note note = Note(
        id: id,
        title: title,
        content: content,
        lastModified: lastModified,
        createdTime: createdTime,
        colorId: colorId,
        noteFolders: folders,
        noteImagePath: noteImagePath,
        isPinned: isPinned,
        isLocked: isLocked,
      );

      allNotes.add(note);
    }

    return allNotes;
  }
}
