// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

Future<void> requestAudioPermission() async {
  final navigator = html.window.navigator;
  if (navigator.mediaDevices != null) {
    await navigator.mediaDevices?.getUserMedia({'audio': true});
  }
}