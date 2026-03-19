import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

StreamSubscription<String>? _tokenRefreshSubscription;

bool get _supportsPushNotifications =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

Future<void> saveDeviceTokenToFirestore(String uid) async {
  if (!_supportsPushNotifications) {
    return;
  }
  final token = await FirebaseMessaging.instance.getToken();
  if (token != null) {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'deviceToken': token,
    }, SetOptions(merge: true));
  }
}

void listenTokenChanges(String uid) {
  if (!_supportsPushNotifications) {
    return;
  }
  _tokenRefreshSubscription?.cancel();
  _tokenRefreshSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((
    token,
  ) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'deviceToken': token,
    }, SetOptions(merge: true));
  });
}

Future<void> stopListeningTokenChanges() async {
  await _tokenRefreshSubscription?.cancel();
  _tokenRefreshSubscription = null;
}
