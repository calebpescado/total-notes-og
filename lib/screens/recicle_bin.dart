import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:focused_menu/focused_menu.dart';
import 'package:focused_menu/modals.dart';
import 'package:intl/intl.dart';
import 'package:note_app/constants/colors.dart';
import 'package:note_app/data/note_data.dart';
import 'package:note_app/models/note.dart';

import 'package:flutter_gen/gen_l10n/app_localization.dart';
import 'package:note_app/my_icons_icons.dart';
import 'package:provider/provider.dart';

class RecicleBinScreen extends StatefulWidget {
  final VoidCallback onNoteRecovered;

  const RecicleBinScreen({super.key, required this.onNoteRecovered});

  @override
  State<RecicleBinScreen> createState() => _RecicleBinScreenState();
}

class _RecicleBinScreenState extends State<RecicleBinScreen> {
  bool isGridView = true;
  bool sorted = false;

  List<String> sortNotesMode = [];
  String selectedSortMode = '';

  // Función para ordenar la lista según el modo de clasificación y la dirección
  void sortNotes() {
    if (selectedSortMode == AppLocalizations.of(context)!.sortByName) {
      deletedNotes.sort((a, b) =>
          !sorted ? b.title.compareTo(a.title) : a.title.compareTo(b.title));
    } else if (selectedSortMode ==
        AppLocalizations.of(context)!.sortByContentLength) {
      deletedNotes.sort((a, b) => !sorted
          ? b.content.length.compareTo(a.content.length)
          : a.content.length.compareTo(b.content.length));
    } else if (selectedSortMode ==
        AppLocalizations.of(context)!.sortByModifiedTime) {
      deletedNotes.sort((a, b) => !sorted
          ? b.lastModified.compareTo(a.lastModified)
          : a.lastModified.compareTo(b.lastModified));
    }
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
                child: Column(children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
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
                      Text(AppLocalizations.of(context)!.recicleBinText,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontSize: screenFactor * 0.06,
                          )),
                    ],
                  ),
                  SizedBox(
                    height: screenFactor * 0.0575,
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
                              }
                            },
                            items: sortNotesMode.map((String language) {
                              return DropdownMenuItem<String>(
                                value: language,
                                child: Text(
                                  language,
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
                          )
                        ],
                      ),
                      Row(
                        children: [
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
                          IconButton(
                            onPressed: () async {
                              final result = await confirmDeleteAllDialog(
                                  context, screenFactor);
                              if (result != null && result) {
                                Provider.of<NoteData>(context, listen: false)
                                    .deleteAllDeletedNotes();
                                setState(() {});
                              }
                            },
                            icon: Icon(
                              Icons.delete_forever_rounded,
                              size: screenFactor * 0.08,
                              color: Theme.of(context).colorScheme.onSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Expanded(
                      child: deletedNotes.isNotEmpty
                          ? isGridView
                              ? MasonryGridView.builder(
                                  gridDelegate:
                                      const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2),
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  itemCount: deletedNotes.length,
                                  itemBuilder: (context, index) {
                                    // Aquí debes construir el widget que representa una nota
                                    return notesCard(
                                        context, index, screenFactor, 7);
                                  },
                                )
                              : ListView.builder(
                                  itemCount: deletedNotes.length,
                                  itemBuilder: ((context, index) {
                                    return notesCard(
                                        context, index, screenFactor, 3);
                                  }))
                          : Center(
                              child: Text(
                                  AppLocalizations.of(context)!.emptyNotes,
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: screenFactor * 0.05,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary))))
                ]));
          })),
    );
  }
}

