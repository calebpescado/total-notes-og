import 'dart:developer';
import 'dart:io';

import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:focused_menu/focused_menu.dart';
import 'package:focused_menu/modals.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart'
    as ocr;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:note_app/models/elements.dart';
import 'package:note_app/models/flushbar.dart';
import 'package:note_app/my_icons_icons.dart';
import 'package:note_app/screens/home.dart';
import 'package:path_provider/path_provider.dart';
import 'package:undo/undo.dart';
import '../models/note.dart';

import 'package:flutter_gen/gen_l10n/app_localization.dart';

class EditScreen extends StatefulWidget {
  final Note? note;
  const EditScreen({super.key, this.note});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final TextEditingController _titleController = TextEditingController();
  final FlutterTts _flutterTts = FlutterTts();
  final List<String> _ttsLanguageOptions = [
    'en-US',
    'fr-FR',
    'de-DE',
    'it-IT',
    'es-ES',
    'pt-PT',
  ];

  final _textRecognizer = ocr.TextRecognizer();

  String _selectedTtsLanguage = 'en-US';

  List<Elements> _noteContent = [];

  File? _image;
  File? _ocrImage;

  ChangeStack _changes = ChangeStack();

  DateTime? _createdTime;
  DateTime? _lastModified;

  @override
  void initState() {
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _noteContent = widget.note!.content;
      _image = widget.note!.noteImagePath != ''
          ? File(widget.note!.noteImagePath!)
          : null;
      _changes = widget.note!.changeStack != null
          ? widget.note!.changeStack!
          : ChangeStack();
      _createdTime = widget.note!.createdTime;
      _lastModified = widget.note!.lastModified;
    } else {
      _createdTime = DateTime.now();
      _lastModified = DateTime.now();
    }
    _flutterTts.setLanguage(_selectedTtsLanguage);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();

