import 'package:flutter/material.dart';

void handleDeepLink(BuildContext context, String? id) {
  if (id != null) {
    Navigator.of(
      context,
    ).pushNamed('/notification_details', arguments: {'id': id});
  }
}
