import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:focused_menu/focused_menu.dart';
import 'package:focused_menu/modals.dart';
import 'package:intl/intl.dart';
import 'package:note_app/constants/colors.dart';
import 'package:note_app/models/elements.dart';
import 'package:note_app/models/folder.dart';
import 'package:note_app/models/note.dart';
import 'package:note_app/data/note_data.dart';
import 'package:note_app/my_icons_icons.dart';

import 'package:note_app/screens/edit.dart';
import 'package:note_app/screens/recicle_bin.dart';
import 'package:note_app/screens/settings.dart';
import 'package:provider/provider.dart';

import 'package:flutter_gen/gen_l10n/app_localization.dart';
import 'package:share_plus/share_plus.dart';

class NotesByCategory extends StatefulWidget {
  final Folder folder;
  const NotesByCategory({super.key, required this.folder});

  @override
  State<NotesByCategory> createState() => _NotesByCategoryState();
}

class _NotesByCategoryState extends State<NotesByCategory> {
  List<Note> filteredNotes = [];

  List<String> sortNotesMode = [];
  String selectedSortMode = '';

  bool sorted = false;
  bool isGridView = true;

  @override
  void initState() {
    super.initState();
    Provider.of<NoteData>(context, listen: false).prepareData();
    filteredNotes = notes;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    selectedSortMode = AppLocalizations.of(context)!.sortByContentLength;
    sortNotesMode = [
      AppLocalizations.of(context)!.sortByName,
      AppLocalizations.of(context)!.sortByModifiedTime,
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
      filterNotes();
    }
    setState(() {
      filteredNotes = filteredNotes
          .where((note) =>
              note.title.toLowerCase().contains(searchText.toLowerCase()))
          .toList();
    });
  }

  void filterNotes() {
    filteredNotes = notes
        .where((note) =>
            note.noteFolders.any((folder) => folder.name == widget.folder.name))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    filterNotes();
    return Consumer<NoteData>(
      builder: (BuildContext context, NoteData value, Widget? child) =>
          Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: OrientationBuilder(builder: (context, orientation) {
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
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          size: screenFactor * 0.08,
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                      ),
                      Text(
                        widget.folder.name,
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: screenFactor * 0.06,
                            color: Theme.of(context).colorScheme.onPrimary),
                      ),
                      PopupMenuButton(
                          color: Theme.of(context).colorScheme.primary,
                          icon: Icon(
                            Icons.more_vert,
                            size: screenFactor * 0.08,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                          itemBuilder: ((context) => [
                                PopupMenuItem(
                                    onTap: () {
                                      Navigator.of(context)
                                          .push(CupertinoPageRoute(
                                        builder: (context) {
                                          return SettingsScreen(
                                              notes: filteredNotes,
                                              onRestored: () {
                                                filteredNotes = notes;
                                                setState(() {});
                                              });
                                        },
                                      ));
                                    },
                                    child: ListTile(
                                      title: Text(
                                        AppLocalizations.of(context)!
                                            .settingsTitle,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary,
                                            fontSize: screenFactor * 0.04),
                                      ),
                                      trailing: Icon(
                                        Icons.settings,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary,
                                      ),
                                    )),
                                PopupMenuItem(
                                    onTap: () {
                                      Navigator.of(context)
                                          .push(CupertinoPageRoute(
                                        builder: (context) {
                                          return RecicleBinScreen(
                                            onNoteRecovered: () {
                                              filterNotes();
                                            },
                                          );
                                        },
                                      ));
                                    },
                                    child: ListTile(
                                      title: Text(
                                        AppLocalizations.of(context)!
                                            .recicleBinText,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary,
                                            fontSize: screenFactor * 0.04),
                                      ),
                                      trailing: Icon(
                                        MyIcons.recycle_bin_icon,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary,
                                      ),
                                    )),
                              ]))
                    ],
                  ),
                  SizedBox(
                    height: screenFactor * 0.025,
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
                        hintText: AppLocalizations.of(context)!.searchNotes,
                        hintStyle: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: screenFactor * 0.0375,
                            color: Theme.of(context).hintColor),
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(left: screenFactor * 0.0175),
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
                  Expanded(
                      child: filteredNotes.isNotEmpty
                          ? isGridView
                              ? MasonryGridView.builder(
                                  gridDelegate:
                                      const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2),
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  itemCount: filteredNotes.length,
                                  itemBuilder: (context, index) {
                                    // Aquí debes construir el widget que representa una nota
                                    return notesCard(
                                        context, index, screenFactor, 7);
                                  },
                                )
                              : ListView.builder(
                                  itemCount: filteredNotes.length,
                                  itemBuilder: ((context, index) {
                                    return notesCard(
                                        context, index, screenFactor, 5);
                                  }))
                          : Center(
                              child: Text(
                                  AppLocalizations.of(context)!.emptyNotes,
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: screenFactor * 0.05,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary)))),
                  const SizedBox(
                    height: 30,
                  )
                ],
              ),
            );
          }),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (BuildContext context) => const EditScreen(),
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
                isLocked: result[4],
              );
              Provider.of<NoteData>(context, listen: false).addNewNote(newNote);
            }
          },
          backgroundColor: const Color(0xFF427dde),
          child: const Icon(
            Icons.add,
            color: Colors.white,
            size: 38,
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
                final result = await Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (BuildContext context) =>
                        EditScreen(note: filteredNotes[index]),
                  ),
                );
                if (result != null) {
                  int originalIndex = notes.indexOf(filteredNotes[index]);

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

  int randomColorId() {
    Random random = Random();
    return random.nextInt(backgroundColors.length);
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
                  'Pick the color you want to set to the note',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: screenFactor * 0.04),
                ),
                content: Container(
                  width: 100,
                  height: 200,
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
        AppLocalizations.of(context)!.sortByModifiedTime) {
      filteredNotes.sort((a, b) => !sorted
          ? b.lastModified.compareTo(a.lastModified)
          : a.lastModified.compareTo(b.lastModified));
    }
  }
}