    _textRecognizer.close();
  }

  void changeTtsLanguage(String language) {
    setState(() {
      _selectedTtsLanguage = language;
      _flutterTts.setLanguage(_selectedTtsLanguage);
    });
  }

  Future pickImage(ImageSource source, String purpouse) async {
    try {
      final image = await ImagePicker().pickImage(source: source);

      if (image == null) return;

      final imageTemporary = File(image.path);
      if (purpouse == 'ocr') {
        _ocrImage = imageTemporary;
        setState(() {});
      } else if (purpouse == 'noteImage') {
        final originalFile = File(image.path);
        final appDocumentsDir = await getApplicationDocumentsDirectory();
        const fileName = 'FOTO.jpg';
        final newFile = File('${appDocumentsDir.path}/$fileName');
        await originalFile.copy(newFile.path);
        _image = originalFile;
        setState(() {});
      } else if (purpouse == 'images') {
        final originalFile = File(image.path);
        final appDocumentsDir = await getApplicationDocumentsDirectory();
        const fileName = 'IMAGESOFTHENOTE.jpg';
        final newFile = File('${appDocumentsDir.path}/$fileName');
        await originalFile.copy(newFile.path);
        final imageElement = ImageElement(imagePath: originalFile.path);
        _changes.add(Change(imageElement, () => _noteContent.add(imageElement),
            (oldValue) => _noteContent.remove(imageElement)));
        setState(() {});
      }
    } on PlatformException catch (e) {
      log('Failed to pick _image $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: OrientationBuilder(builder: (context, orientation) {
          double screenFactor;
          if (orientation == Orientation.portrait) {
            screenFactor = MediaQuery.of(context).size.width;
          } else {
            screenFactor = MediaQuery.of(context).size.height;
          }
          return WillPopScope(
            onWillPop: () {
              return _onBackPressed(screenFactor);
            },
            child: Stack(
              fit: StackFit.loose,
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              _onBackPressed(screenFactor);
                            },
                            padding: const EdgeInsets.all(0),
                            icon: Icon(
                              Icons.arrow_back,
                              size: screenFactor * 0.08,
                              color: Theme.of(context).colorScheme.onSecondary,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _changes.undo();
                                  });
                                },
                                padding: const EdgeInsets.all(0),
                                icon: Icon(
                                  Icons.undo_outlined,
                                  size: screenFactor * 0.08,
                                  color:
                                      Theme.of(context).colorScheme.onSecondary,
                                ),
                              ),
                              SizedBox(
                                width: screenFactor * 0.01,
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _changes.redo();
                                  });
                                },
                                padding: const EdgeInsets.all(0),
                                icon: Icon(
                                  Icons.redo_outlined,
                                  size: screenFactor * 0.08,
                                  color:
                                      Theme.of(context).colorScheme.onSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context, [
                                    _titleController.text,
                                    _noteContent,
                                    _image != null ? _image!.path : '',
                                    _changes,
                                  ]);
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.saveTitle,
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: const Color(0xFF2272F3),
                                      fontSize: screenFactor * 0.0575),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(
                        height: screenFactor * 0.03,
                      ),
                      TextField(
                        controller: _titleController,
                        onChanged: (value) {
                          final selection = _titleController.selection;
                          _changes.add(Change(
                              _titleController.text,
                              () => _titleController.text = value,
                              (oldValue) => _titleController.text = oldValue));
                          _titleController.selection = selection;
                        },
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: screenFactor * 0.06,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: AppLocalizations.of(context)!.titleHintText,
                          hintStyle: TextStyle(
                              fontFamily: 'Poppins',
                              color: Theme.of(context).hintColor,
                              fontSize: screenFactor * 0.06),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _noteContent.length +
                              2, // Suma 2 para el elemento al principio y al final
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              // Agrega un elemento al principio, por ejemplo:
                              return GestureDetector(
                                  onTap: () {
                                    showCameraOrGalleryPicker(
                                        screenFactor, 'noteImage');
                                  },
                                  child: _image != null
                                      ? Stack(
                                          alignment: Alignment.topRight,
                                          fit: StackFit.loose,
                                          children: [
                                            Image.file(
                                              File(_image!.path),
                                              fit: BoxFit.fill,
                                            ),
                                            Positioned(
                                              top: 5,
                                              right: 5,
                                              child: Container(
                                                width: screenFactor * 0.08,
                                                height: screenFactor * 0.08,
                                                decoration: BoxDecoration(
                                                    color: Colors.grey.shade400
                                                        .withAlpha(200),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            50)),
                                                child: IconButton(
                                                    onPressed: () {
                                                      _image = null;
                                                      setState(() {});
                                                    },
                                                    icon: Icon(
                                                      Icons.close,
                                                      color: Colors.black,
                                                      size: screenFactor * 0.04,
                                                    )),
                                              ),
                                            ),
                                          ],
                                        )
                                      : Container(
                                          height: screenFactor * 0.5,
                                          decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .secondary),
                                          child: Center(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(Icons.image),
                                                SizedBox(
                                                  width: screenFactor * 0.01,
                                                ),
                                                Text(
                                                  AppLocalizations.of(context)!
                                                      .addNoteImageTitle,
                                                  style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSecondary),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ));
                              // Reemplaza YourFirstWidget con tu widget personalizado
                            }
                            if (index == _noteContent.length + 1) {
                              // Agrega un elemento al final, por ejemplo:
                              return Column(
                                children: [
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Text(
                                    '${AppLocalizations.of(context)!.createdText}: ${DateFormat.yMd('en').format(_createdTime!)}, ${DateFormat.jm('en').format(_createdTime!)}\n${AppLocalizations.of(context)!.lastModifiedText}: ${DateFormat.yMd('en').format(_lastModified!)}, ${DateFormat.jm('en').format(DateTime.now())}',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: screenFactor * 0.0355,
                                        fontWeight: FontWeight.w400,
                                        color: Theme.of(context).hintColor),
                                  ),
                                  const SizedBox(height: 75.0),
                                ],
                              ); // SizedBox con una altura de 75 píxeles al final
                            } else {
                              final element = _noteContent[index -
                                  1]; // Resta 1 para obtener el elemento real
                              return _renderElement(
                                  element, context, index - 1, screenFactor);
                            }
                          },
                        ),
                      )
                    ],
                  ),
                ),
                BottomAppBar(
                  height: 100,
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              onPressed: () {
                                final controller = TextEditingController();
                                final textElement =
                                    TextElement(controller: controller);
                                _changes.add(Change(textElement, () {
                                  _noteContent.add(textElement);
                                },
                                    (oldValue) =>
                                        _noteContent.remove(oldValue)));
                                setState(() {});
                              },
                              padding: const EdgeInsets.all(0),
                              icon: Icon(Icons.text_fields,
                                  size: screenFactor * 0.0575,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary),
                            ),
                            IconButton(
                              onPressed: () {
                                final controller = TextEditingController();
                                final todoElement = TodoElement(
                                    controller: controller, isCompleted: false);
                                _changes.add(Change(todoElement, () {
                                  _noteContent.add(todoElement);
                                },
                                    (oldValue) =>
                                        _noteContent.remove(oldValue)));
                                setState(() {});
                              },
                              padding: const EdgeInsets.all(0),
                              icon: Icon(Icons.checklist_rounded,
                                  size: screenFactor * 0.0575,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary),
                            ),
                            IconButton(
                              onPressed: () {
                                final audioElement =
                                    AudioElement(audioPath: '');
                                _changes.add(Change(audioElement, () {
                                  _noteContent.add(audioElement);
                                },
                                    (oldValue) =>
                                        _noteContent.remove(oldValue)));
                                setState(() {});
                              },
                              padding: const EdgeInsets.all(0),
                              icon: Icon(Icons.mic_none_rounded,
                                  size: screenFactor * 0.0575,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary),
                            ),
                            IconButton(
                              onPressed: () {},
                              padding: const EdgeInsets.all(0),
                              icon: Icon(Icons.attach_file_rounded,
                                  size: screenFactor * 0.0575,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary),
                            ),
                            IconButton(
                              onPressed: () {
                                showCameraOrGalleryPicker(
                                    screenFactor, 'images');
                                setState(() {});
                              },
                              padding: const EdgeInsets.all(0),
                              icon: Icon(Icons.image_rounded,
                                  size: screenFactor * 0.0575,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary),
                            ),
                            FocusedMenuHolder(
                                openWithTap: true,
                                menuWidth: 175,
                                onPressed: () {},
                                menuItems: [
                                  FocusedMenuItem(
                                    title: Text(
                                      AppLocalizations.of(context)!
                                          .copyToClipboardTitle,
                                      style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: screenFactor * 0.025,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimary),
                                    ),
                                    backgroundColor:
                                        Theme.of(context).colorScheme.primary,
                                    trailingIcon:
                                        const Icon(Icons.content_copy_rounded),
                                    onPressed: () async {
                                      String contentCopy =
                                          _titleController.text;
                                      for (var i = 0;
                                          i < _noteContent.length;
                                          i++) {
                                        final element = _noteContent[i];
                                        if (element is TextElement) {
                                          contentCopy +=
                                              '\n${element.controller.text}';
                                        } else if (element is TodoElement) {
                                          contentCopy +=
                                              '\n-- ${element.controller.text}';
                                        }
                                      }
                                      await FlutterClipboard.copy(
                                        contentCopy,
                                      );
                                      FlushBar.showMessage(
                                              message:
                                                  AppLocalizations.of(context)!
                                                      .copyToClipboardText,
                                              messageColor: Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary,
                                              backgroundColor: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              messageTextSize: 15,
                                              duration:
                                                  const Duration(seconds: 3),
                                              isDismissible: true,
                                              icon: Icons.copy_rounded,
                                              iconColor: Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary,
                                              iconSize: 15)
                                          .show(context);
                                    },
                                  ),
                                  FocusedMenuItem(
                                      title: Text(
                                        AppLocalizations.of(context)!
                                            .textToSpeechTitle,
                                        style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: screenFactor * 0.03,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary),
                                      ),
                                      trailingIcon:
                                          const Icon(MyIcons.tts_icon),
                                      backgroundColor:
                                          Theme.of(context).colorScheme.primary,
                                      onPressed: () {
                                        buildTts(screenFactor, context);
                                      }),
                                  FocusedMenuItem(
                                    onPressed: () {
                                      showCameraOrGalleryPicker(
                                          screenFactor, 'ocr');
                                      _scanImage();
                                    },
                                    title: Text(
                                      AppLocalizations.of(context)!
                                          .scanImageTitle,
                                      style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: screenFactor * 0.03,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimary),
                                    ),
                                    trailingIcon: const Icon(MyIcons.ocr_icon),
                                    backgroundColor:
                                        Theme.of(context).colorScheme.primary,
                                  )
                                ],
                                child: Icon(Icons.more_vert_rounded,
                                    size: screenFactor * 0.0575,
                                    color: const Color(0xFF427dde)))
                          ],
                        ), // Este Expanded distribuirá el espacio restante
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }));
  }

  // Back Button Android Behaviour
  Future<bool> _onBackPressed(double screenFactor) async {
    final shouldPop = await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              icon: Icon(
                Icons.info,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              title: Text(
                AppLocalizations.of(context)!.leaveEditPageConfirmationText,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: screenFactor * 0.05,
                  fontWeight: FontWeight.w500,
                ),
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
            ));
    if (shouldPop != null && shouldPop) {
      Navigator.pop(context);
    }
    return shouldPop ?? false;
  }

  void showCameraOrGalleryPicker(double screenFactor, String purpouse) {
    showModalBottomSheet(
      backgroundColor: Theme.of(context).colorScheme.primary,
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                leading: Icon(
                  Icons.camera_alt,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                title: Text(AppLocalizations.of(context)!.cameraTitle,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontFamily: 'Poppins',
                        fontSize: screenFactor * 0.0375)),
                onTap: () {
                  pickImage(ImageSource.camera, purpouse);
                  Navigator.of(context).pop();
                }),
            ListTile(
                leading: Icon(
                  Icons.image,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                title: Text(AppLocalizations.of(context)!.galleryTitle,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontFamily: 'Poppins',
                        fontSize: screenFactor * 0.0375)),
                onTap: () {
                  pickImage(ImageSource.gallery, purpouse);
                  Navigator.of(context).pop();
                })
          ],
        );
      },
    );
  }

  void _scanImage() async {
    if (_ocrImage == null) return;

    final inputImage = ocr.InputImage.fromFile(_ocrImage!);
    final recognizedText = await _textRecognizer.processImage(inputImage);

    final textElement = TextElement(
        controller: TextEditingController(text: recognizedText.text));

    _changes.add(Change(textElement, () => _noteContent.add(textElement), (oldValue) => _noteContent.remove(oldValue)));
    setState(() {});
  }

  Row buildTts(double screenFactor, BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () async {
            await _flutterTts.speak(_titleController.text);
          },
          padding: const EdgeInsets.all(0),
          icon: Icon(MyIcons.tts_icon,
              size: screenFactor * 0.0575,
              color: Theme.of(context).colorScheme.onPrimary),
        ),
        SizedBox(
          width: screenFactor * 0.02,
        ),
        DropdownButton<String>(
          dropdownColor: Theme.of(context).colorScheme.primary,
          value: _selectedTtsLanguage,
          onChanged: (String? newLanguage) {
            if (newLanguage != null) {
              changeTtsLanguage(newLanguage);
            }
          },
          items: _ttsLanguageOptions.map((String language) {
            return DropdownMenuItem<String>(
              value: language,
              child: Text(
                language,
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: screenFactor * 0.04,
                    color: Theme.of(context).colorScheme.onPrimary),
              ),
            );
          }).toList(),
        )
      ],
    );
  }

  Widget _renderElement(
      Elements element, BuildContext context, int index, double screenFactor) {
    if (element is TextElement) {
      return TextField(
        onChanged: (value) {
          final selection = element.controller.selection;
          _changes.add(Change(
              element.controller.text,
              () => element.controller.text = value,
              (oldValue) => element.controller.text = oldValue));
          element.controller.selection = selection;

          if (value.contains('-')) {
            if (value.endsWith('\n')) {
              _changes.add(Change(
                  element.controller.text,
                  () => element.controller.text += '-',
                  (oldValue) => element.controller.text = oldValue));
            }
          }
          if (value.endsWith('-\n')) {}
        },
        controller: element.controller,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: screenFactor * 0.04,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        textAlign: TextAlign.justify,
        maxLines: null,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: AppLocalizations.of(context)!.contentHintText,
          hintStyle: TextStyle(
              fontFamily: 'Poppins',
              color: Theme.of(context).hintColor,
              fontSize: screenFactor * 0.04),
        ),
      );
    } else if (element is TodoElement) {
      return ListTile(
        leading: IconButton(
            onPressed: () {
              _changes.add(Change(
                  element.isCompleted,
                  () => element.isCompleted = !element.isCompleted,
                  (oldValue) => element.isCompleted = oldValue));
              setState(() {});
            },
            icon: Icon(
              element.isCompleted ? Icons.check_circle : Icons.circle_outlined,
              color: element.isCompleted
                  ? const Color(0xFF427dde)
                  : Theme.of(context).colorScheme.onPrimary,
              size: screenFactor * 0.08,
            )),
        title: !element.isCompleted
            ? TextField(
                onChanged: (value) {
                  final selection = element.controller.selection;
                  _changes.add(Change(
                      element.controller.text,
                      () => element.controller.text = value,
                      (oldValue) => element.controller.text = oldValue));
                  element.controller.selection = selection;
                },
                controller: element.controller,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: screenFactor * 0.04,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                textAlign: TextAlign.justify,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Add todo name',
                  hintStyle: TextStyle(
                      fontFamily: 'Poppins',
                      color: Theme.of(context).hintColor,
                      fontSize: screenFactor * 0.04),
                ),
              )
            : Text(
                element.controller.text,
                style: TextStyle(
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Theme.of(context).hintColor,
                    fontFamily: 'Poppins',
                    color: Theme.of(context).hintColor,
                    fontSize: screenFactor * 0.04),
              ),
        trailing: IconButton(
            onPressed: () {
              _changes.add(Change(element, () => _noteContent.remove(element),
                  (oldValue) => _noteContent.add(oldValue)));
              setState(() {});
            },
            icon: Icon(
              Icons.remove,
              color: Theme.of(context).colorScheme.onPrimary,
              size: screenFactor * 0.08,
            )),
      );
    } else if (element is ImageElement) {
      return Stack(
        alignment: Alignment.topRight,
        fit: StackFit.passthrough,
        children: [
          Image.file(
            File(element.imagePath),
            fit: BoxFit.fill,
          ),
          Positioned(
            top: 5,
            right: 5,
            child: Container(
              width: screenFactor * 0.08,
              height: screenFactor * 0.08,
              decoration: BoxDecoration(
                  color: Colors.grey.shade400.withAlpha(200),
                  borderRadius: BorderRadius.circular(50)),
              child: IconButton(
                  onPressed: () {
                    _noteContent.remove(element);
                    setState(() {});
                  },
                  icon: Icon(
                    Icons.close,
                    color: Colors.black,
                    size: screenFactor * 0.04,
                  )),
            ),
          ),
        ],
      );
    } else if (element is AudioElement) {
      return Padding(
        padding: const EdgeInsets.all(0.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration:
                BoxDecoration(color: Theme.of(context).colorScheme.primary),
            child: ListTile(
              contentPadding: EdgeInsets.only(left: 10, right: 20),
              leading: Icon(
                Icons.play_arrow,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 40,
              ),
              trailing: IconButton(
                  onPressed: () {
                    _noteContent.remove(element);
                    setState(() {});
                  },
                  icon: Icon(
                    Icons.delete,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 20,
                  )),
            ),
          ),
        ),
      );
    }

    return const Text('Element not recoginzed!');
  }
}
