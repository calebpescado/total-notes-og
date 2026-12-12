import 'package:flutter/material.dart';
import 'package:note_app/constants/colors.dart';
import 'package:note_app/data/hive_database.dart';
import 'package:note_app/models/folder.dart';
import 'package:note_app/models/note.dart';

class NoteData extends ChangeNotifier {
  final db = HiveDataBase();
  ThemeMode _themeMode = ThemeMode.light;

  bool _isDarkTheme = false;
  bool get isDarkTheme => _isDarkTheme;

  void prepareData() {
    notes = db.readData();
    folders = db.readFolders();
    noteColor = db.readNoteColor();
    folderColor = db.readFolderColor();
    deletedNotes = db.readDeletedData();
    pinToAccesNote = db.readPin();
  }

  void addNewNote(Note newNote) {
    notes.add(newNote);

    notifyListeners();
    db.saveData(notes);
  }

  void changeIsPinned(List<Note> allNotes, int index) {
    allNotes[index].isPinned = !allNotes[index].isPinned;

    notifyListeners();
    db.saveData(allNotes);
  }

  void changeIsLocked(List<Note> allNotes, int index) {
    allNotes[index].isLocked = !allNotes[index].isLocked;

    notifyListeners();
    db.saveData(allNotes);
  }

  void changePin(String newPin) {
    pinToAccesNote = newPin;

    notifyListeners();
    db.savePin(pinToAccesNote);
  }

  void changeNoteColor(Color color, List<Note> allNotes, int index) {
    for (int i = 0; i < backgroundColors.length; i++) {
      if (backgroundColors[i] == color) {
        allNotes[index].colorId = backgroundColors.indexOf(backgroundColors[i]);
        notifyListeners();
        db.saveNoteColor(allNotes[index].colorId);
        db.saveData(allNotes);
      }
    }
  }

  void changeFolderColor(Color color, int index) {
    for (int i = 0; i < backgroundColors.length; i++) {
      if (backgroundColors[i] == color) {
        folders[index].colorId = backgroundColors.indexOf(backgroundColors[i]);
        notifyListeners();
        db.saveFolderColor(folders[index].colorId);
        db.saveFolders(folders);
      }
    }
  }

  void addNewFolder(Folder newFolder) {
    folders.add(newFolder);
    notifyListeners();
    db.saveFolders(folders);
  }

  void deleteCategory(Folder folder) {
    folders.remove(folder);
    notifyListeners();
    db.saveFolders(folders);
  }

  void deleteNote(Note note, bool shouldSendToRecycleBin) {
    notes.remove(note);
    if (shouldSendToRecycleBin) {
      deletedNotes.add(note);
    }
    notifyListeners();
    db.saveData(notes);
    if (shouldSendToRecycleBin) {
      db.saveDeletedData(deletedNotes);
    }
  }

  void deleteDeletedNotes(Note note) {
    deletedNotes.remove(note);

    notifyListeners();
    db.saveDeletedData(deletedNotes);
  }

  void deleteAllDeletedNotes() {
    deletedNotes = [];

    notifyListeners();
    db.saveDeletedData(deletedNotes);
  }

  //themes

  void setLightTheme() {
    _themeMode = ThemeMode.light;
    _isDarkTheme = false;
    notifyListeners();
  }

  void setDarkTheme() {
    _themeMode = ThemeMode.dark;
    _isDarkTheme = true;
    notifyListeners();
  }

  ThemeMode getThemeMode() {
    return _themeMode;
  }
}
