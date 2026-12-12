import 'dart:io';
import 'dart:math';

import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:focused_menu/focused_menu.dart';
import 'package:focused_menu/modals.dart';
import 'package:intl/intl.dart';
import 'package:note_app/constants/colors.dart';
import 'package:note_app/models/elements.dart';
import 'package:note_app/models/flushbar.dart';
import 'package:note_app/models/folder.dart';
import 'package:note_app/models/note.dart';
import 'package:note_app/data/note_data.dart';
import 'package:note_app/my_icons_icons.dart';

import 'package:note_app/screens/edit.dart';
import 'package:note_app/screens/notes_by_category.dart';
import 'package:note_app/screens/recicle_bin.dart';
import 'package:note_app/screens/settings.dart';
import 'package:provider/provider.dart';

import 'package:flutter_gen/gen_l10n/app_localization.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> filteredNotes = [];
  List<Note> filteredPinnedNotes = [];
  List<Folder> filteredFolders = [];

  List<String> sortNotesMode = [];
  String selectedSortMode = '';

  bool sorted = false;
  bool isGridView = false;

  bool isFolderSelected =
      false; // Variable para rastrear el estado de selección del botón de carpeta
  bool isNoteSelected =
      true; // Variable para rastrear el estado de selección del botón de nota

  bool canAccesNote = false;

  final TextEditingController _categoryControler = TextEditingController();

  String enteredPinToAccessNote = '';
  final TextEditingController _firstDigitOfPinController =
      TextEditingController();
  final TextEditingController _secondDigitOfPinController =
      TextEditingController();
  final TextEditingController _thirdDigitOfPinController =
      TextEditingController();
  final TextEditingController _fourthDigitOfPinController =
      TextEditingController();

  final TextEditingController _firstDigitOfNewPinController =
      TextEditingController();
  final TextEditingController _secondDigitOfNewPinController =
      TextEditingController();
  final TextEditingController _thirdDigitOfNewPinController =
      TextEditingController();
  final TextEditingController _fourthDigitOfNewPinController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<NoteData>(context, listen: false).prepareData();
    filteredFolders = folders;
    filteredNotes = notes;
    filteredPinnedNotes = pinnedNotes;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    selectedSortMode = AppLocalizations.of(context)!.sortByContentLength;
    sortNotesMode = [
      AppLocalizations.of(context)!.sortByName,
      AppLocalizations.of(context)!.sortByModifiedTime,
      AppLocalizations.of(context)!.sortByCreatedDate,
      AppLocalizations.of(context)!.sortByContentLength
    ];
  }

  getRandomColor() {
    Random random = Random();
    return backgroundColors[random.nextInt(backgroundColors.length)];
  }

  void changeSortMode(String sortMode) {
    setState(() {
      selectedSortMode = sortMode;
    });
  }

  void onSearchTextChanged(String searchText) {
    if (searchText == '') {
      resetFiltered();
    } else if (isNoteSelected) {
      setState(() {
        filteredNotes = notes
            .where((note) =>
                note.title.toLowerCase().contains(searchText.toLowerCase()))
            .toList();
        filteredPinnedNotes = pinnedNotes
            .where((note) =>
                note.title.toLowerCase().contains(searchText.toLowerCase()))
            .toList();

        filteredFolders = folders
            .where((folder) =>
                folder.name.toLowerCase().contains(searchText.toLowerCase()))
            .toList();
      });
    } else {
      setState(() {});
    }
  }

  int countNotesInFolder(List<Note> notes, String folderName) {
    return notes
        .where((note) =>
            note.noteFolders.any((folder) => folder.name == folderName))
        .length;
  }

  void resetPinNotes() {
    filteredPinnedNotes =
        pinnedNotes.where((note) => note.isPinned == true).toList();
    pinnedNotes = notes.where((note) => note.isPinned == true).toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    resetPinNotes();
    return Consumer<NoteData>(
      builder: (BuildContext context, NoteData value, Widget? child) =>
          SafeArea(
        child: WillPopScope(
          onWillPop: () {
            exit(0);
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: OrientationBuilder(builder: (context, orientation) {
              double screenFactor;
              if (orientation == Orientation.portrait) {
                screenFactor = MediaQuery.of(context).size.width;
              } else {
                screenFactor = MediaQuery.of(context).size.height;
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Notes',
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 25,
                              color: Theme.of(context).colorScheme.onPrimary),
                        ),
                        PopupMenuButton(
                          icon: Icon(
                            Icons.more_vert_sharp,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: screenFactor * 0.08,
                          ),
                          color: Theme.of(context).colorScheme.primary,
                          itemBuilder: (context) {
                            return [
                              PopupMenuItem(
                                  child: ListTile(
                                onTap: () {
                                  Navigator.of(context).push(CupertinoPageRoute(
                                    builder: (context) => SettingsScreen(
                                      notes: notes,
                                      onRestored: () {
                                        resetFiltered();
                                      },
                                    ),
                                  ));
                                },
                                title: Text(
                                  AppLocalizations.of(context)!.settingsTitle,
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: screenFactor * 0.04,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary),
                                ),
                                trailing: const Icon(Icons.settings),
                              )),
                              PopupMenuItem(
                                  child: ListTile(
                                onTap: () {
                                  Navigator.of(context).push(CupertinoPageRoute(
                                    builder: (context) => RecicleBinScreen(
                                      onNoteRecovered: () {
                                        resetFiltered();
                                        resetPinNotes();
                                        setState(() {});
                                      },
                                    ),
                                  ));
                                },
                                title: Text(
                                  AppLocalizations.of(context)!.recicleBinText,
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: screenFactor * 0.04,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary),
                                ),
                                trailing: const Icon(MyIcons.recycle_bin_icon),
                              )),
                              PopupMenuItem(
                                  child: ListTile(
                                onTap: () {
                                  showAboutAppDialog(context, screenFactor);
                                },
                                title: Text(
                                  AppLocalizations.of(context)!
                                      .aboutAppSettingsOption,
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary,
                                      fontSize: screenFactor * 0.04),
                                ),
                                trailing: const Icon(Icons.info),
                              ))
                            ];
                          },
                        )
                      ],
                    ),
                    SizedBox(
                      height: screenFactor * 0.15,
                      child: TextField(
                        onChanged: onSearchTextChanged,
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: screenFactor * 0.04,
                            color: Theme.of(context).colorScheme.onSecondary),
                        decoration: InputDecoration(
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                          hintText: isNoteSelected
                              ? AppLocalizations.of(context)!.searchNotes
                              : AppLocalizations.of(context)!.searchFolders,
                          hintStyle: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: screenFactor * 0.0375,
                              color: Theme.of(context).hintColor),
                          prefixIcon: Padding(
                            padding:
                                EdgeInsets.only(left: screenFactor * 0.0175),
                            child: Icon(
                              Icons.search_rounded,
                              size: screenFactor * 0.0575,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          fillColor: Theme.of(context).colorScheme.primary,
                          filled: true,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide:
                                const BorderSide(color: Colors.transparent),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide:
                                const BorderSide(color: Colors.transparent),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                sorted = !sorted;

                                sortNotes();
                                setState(() {});
                              },
                              icon: Icon(
                                sorted
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                size: screenFactor * 0.08,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                            DropdownButton<String>(
                              dropdownColor:
                                  Theme.of(context).scaffoldBackgroundColor,
                              value: selectedSortMode,
                              onChanged: (String? newSortMode) {
                                if (newSortMode != null) {
                                  changeSortMode(newSortMode);
                                  sortNotes();
                                }
                              },
                              items: sortNotesMode.map((String language) {
                                return DropdownMenuItem<String>(
                                  value: language,
                                  child: Text(
                                    language,
                                    maxLines: null,
                                    style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: screenFactor * 0.04,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onBackground),
                                  ),
                                );
                              }).toList(),
                              underline: Container(
                                // Elimina la línea de abajo
                                height: 0,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {
                            isGridView = !isGridView;
                            setState(() {});
                          },
                          icon: Icon(
                            isGridView
                                ? Icons.list_alt_rounded
                                : Icons.grid_view_rounded,
                            size: screenFactor * 0.08,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (isNoteSelected && pinnedNotes.isNotEmpty)
                       Text(
                                        AppLocalizations.of(context)!.pinnedNotesTitle,
                        textAlign: TextAlign.start,
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 20),
                      ),
                    if (isNoteSelected && pinnedNotes.isNotEmpty)
                      Expanded(
                          flex: 1,
                          child: GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 8,
                            ),
                            scrollDirection: Axis.horizontal,
                            itemCount: filteredPinnedNotes.length,
                            itemBuilder: (context, index) {
                              return pinnedNotesCard(
                                  context, index, screenFactor, 3);
                            },
                          )),
                     Text(
                                        AppLocalizations.of(context)!.notesTitle,
                      textAlign: TextAlign.start,
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20),
                    ),
                    Expanded(
                        flex: 4,
                        child: isNoteSelected
                            ? filteredNotes.isNotEmpty
                                ? isGridView
                                    ? MasonryGridView.builder(
                                        gridDelegate:
                                            const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2),
                                        mainAxisSpacing: 0,
                                        crossAxisSpacing: 5,
                                        itemCount: filteredNotes.length,
                                        itemBuilder: (context, index) {
                                          // Aquí debes construir el widget que representa una nota
                                          return notesCard(
                                              context, index, screenFactor, 7);
                                        },
                                      )
                                    : ListView.builder(
                                        itemCount: filteredNotes.length,
                                        itemBuilder: (context, index) {
                                          return notesCard(
                                              context, index, screenFactor, 5);
                                        },
                                      )
                                : Center(
                                    child: Text(
                                        AppLocalizations.of(context)!
                                            .emptyNotes,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: screenFactor * 0.05,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary)))
                            : filteredFolders.isNotEmpty
                                ? isGridView
                                    ? MasonryGridView.builder(
                                        gridDelegate:
                                            const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2),
                                        mainAxisSpacing: 0,
                                        crossAxisSpacing: 5,
                                        itemCount: folders.length,
                                        itemBuilder: (context, index) {
                                          // Aquí debes construir el widget que representa una nota
                                          return foldersCard(
                                              context, index, screenFactor);
                                        },
                                      )
                                    : SizedBox(
                                        height: screenFactor * 0.5,
                                        child: ListView.builder(
                                          itemCount: folders.length,
                                          itemBuilder: (context, index) {
                                            return foldersCard(
                                                context, index, screenFactor);
                                          },
                                        ),
                                      )
                                : Center(
                                    child: Text(
                                        AppLocalizations.of(context)!
                                            .emptyFolders,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: screenFactor * 0.05,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary))))
                  ],
                ),
              );
            }),
            floatingActionButton: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 12.0, left: 8, right: 8, bottom: 6),
                        child: Container(
                          width: 35,
                          height: 35,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isFolderSelected
                                ? Colors.grey.shade300
                                : Colors
                                    .transparent, // Color del fondo cuando se selecciona
                          ),
                          child: IconButton(
                            onPressed: () {
                              setState(() {
                                isFolderSelected = true;
                                isNoteSelected = false;
                              });
                              // Acción al presionar el botón de carpeta
                            },
                            icon: Icon(
                              MyIcons.folder_open_empty,
                              color:
                                  isFolderSelected ? Colors.blue : Colors.grey,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            bottom: 12.0, left: 8, right: 8, top: 6),
                        child: Container(
                          width: 35,
                          height: 35,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isNoteSelected
                                ? Colors.grey.shade300
                                : Colors
                                    .transparent, // Color del fondo cuando se selecciona
                          ),
                          child: IconButton(
                            onPressed: () {
                              setState(() {
                                isNoteSelected = true;
                                isFolderSelected = false;
                              });
                              // Acción al presionar el botón de nota
                            },
                            icon: Icon(
                              MyIcons.file,
                              color: isNoteSelected
                                  ? const Color(0xFF2272F3)
                                  : const Color(0xFFACACAD),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                isNoteSelected
                    ? FloatingActionButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (BuildContext context) =>
                                  const EditScreen(),
                            ),
                          );
                          if (result != null) {
                            Note newNote = Note(
                              id: notes.length,
                              title: result[0],
                              content: result[1],
                              noteImagePath: result[2],
                              lastModified: DateTime.now(),
                              createdTime: DateTime.now(),
                              colorId: randomColorId(),
                              noteFolders: [],
                              changeStack: result[3],
                              isPinned: false,
                              isLocked: false,
                            );
                            Provider.of<NoteData>(context, listen: false)
                                .addNewNote(newNote);
                          }
                          filteredNotes = notes;
                        },
                        backgroundColor: const Color(0xFF2272F3),
                        child: const Icon(
                          MyIcons.file,
                          color: Colors.white,
                          size: 30,
                        ),
                      )
                    : FloatingActionButton(
                        onPressed: () async {
                          final result =
                              await showCreateCategoryDialog(context);
                          if (result != null && result[0]) {
                            setState(() {
                              Provider.of<NoteData>(context, listen: false)
                                  .addNewFolder(result[1]);
                              setState(() {});
                            });
                          }
                        },
                        backgroundColor: const Color(0xFF427dde),
                        child: const Icon(
                          MyIcons.folder,
                          color: Colors.white,
                          size: 30,
                        ),
                      )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Card notesCard(
      BuildContext context, int index, double screenFactor, int maxLines) {
    final element = filteredNotes[index].content.isNotEmpty
        ? filteredNotes[index].content[0]
        : TextElement(controller: TextEditingController(text: 'note content'));
    return Card(
      key: Key(filteredNotes[index].id.toString()),
      margin: EdgeInsets.only(bottom: screenFactor * 0.02),
      color: Theme.of(context).colorScheme.primary,
      shadowColor: Theme.of(context).colorScheme.primary,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
          padding: EdgeInsets.all(screenFactor * 0.01),
          child: GestureDetector(
              onTap: () async {
                if (filteredNotes[index].isLocked) {
                  showEnterPinForAccesNoteDialog(context, screenFactor, index);
                } else {
                  final result = await Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (BuildContext context) =>
                          EditScreen(note: filteredNotes[index]),
                    ),
                  );
                  if (result != null) {
                    int originalIndex = notes.indexOf(notes[index]);

                    Note editedNote = Note(
                      id: notes[originalIndex].id,
                      colorId: notes[originalIndex].colorId,
                      title: result[0],
                      content: result[1],
                      noteImagePath: result[2],
                      lastModified: DateTime.now(),
                      createdTime: notes[originalIndex].createdTime,
                      noteFolders: notes[originalIndex].noteFolders,
                      changeStack: notes[originalIndex].changeStack,
                      isPinned: notes[originalIndex].isPinned,
                      isLocked: notes[originalIndex].isLocked,
                    );
                    Provider.of<NoteData>(context, listen: false)
                        .deleteNote(notes[index], false);
                    Provider.of<NoteData>(context, listen: false)
                        .addNewNote(editedNote);

                    filteredNotes = notes;
                  }
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: !isGridView
                              ? screenFactor * 0.775
                              : screenFactor * 0.3,
                          child: Text(
                            '${filteredNotes[index].title} \n',
                            maxLines: null,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: screenFactor * 0.04,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: screenFactor * 0.01,
                        ),
                        SizedBox(
                          width: !isGridView
                              ? screenFactor * 0.775
                              : screenFactor * 0.3,
                          child: Text(
                            element is TextElement
                                ? element.controller.text
                                : '',
                            maxLines: 3,
                            overflow: TextOverflow.fade,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.normal,
                              fontSize: screenFactor * 0.03,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: screenFactor * 0.01,
                        ),
                        filteredNotes[index].noteFolders.isNotEmpty
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    MyIcons.category_icon,
                                    color:
                                        Theme.of(context).colorScheme.onPrimary,
                                    size: screenFactor * 0.035,
                                  ),
                                  SizedBox(
                                    width: screenFactor * 0.01,
                                  ),
                                  Text(
                                    '${getFoldersName(index)}',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: screenFactor * 0.025,
                                      fontWeight: FontWeight.w100,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary,
                                    ),
                                  )
                                ],
                              )
                            : const SizedBox(),
                        SizedBox(
                          height: screenFactor * 0.01,
                        ),
                        Text(
                          DateFormat.yMd('en')
                              .format(filteredNotes[index].createdTime),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: screenFactor * 0.025,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w100,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    FocusedMenuHolder(
                        menuWidth: 150,
                        openWithTap: true,
                        onPressed: () {},
                        menuItems: [
                          FocusedMenuItem(
                              title: Text(
                                        AppLocalizations.of(context)!.deleteTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Colors.white),
                              ),
                              onPressed: () async {
                                final result =
                                    await confirmDeleteDialog(context);
                                if (result != null && result) {
                                  Provider.of<NoteData>(context, listen: false)
                                      .deleteNote(filteredNotes[index], true);
                                  setState(() {});
                                }
                              },
                              backgroundColor: Colors.red.shade700,
                              trailingIcon: const Icon(
                                Icons.delete_rounded,
                                color: Colors.white,
                              )),
                          FocusedMenuItem(
                              title: Text(
                                notes[index].isLocked ? 'Unlock' : 'Lock',
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              onPressed: () {
                                Provider.of<NoteData>(context, listen: false)
                                    .changeIsLocked(notes, index);

                                setState(() {
                                  
                                });
                                if (notes[index].isLocked &&
                                    pinToAccesNote == '') {
                                  showCreatePinDialog(
                                      context, screenFactor, index);
                                }
                                setState(() {});
                              },
                              trailingIcon: Icon(
                                notes[index].isLocked
                                    ? Icons.lock_open
                                    : Icons.lock,
                              )),
                          FocusedMenuItem(
                              title: Text(
                                filteredNotes[index].isPinned ?                                         AppLocalizations.of(context)!.unpinTitle
 :                                         AppLocalizations.of(context)!.pinTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              onPressed: () {
                                changeIsPinned(index);
                              },
                              trailingIcon: Icon(
                                filteredNotes[index].isPinned
                                    ? MyIcons.pin_outline
                                    : MyIcons.pin,
                              )),
                          FocusedMenuItem(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              title: Text(
                                        AppLocalizations.of(context)!.shareTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              onPressed: () async {
                                await Share.share(
                                  '${filteredNotes[index].title} \n ${DateFormat('EEE MMM d, yyyy h:mm a').format(filteredNotes[index].lastModified)} \n ${filteredNotes[index].content} ',
                                );
                              },
                              trailingIcon: const Icon(Icons.share)),
                        ],
                        child: Icon(
                          Icons.more_vert_rounded,
                          size: screenFactor * 0.06,
                          color: Theme.of(context).colorScheme.onPrimary,
                        )),
                  ],
                ),
              ))),
    );
  }

  Card pinnedNotesCard(
      BuildContext context, int index, double screenFactor, int maxLines) {
    final element = filteredPinnedNotes[index].content.isNotEmpty
        ? filteredPinnedNotes[index].content[0]
        : TextElement(controller: TextEditingController(text: 'note content'));
    return Card(
      key: Key(filteredPinnedNotes[index].id.toString()),
      margin: EdgeInsets.only(bottom: screenFactor * 0.02),
      color: Theme.of(context).colorScheme.primary,
      shadowColor: Theme.of(context).colorScheme.primary,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
          padding: EdgeInsets.all(screenFactor * 0.01),
          child: GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (BuildContext context) =>
                        EditScreen(note: filteredPinnedNotes[index]),
                  ),
                );
                if (result != null) {
                  int originalIndex =
                      pinnedNotes.indexOf(filteredPinnedNotes[index]);

                  Note editedNote = Note(
                    id: pinnedNotes[originalIndex].id,
                    colorId: pinnedNotes[originalIndex].colorId,
                    title: result[0],
                    content: result[1],
                    noteImagePath: result[2],
                    lastModified: DateTime.now(),
                    createdTime: pinnedNotes[originalIndex].createdTime,
                    noteFolders: pinnedNotes[originalIndex].noteFolders,
                    changeStack: pinnedNotes[originalIndex].changeStack,
                    isPinned: true,
                    isLocked: pinnedNotes[originalIndex].isLocked,
                  );
                  Provider.of<NoteData>(context, listen: false)
                      .deleteNote(pinnedNotes[index], false);
                  Provider.of<NoteData>(context, listen: false)
                      .addNewNote(editedNote);

                  resetFiltered();
                  resetPinNotes();
                }
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: screenFactor * 0.15,
                          child: Text(
                            '${filteredPinnedNotes[index].title} \n',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: screenFactor * 0.018,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: screenFactor * 0.01,
                        ),
                        SizedBox(
                          width: screenFactor * 0.15,
                          child: Text(
                            element is TextElement
                                ? element.controller.text
                                : '',
                            maxLines: 4,
                            overflow: TextOverflow.fade,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.normal,
                              fontSize: screenFactor * 0.015,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: screenFactor * 0.025,
                        ),
                        Text(
                          DateFormat.yMd('en')
                              .format(filteredPinnedNotes[index].createdTime),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: screenFactor * 0.015,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w100,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    FocusedMenuHolder(
                        menuWidth: 150,
                        openWithTap: true,
                        onPressed: () {},
                        menuItems: [
                          FocusedMenuItem(
                              title: Text(
                                        AppLocalizations.of(context)!.deleteTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Colors.white),
                              ),
                              onPressed: () async {
                                final result =
                                    await confirmDeleteDialog(context);
                                if (result != null && result) {
                                  Provider.of<NoteData>(context, listen: false)
                                      .deleteNote(
                                          filteredPinnedNotes[index], true);
                                  setState(() {});
                                }
                              },
                              backgroundColor: Colors.red.shade700,
                              trailingIcon: const Icon(
                                Icons.delete_rounded,
                                color: Color.fromARGB(255, 243, 240, 240),
                              )),
                          FocusedMenuItem(
                              title: Text(
                                        AppLocalizations.of(context)!.lockTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              onPressed: () {},
                              trailingIcon: const Icon(Icons.lock)),
                          FocusedMenuItem(
                              title: Text(
                                filteredPinnedNotes[index].isPinned
                                    ?                                         AppLocalizations.of(context)!.unpinTitle

                                    :                                         AppLocalizations.of(context)!.pinTitle,

                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              onPressed: () {
                                print('ola');
                                outerLoop:
                                for (int i = 0; i < filteredNotes.length; i++) {
                                  for (int b = 0;
                                      b < filteredPinnedNotes.length;
                                      b++) {
                                    if (filteredPinnedNotes[b] ==
                                        filteredNotes[i]) {
                                      print('olaaaaaaa');
                                      changeIsPinned(i);
                                      break outerLoop; // Sale del bucle exterior
                                    }
                                  }
                                }
                              },
                              trailingIcon: Icon(
                                filteredPinnedNotes[index].isPinned
                                    ? MyIcons.pin_outline
                                    : MyIcons.pin,
                              )),
                          FocusedMenuItem(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              title: Text(
                                        AppLocalizations.of(context)!.shareTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              onPressed: () async {
                                await Share.share(
                                  '${filteredPinnedNotes[index].title} \n ${DateFormat('EEE MMM d, yyyy h:mm a').format(filteredPinnedNotes[index].lastModified)} \n ${filteredPinnedNotes[index].content} ',
                                );
                              },
                              trailingIcon: const Icon(Icons.share)),
                        ],
                        child: Icon(
                          Icons.more_vert_rounded,
                          size: screenFactor * 0.06,
                          color: Theme.of(context).colorScheme.onPrimary,
                        )),
                  ],
                ),
              ))),
    );
  }

  GestureDetector foldersCard(
      BuildContext context, int index, double screenFactor) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, CupertinoPageRoute(
          builder: (context) {
            return NotesByCategory(folder: filteredFolders[index]);
          },
        ));
        resetFiltered();
      },
      child: Card(
          margin: EdgeInsets.only(bottom: screenFactor * 0.02),
          shadowColor: Theme.of(context).colorScheme.primary,
          elevation: 0,
          color: Theme.of(context).colorScheme.primary,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: isGridView
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        ListTile(
                            leading: Icon(
                              MyIcons.folder,
                              size: screenFactor * 0.2275,
                              color: backgroundColors[
                                  filteredFolders[index].colorId],
                            ),
                            trailing: FocusedMenuHolder(
                                menuWidth: screenFactor * 0.3,
                                openWithTap: true,
                                onPressed: () {},
                                menuItems: [
                                  FocusedMenuItem(
                                      title: Text(
                                        AppLocalizations.of(context)!.deleteTitle,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: screenFactor * 0.03,
                                            color: Colors.white),
                                      ),
                                      onPressed: () async {
                                        if (filteredFolders[index].name !=
                                            'All Notes') {
                                          final result =
                                              await confirmDeleteDialog(
                                                  context);
                                          if (result != null && result) {
                                            Provider.of<NoteData>(context,
                                                    listen: false)
                                                .deleteCategory(
                                                    filteredFolders[index]);
                                          } else {
                                            Flushbar();
                                          }
                                        }
                                      },
                                      backgroundColor: Colors.red.shade700,
                                      trailingIcon: const Icon(
                                        Icons.delete_rounded,
                                        color: Colors.white,
                                      )),
                                  FocusedMenuItem(
                                      title: Text(
                                        AppLocalizations.of(context)!.pickColorTitle,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: screenFactor * 0.03,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondary),
                                      ),
                                      backgroundColor:
                                          Theme.of(context).colorScheme.primary,
                                      onPressed: () async {
                                        final result =
                                            await showPickColorDialog(context);
                                        if (result != null && result[0]) {
                                          setState(() {
                                            Provider.of<NoteData>(context,
                                                    listen: false)
                                                .changeFolderColor(
                                                    result[1], index);
                                          });
                                        }
                                      },
                                      trailingIcon:
                                          const Icon(Icons.color_lens)),
                                  FocusedMenuItem(
                                      backgroundColor:
                                          Theme.of(context).colorScheme.primary,
                                      title: Text(
                                        AppLocalizations.of(context)!.shareTitle,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: screenFactor * 0.03,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondary),
                                      ),
                                      onPressed: () async {},
                                      trailingIcon: const Icon(Icons.share)),
                                ],
                                child: Icon(
                                  Icons.more_vert_rounded,
                                  size: screenFactor * 0.06,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                ))),
                        SizedBox(
                          height: screenFactor * 0.095,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(0),
                          child: ListTile(
                            title: Text(
                              filteredFolders[index].name,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: screenFactor * 0.035,
                              ),
                            ),
                            subtitle: Text(
                              '${countNotesInFolder(notes, filteredFolders[index].name)} Notes',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.grey,
                                fontWeight: FontWeight.normal,
                                fontSize: screenFactor * 0.035,
                              ),
                            ),
                          ),
                        ),
                      ])
                : ListTile(
                    leading: Icon(
                      MyIcons.folder,
                      size: screenFactor * 0.075,
                      color: backgroundColors[filteredFolders[index].colorId],
                    ),
                    title: Text(
                      filteredFolders[index].name,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: screenFactor * 0.035,
                      ),
                    ),
                    subtitle: Text(
                      '${countNotesInFolder(notes, filteredFolders[index].name)} ${AppLocalizations.of(context)!.notesTitle}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.grey,
                        fontWeight: FontWeight.normal,
                        fontSize: screenFactor * 0.035,
                      ),
                    ),
                    trailing: FocusedMenuHolder(
                        menuWidth: screenFactor * 0.3,
                        openWithTap: true,
                        onPressed: () {},
                        menuItems: [
                          FocusedMenuItem(
                              title: Text(
                                        AppLocalizations.of(context)!.deleteTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Colors.white),
                              ),
                              onPressed: () async {
                                final result =
                                    await confirmDeleteDialog(context);
                                if (result != null && result) {
                                  Provider.of<NoteData>(context, listen: false)
                                      .deleteCategory(filteredFolders[index]);
                                } else {
                                  Flushbar();
                                }
                              },
                              backgroundColor: Colors.red.shade700,
                              trailingIcon: const Icon(
                                Icons.delete_rounded,
                                color: Colors.white,
                              )),
                          FocusedMenuItem(
                              title: Text(
                                        AppLocalizations.of(context)!.pickColorTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              onPressed: () async {
                                final result =
                                    await showPickColorDialog(context);
                                if (result != null && result[0]) {
                                  setState(() {
                                    Provider.of<NoteData>(context,
                                            listen: false)
                                        .changeFolderColor(result[1], index);
                                  });
                                }
                              },
                              trailingIcon: const Icon(Icons.color_lens)),
                          FocusedMenuItem(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              title: Text(
                                        AppLocalizations.of(context)!.shareTitle,
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: screenFactor * 0.03,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                              ),
                              onPressed: () async {},
                              trailingIcon: const Icon(Icons.share)),
                        ],
                        child: Icon(
                          Icons.more_vert_rounded,
                          size: screenFactor * 0.06,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ))),
          )),
    );
  }

  void resetFiltered() {
    setState(() {
      filteredNotes = notes;
      filteredFolders = folders;
    });
  }

  Future<dynamic> confirmDeleteDialog(BuildContext context) {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return OrientationBuilder(builder: (context, orientation) {
            double screenFactor;
            if (orientation == Orientation.portrait) {
              screenFactor = MediaQuery.of(context).size.width;
            } else {
              screenFactor = MediaQuery.of(context).size.height;
            }
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: Icon(
                Icons.info,
                color: Theme.of(context).hintColor,
              ),
              title: Text(
                AppLocalizations.of(context)!.deleteDialog,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: screenFactor * 0.04,
                    color: Theme.of(context).colorScheme.onPrimary),
              ),
              content: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        child: SizedBox(
                          width: screenFactor * 0.1,
                          child: Text(AppLocalizations.of(context)!.yes,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: screenFactor * 0.03,
                                color: Theme.of(context).colorScheme.onPrimary,
                              )),
                        )),
                    ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, false);
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        child: SizedBox(
                          width: screenFactor * 0.1,
                          child: Text(
                            AppLocalizations.of(context)!.no,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: screenFactor * 0.03,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        )),
                  ]),
            );
          });
        });
  }

  Future<dynamic> showAboutAppDialog(
      BuildContext context, double screenFactor) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor:
              Theme.of(context).scaffoldBackgroundColor.withOpacity(.9),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/app_icon.png',
                  scale: 5,
                ),
              ),
              SizedBox(
                height: screenFactor * 0.025,
              ),
              Text(
                'Total Notes',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: screenFactor * 0.04,
                ),
              ),
              SizedBox(
                height: screenFactor * 0.02,
              ),
              Text(
                """Bienvenido a Total Notes, la aplicación perfecta para mantener tus ideas y tareas organizadas. Crea y administra notas de manera sencilla. Personaliza tus carpetas y mantén todo sincronizado en todos tus dispositivos. Simplifica tu vida con Total Notes.""",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: screenFactor * 0.03,
                    fontWeight: FontWeight.w900),
              ),
              SizedBox(
                height: screenFactor * 0.02,
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppLocalizations.of(context)!.versionTitle} 1.0.0', // Reemplaza con la versión actual de tu aplicación
                textAlign: TextAlign.start,

                style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: screenFactor * 0.03,
                    fontWeight: FontWeight.w600),
              ),
              Text(
                '${                                        AppLocalizations.of(context)!.developedByTitle}: Caleb Perez',
                textAlign: TextAlign.start,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: screenFactor * 0.03,
                    fontWeight: FontWeight.w600),
              ),
              SizedBox(
                height: screenFactor * 0.02,
              ),
              // Agrega más información, como contacto, enlaces a redes sociales, etc.
              // Política de privacidad, Términos de servicio, agradecimientos, iconos, capturas de pantalla, información legal, etc.
            ],
          ),
        );
      },
    );
  }

  Future<dynamic> showPickColorDialog(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) {
        return OrientationBuilder(
          builder: (context, orientation) {
            double screenFactor;
            if (orientation == Orientation.portrait) {
              screenFactor = MediaQuery.of(context).size.width;
            } else {
              screenFactor = MediaQuery.of(context).size.height;
            }
            return AlertDialog(
                backgroundColor: Theme.of(context).colorScheme.primary,
                icon: Icon(
                  Icons.color_lens,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                title: Text(
                  AppLocalizations.of(context)!.pickColorToSetToNote,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: screenFactor * 0.04),
                ),
                content: SizedBox(
                  width: screenFactor * 0.1,
                  height: screenFactor * 0.375,
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20),
                    itemCount: backgroundColors.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: (() {
                          Navigator.pop(
                              context, [true, backgroundColors[index]]);
                        }),
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration:
                              BoxDecoration(color: backgroundColors[index]),
                        ),
                      );
                    },
                  ),
                ));
          },
        );
      },
    );
  }

  Future<dynamic> showEnterPinForAccesNoteDialog(
      BuildContext context, double screenFactor, int index) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.primary,
          icon: Icon(
            Icons.lock,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
          title: Text(
                                                    AppLocalizations.of(context)!.enterPinToAccesNote,

            style: TextStyle(
                fontFamily: 'Poppins',
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: screenFactor * 0.04),
          ),
          content: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.primary),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PinBox(controller: _firstDigitOfPinController),
                  PinBox(controller: _secondDigitOfPinController),
                  PinBox(controller: _thirdDigitOfPinController),
                  PinBox(controller: _fourthDigitOfPinController),
                ],
              ),
            ),
          ),
          actions: [
            GestureDetector(
              onTap: () async {
                enteredPinToAccessNote = _firstDigitOfPinController.text +
                    _secondDigitOfPinController.text +
                    _thirdDigitOfPinController.text +
                    _fourthDigitOfPinController.text;
                if (enteredPinToAccessNote == pinToAccesNote) {
                  final result = await Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (BuildContext context) =>
                          EditScreen(note: filteredNotes[index]),
                    ),
                  );
                  if (result != null) {
                    int originalIndex = notes.indexOf(notes[index]);

                    Note editedNote = Note(
                      id: notes[originalIndex].id,
                      colorId: notes[originalIndex].colorId,
                      title: result[0],
                      content: result[1],
                      noteImagePath: result[2],
                      lastModified: DateTime.now(),
                      createdTime: notes[originalIndex].createdTime,
                      noteFolders: notes[originalIndex].noteFolders,
                      changeStack: notes[originalIndex].changeStack,
                      isPinned: notes[originalIndex].isPinned,
                      isLocked: notes[originalIndex].isLocked,
                    );
                    Provider.of<NoteData>(context, listen: false)
                        .deleteNote(notes[index], false);
                    Provider.of<NoteData>(context, listen: false)
                        .addNewNote(editedNote);

                    filteredNotes = notes;
                  }
                }

                _firstDigitOfPinController.text = '';
                _secondDigitOfPinController.text = '';
                _thirdDigitOfPinController.text = '';
                _fourthDigitOfPinController.text = '';
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                                        AppLocalizations.of(context)!.enterTitle,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 10),
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }

  Future<dynamic> showCreatePinDialog(
      BuildContext context, double screenFactor, int index) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.primary,
          icon: Icon(
            Icons.lock,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
          title: Text(
                                        AppLocalizations.of(context)!.enterNewPin,
            style: TextStyle(
                fontFamily: 'Poppins',
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: screenFactor * 0.04),
          ),
          content: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.primary),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PinBox(controller: _firstDigitOfNewPinController),
                  PinBox(controller: _secondDigitOfNewPinController),
                  PinBox(controller: _thirdDigitOfNewPinController),
                  PinBox(controller: _fourthDigitOfNewPinController),
                ],
              ),
            ),
          ),
          actions: [
            GestureDetector(
              onTap: () async {
                if (_firstDigitOfNewPinController.text.isNotEmpty &&
                    _secondDigitOfNewPinController.text.isNotEmpty &&
                    _thirdDigitOfNewPinController.text.isNotEmpty &&
                    _fourthDigitOfNewPinController.text.isNotEmpty) {
                  String newPin = _firstDigitOfNewPinController.text +
                      _secondDigitOfNewPinController.text +
                      _thirdDigitOfNewPinController.text +
                      _fourthDigitOfNewPinController.text;

                  Provider.of<NoteData>(context, listen: false)
                      .changePin(newPin);
                }

                _firstDigitOfPinController.text = '';
                _secondDigitOfPinController.text = '';
                _thirdDigitOfPinController.text = '';
                _fourthDigitOfPinController.text = '';
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child:  Text(
                                        AppLocalizations.of(context)!.enterTitle,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 10),
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }

  Future<dynamic> showCreateCategoryDialog(BuildContext context) {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return OrientationBuilder(builder: (context, orientation) {
            double screenFactor;
            if (orientation == Orientation.portrait) {
              screenFactor = MediaQuery.of(context).size.width;
            } else {
              screenFactor = MediaQuery.of(context).size.height;
            }
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: Icon(
                Icons.add,
                color: Theme.of(context).hintColor,
              ),
              title: Text(
                                        AppLocalizations.of(context)!.addFolder,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: screenFactor * 0.04,
                    color: Theme.of(context).colorScheme.onPrimary),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'You have to enter a value!';
                      }
                      return null;
                    },
                    controller: _categoryControler,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: screenFactor * 0.0375,
                        color: Theme.of(context).colorScheme.onPrimary),
                    decoration: InputDecoration(
                        hintText: 'Add category name',
                        hintStyle: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: screenFactor * 0.0375,
                            color: Theme.of(context).hintColor)),
                  ),
                  SizedBox(
                    height: screenFactor * 0.0575,
                  ),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    ElevatedButton(
                        onPressed: () {
                          if (_categoryControler.text.isNotEmpty) {
                            Navigator.pop(context, [
                              true,
                              Folder(name: _categoryControler.text, colorId: 0)
                            ]);
                          } else {
                            FlushBar.showMessage(
                                    message:
                                        'You have to enter a value for folders name!',
                                    messageColor: Colors.white,
                                    backgroundColor: Colors.red,
                                    messageTextSize: 15,
                                    duration: const Duration(seconds: 2),
                                    isDismissible: true,
                                    icon: null,
                                    iconColor:
                                        Theme.of(context).colorScheme.onPrimary,
                                    iconSize: 15)
                                .show(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        child: SizedBox(
                          width: screenFactor * 0.1,
                          child: Text('Ok',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: screenFactor * 0.03,
                                color: Theme.of(context).colorScheme.onPrimary,
                              )),
                        )),
                    SizedBox(
                      width: screenFactor * 0.02,
                    ),
                    ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context, false);
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        child: SizedBox(
                          width: screenFactor * 0.175,
                          child: Text(
                                        AppLocalizations.of(context)!.dismissTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: screenFactor * 0.03,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        )),
                  ]),
                ],
              ),
            );
          });
        });
  }

  int randomColorId() {
    Random random = Random();
    return random.nextInt(backgroundColors.length);
  }

  // Función para ordenar la lista según el modo de clasificación y la dirección
  void sortNotes() {
    if (selectedSortMode == AppLocalizations.of(context)!.sortByName) {
      filteredNotes.sort((a, b) =>
          !sorted ? b.title.compareTo(a.title) : a.title.compareTo(b.title));
    } else if (selectedSortMode ==
        AppLocalizations.of(context)!.sortByContentLength) {
      filteredNotes.sort((a, b) => !sorted
          ? b.content.length.compareTo(a.content.length)
          : a.content.length.compareTo(b.content.length));
    } else if (selectedSortMode ==
        AppLocalizations.of(context)!.sortByCreatedDate) {
      filteredNotes.sort((a, b) => !sorted
          ? b.createdTime.compareTo(a.createdTime)
          : a.createdTime.compareTo(b.createdTime));
    } else if (selectedSortMode ==
        AppLocalizations.of(context)!.sortByModifiedTime) {
      filteredNotes.sort((a, b) => !sorted
          ? b.lastModified.compareTo(a.lastModified)
          : a.lastModified.compareTo(b.lastModified));
    }
  }

  getFoldersName(int index) {
    for (int i = 0; i < filteredNotes.length;) {
      return filteredNotes[index].noteFolders[i].name;
    }
  }

  void changeIsPinned(int index) {
    Provider.of<NoteData>(context, listen: false).changeIsPinned(notes, index);
    resetPinNotes();
    setState(() {});
  }

  void lockNote(int index, screenFactor) {
    showEnterPinForAccesNoteDialog(context, screenFactor, index);
  }
}

class PinBox extends StatelessWidget {
  const PinBox({
    super.key,
    required TextEditingController controller,
  }) : _controller = controller;

  final TextEditingController _controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      width: 40,
      child: TextField(
        controller: _controller,
        onChanged: (value) {
          if (value.length == 1) {
            FocusScope.of(context).nextFocus();
          }
        },
        style: TextStyle(
            fontFamily: 'Poppins',
            color: Theme.of(context).colorScheme.onPrimary,
            fontSize: 10),
        decoration: InputDecoration(
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none),
            filled: true,
            fillColor: Theme.of(context).scaffoldBackgroundColor),
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [
          LengthLimitingTextInputFormatter(1),
          FilteringTextInputFormatter.digitsOnly
        ],
      ),
    );
  }
}
