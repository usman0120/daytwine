import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Which project this app belongs to. These are addresses, not passwords: the
/// rules of the project decide what anyone may do.
const _options = FirebaseOptions(
  apiKey: 'AIzaSyDzQhdH8pvDyl5uw4XIdxkx_rWUqVCD0yQ',
  appId: '1:500792675926:android:b0c0557cfa8604310635f7',
  messagingSenderId: '500792675926',
  projectId: 'daytwine-app',
);

Future<void>? _started;

/// Starts Firebase on first use. Someone without an account never does.
Future<void> startFirebase() => _started ??= _start();

Future<void> _start() async {
  try {
    await Firebase.initializeApp(options: _options);
    // Drift is the only copy on the phone.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  } on Object {
    _started = null;
    rethrow;
  }
}
