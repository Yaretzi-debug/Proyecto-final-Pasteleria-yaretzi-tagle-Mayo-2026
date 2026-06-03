import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pasteleria/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    try {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'mock-apiKey',
          appId: 'mock-appId',
          messagingSenderId: 'mock-senderId',
          projectId: 'mock-projectId',
          storageBucket: 'fresh-tartsdb.firebasestorage.app',
        ),
      );
    } catch (_) {}
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is shown.
    expect(find.text('Fresh Tarts'), findsWidgets);
  });
}
