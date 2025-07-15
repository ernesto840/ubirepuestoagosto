
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Mocked anroid/ios Firebase core
// Based on https://github.com/FirebaseExtended/flutterfire/blob/master/packages/firebase_core/firebase_core/test/mock.dart
void setupFirebaseCoreMocks() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final a = TestDefaultBinaryMessenger(ServicesBinding.instance.defaultBinaryMessenger);
  a.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/firebase_core'),
    (methodCall) async {
      if (methodCall.method == 'Firebase#initializeCore') {
        return [
          {
            'name': defaultFirebaseAppName,
            'options': {
              'apiKey': '123',
              'appId': '123',
              'messagingSenderId': '123',
              'projectId': '123',
            },
            'pluginConstants': {},
          }
        ];
      }
      if (methodCall.method == 'Firebase#initializeApp') {
        final arguments = methodCall.arguments as Map<String, dynamic>;
        return {
          'name': arguments['appName'],
          'options': arguments['options'],
          'pluginConstants': {},
        };
      }

      return null;
    },
  );
}

// Mocked web Firebase core
// Based on https://github.com/FirebaseExtended/flutterfire/blob/master/packages/firebase_core/firebase_core_web/test/mock.dart
void setupFirebaseCoreMocksForWeb() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Options
  final options = FirebaseOptions(
    apiKey: '123',
    appId: '123',
    messagingSenderId: '123',
    projectId: '123',
  );
  // Platform Interface
  FirebasePlatform.instance = FirebaseCoreWeb(
    firebaseLibrary: FirebaseAppMock(
      options: options,
    ),
  );
}

class FirebaseCoreWeb extends FirebasePlatform {
  FirebaseCoreWeb({
    required dynamic firebaseLibrary,
  }) : super();
}

class FirebaseAppMock {
  FirebaseAppMock({
    required this.options,
  });
  final FirebaseOptions options;
  // ignore: unused_field
  final _auth = _AuthMock();
  // ignore: unused_field
  final _firestore = _FirestoreMock();
  // ignore: unused_field
  final _functions = _FunctionsMock();
  // ignore: unused_field
  final _storage = _StorageMock();
  // ignore: unused_field
  final _database = _DatabaseMock();
}

class _AuthMock {
  Future<void> signOut() => Future.value();
}

class _FirestoreMock {}

class _FunctionsMock {}

class _StorageMock {}

class _DatabaseMock {}
