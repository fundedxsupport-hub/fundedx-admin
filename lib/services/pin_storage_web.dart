// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:html' as html;

String? readPin(String key) {
  return html.window.localStorage[key];
}

void savePin(String key, String pin) {
  html.window.localStorage[key] = pin;
}