Card notesCard(
    BuildContext context, int index, double screenFactor, int maxLines) {
  return Card(
      margin: EdgeInsets.only(bottom: screenFactor * 0.02),
      color: Theme.of(context).colorScheme.primary,
      shadowColor: Theme.of(context).colorScheme.primary,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
          padding: EdgeInsets.all(screenFactor * 0.02),
          child: ListTile(
              onTap: () async {
                final result =
                    await confirmRecoverDialog(context, screenFactor);
                if (result != null && result) {
                  Provider.of<NoteData>(context, listen: false)
                      .addNewNote(deletedNotes[index]);
                  Provider.of<NoteData>(context, listen: false)
                      .deleteDeletedNotes(deletedNotes[index]);
                }
              },
              title: RichText(
                overflow: TextOverflow.fade,
                maxLines: maxLines,
                text: TextSpan(
                  text: '${deletedNotes[index].title} \n',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: screenFactor * 0.045,
                  ),
                  children: [
                    TextSpan(
                      text: deletedNotes[index].content.toString(),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontWeight: FontWeight.normal,
                        fontSize: screenFactor * 0.025,
                      ),
                    )
                  ],
                ),
              ),
              subtitle: Padding(
                padding: EdgeInsets.only(top: screenFactor * 0.025),
                child: Text(
                  DateFormat('EEE MMM d, yyyy h:mm a')
                      .format(deletedNotes[index].lastModified),
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: screenFactor * 0.02,
                      fontWeight: FontWeight.w400,
                      color: Colors.black),
                ),
              ),
              trailing: FocusedMenuHolder(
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
                              await confirmDeleteDialog(context, screenFactor);
                          if (result != null && result) {
                            Provider.of<NoteData>(context, listen: false)
                                .deleteDeletedNotes(deletedNotes[index]);
                          }
                        },
                        backgroundColor: Colors.red.shade700,
                        trailingIcon: const Icon(
                          Icons.delete_rounded,
                          color: Colors.white,
                        )),
                    FocusedMenuItem(
                        title: Text(
                                        AppLocalizations.of(context)!.recoverTitle,
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: screenFactor * 0.03,
                              color: Colors.white),
                        ),
                        backgroundColor: Colors.green,
                        onPressed: () async {
                          final result =
                              await confirmRecoverDialog(context, screenFactor);
                          if (result != null && result) {
                            Provider.of<NoteData>(context, listen: false)
                                .addNewNote(deletedNotes[index]);
                            Provider.of<NoteData>(context, listen: false)
                                .deleteDeletedNotes(deletedNotes[index]);
                          }
                        },
                        trailingIcon: const Icon(
                          MyIcons.recycle_icon,
                          color: Colors.white,
                        )),
                  ],
                  child: Icon(
                    Icons.more_vert_rounded,
                    size: screenFactor * 0.06,
                  )))));
}

Future<dynamic> confirmDeleteDialog(BuildContext context, double screenFactor) {
  return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.primary,
          icon: const Icon(
            Icons.info,
            color: Colors.grey,
          ),
          title: Text(
            AppLocalizations.of(context)!.deleteDialog,
            style: TextStyle(
                fontFamily: 'Poppins',
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: screenFactor * 0.05),
          ),
          content:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: SizedBox(
                  width: 60,
                  child: Text(
                    AppLocalizations.of(context)!.yes,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontSize: screenFactor * 0.03),
                  ),
                )),
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: SizedBox(
                  width: 60,
                  child: Text(
                    AppLocalizations.of(context)!.no,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontSize: screenFactor * 0.03),
                  ),
                )),
          ]),
        );
      });
}

Future<dynamic> confirmDeleteAllDialog(
    BuildContext context, double screenFactor) {
  return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.primary,
          icon: const Icon(
            Icons.info,
            color: Colors.grey,
          ),
          title: Text(
            AppLocalizations.of(context)!.deleteAllNotes,
            style: TextStyle(
                fontFamily: 'Poppins',
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: screenFactor * 0.05),
          ),
          content:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: SizedBox(
                  width: 60,
                  child: Text(
                    AppLocalizations.of(context)!.yes,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontSize: screenFactor * 0.03),
                  ),
                )),
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: SizedBox(
                  width: 60,
                  child: Text(
                    AppLocalizations.of(context)!.no,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontSize: screenFactor * 0.03),
                  ),
                )),
          ]),
        );
      });
}

Future<dynamic> confirmRecoverDialog(
    BuildContext context, double screenFactor) {
  return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.primary,
          icon: const Icon(
            Icons.info,
            color: Colors.grey,
          ),
          title: Text(
            AppLocalizations.of(context)!.recoverDialog,
            style: TextStyle(
                fontFamily: 'Poppins',
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: screenFactor * 0.0475),
          ),
          content:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: SizedBox(
                  width: 60,
                  child: Text(
                    AppLocalizations.of(context)!.yes,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontSize: screenFactor * 0.03),
                  ),
                )),
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: SizedBox(
                  width: 60,
                  child: Text(
                    AppLocalizations.of(context)!.no,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.black,
                        fontSize: screenFactor * 0.03),
                  ),
                )),
          ]),
        );
      });
}
