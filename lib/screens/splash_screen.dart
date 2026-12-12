import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:note_app/screens/home.dart';
import 'package:flutter_gen/gen_l10n/app_localization.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double iconAndNameOffset = 300.0; // Cambia este valor según tus necesidades
  double buttonOffset = 200.0; // Cambia este valor según tus necesidades

  @override
  void initState() {
    super.initState();

    // Agrega una animación cuando el widget se inicia
    Future.delayed(const Duration(milliseconds: 400), () {
      setState(() {
        iconAndNameOffset = 0.0;
        buttonOffset = 0.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const SizedBox(height: 100),
            // Usar AnimatedContainer para animar el icono y el nombre
            AnimatedContainer(
              duration: const Duration(seconds: 2), // Cambia la duración de la animación
              curve: Curves.easeInOut,
              transform: Matrix4.translationValues(iconAndNameOffset, 0, 0),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/app_icon.png',
                      scale: 5,
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  const Text(
                    'Total Notes',
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 250),
            // Usar AnimatedContainer para animar el botón
            AnimatedContainer(
              duration: const Duration(seconds: 2), // Cambia la duración de la animación
              curve: Curves.easeInOut,
              transform: Matrix4.translationValues(0, buttonOffset, 0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context, CupertinoPageRoute(builder: (context) => const HomeScreen(),));
                },
                child: Container(
                  width: 300,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xFF2272F3),
                  ),
                  child:  Center(
                    child: Text(
                                        AppLocalizations.of(context)!.continueButton,
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
