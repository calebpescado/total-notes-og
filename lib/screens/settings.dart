import 'package:flutter/material.dart';
import 'package:note_app/data/note_data.dart';
import 'package:note_app/main.dart';
import 'package:note_app/models/flushbar.dart';
import 'package:note_app/models/language.dart';
import 'package:note_app/models/note.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localization.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen(
      {super.key, required this.notes, required this.onRestored});

  final List<Note> notes;
  final Function onRestored;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.settingsTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontSize: screenFactor * 0.06),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: screenFactor * 0.08,
                  ),
                  ListTile(
                    contentPadding: const EdgeInsets.all(0),
                    title: Text(
                      AppLocalizations.of(context)!.darkModeSettingsOption,
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: screenFactor * 0.04),
                    ),
                    trailing: Switch(
                      activeColor: Provider.of<NoteData>(context).isDarkTheme
                          ? Colors.white
                          : Colors.black,
                      value: Provider.of<NoteData>(context, listen: false)
                          .isDarkTheme,
                      onChanged: (value) {
                        value
                            ? Provider.of<NoteData>(context, listen: false)
                                .setDarkTheme()
                            : Provider.of<NoteData>(context, listen: false)
                                .setLightTheme();
                      },
                    ),
                  ),
                  ListTile(
                      contentPadding: const EdgeInsets.all(0),
                      title: Text(
                        AppLocalizations.of(context)!.selectAppLanguage,
                        style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontSize: screenFactor * 0.04),
                      ),
                      trailing: DropdownButton(
                          underline: const SizedBox(),
                          icon: Icon(
                            Icons.language,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: 50,
                          ),
                          items: Language.languageList()
                              .map((language) => DropdownMenuItem<Language>(
                                  value: language,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        language.flag,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 30),
                                      ),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text(
                                        language.name,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 20),
                                        textAlign: TextAlign.left,
                                      )
                                    ],
                                  )))
                              .toList(),
                          onChanged: (Language? language) {
                            if (language != null) {
                              MainApp.setLocale(
                                  context, Locale(language.languageCode));
                            }
                          })),
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    title: Text(AppLocalizations.of(context)!.resetPinTitle),
                    trailing: IconButton(
                      icon: Icon(
                        Icons.restore,
                        size: 40,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                      onPressed: () {
                        pinToAccesNote = '';
                        for (int i = 0; i < widget.notes.length; i++) {
                          widget.notes[i].isLocked = false;
                          print('ieieji');
                          setState(() {});
                        }
                        widget.onRestored;
                        FlushBar.showMessage(
                                message: 'PIN restored succesfully!',
                                messageColor:
                                    Theme.of(context).colorScheme.onPrimary,
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                                messageTextSize: 15,
                                duration: const Duration(seconds: 2),
                                isDismissible: true,
                                icon: null,
                                iconColor:
                                    Theme.of(context).colorScheme.onPrimary,
                                iconSize: 15)
                            .show(context);
                      },
                    ),
                  )
                ],
              ),
            );
          })),
    );
  }
}
