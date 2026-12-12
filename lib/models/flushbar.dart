import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

class FlushBar {
  static Flushbar showMessage({
    required String message,
    required Color messageColor,
    required Color backgroundColor,
    required double messageTextSize,
    required Duration duration,
    required bool isDismissible,
    required IconData? icon,
    required Color? iconColor,
    required double? iconSize,
  }) {
    return Flushbar<void>(
      messageText: Text(
        message,
        style: TextStyle(fontFamily: 'Poppins',color: messageColor, fontSize: messageTextSize),
      ),
      backgroundColor: backgroundColor,
      flushbarPosition: FlushbarPosition.BOTTOM,
      isDismissible: isDismissible,
      dismissDirection: FlushbarDismissDirection.HORIZONTAL,
      duration: duration,
      margin: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(8),
      icon: Icon(icon, color: iconColor, size: iconSize),
      
    );
  }
}
