import 'package:flutter/material.dart';

class NotificationDetailsScreen extends StatelessWidget {
  final Map<String, dynamic>? payload;
  const NotificationDetailsScreen({Key? key, this.payload}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: payload == null
            ? const Text('Нет данных')
            : ListView(
                children: payload!.entries
                    .map(
                      (e) => ListTile(
                        title: Text(e.key),
                        subtitle: Text(e.value.toString()),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }
}
