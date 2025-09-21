import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pusher_beams/pusher_beams.dart';
import 'dart:io' show Platform;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await PusherBeams.instance.start('1963904'); // Your app_id

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pusher Notifications Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Pusher Notifications Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();
    initPusherBeams();
  }

  Future<void> initPusherBeams() async {
    // Set up notification handling for mobile platforms
    if (Platform.isAndroid || Platform.isIOS) {
      // Handle foreground messages
      await PusherBeams.instance
          .onMessageReceivedInTheForeground(_onMessageReceivedInTheForeground);

      // Handle interest changes
      await PusherBeams.instance.onInterestChanges((interests) {
        print('Interests changed: $interests');
      });
    }

    // Check for any initial message
    await _checkForInitialMessage();
  }

  Future<void> _checkForInitialMessage() async {
    final initialMessage = await PusherBeams.instance.getInitialMessage();
    if (initialMessage != null) {
      _showAlert('New Message', initialMessage.toString());
    }
  }

  void _onMessageReceivedInTheForeground(Map<Object?, Object?> data) {
    final title = data["title"]?.toString() ?? 'New Notification';
    final body = data["body"]?.toString() ?? '';
    _showAlert(title, body);
  }

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Pusher Notifications Demo',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await PusherBeams.instance.addDeviceInterest('notifications');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Subscribed to notifications')),
                );
              },
              child: const Text('Subscribe to Notifications'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                await PusherBeams.instance
                    .removeDeviceInterest('notifications');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Unsubscribed from notifications')),
                );
              },
              child: const Text('Unsubscribe from Notifications'),
            ),
          ],
        ),
      ),
    );
  }
}
