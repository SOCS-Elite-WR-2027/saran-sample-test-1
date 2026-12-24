import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remind_me_there/app.dart';
import 'package:remind_me_there/services/location_service.dart';
import 'package:remind_me_there/services/notification_service.dart';
import 'package:remind_me_there/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocationService extends LocationService {
  @override
  Future<LocationAccessResult> checkStatus() async {
    return const LocationAccessResult(
      state: LocationAccessState.denied,
      message: 'Test mode: location permission denied.',
    );
  }
}

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isPermissionGranted() async => false;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash navigates to onboarding and Get Started opens dashboard',
      (WidgetTester tester) async {
    final controller = AppController(
      locationService: _FakeLocationService(),
      notificationService: _FakeNotificationService(),
    );

    await tester.pumpWidget(
      RemindMeThereApp(
        controller: controller,
        splashDelay: const Duration(milliseconds: 50),
      ),
    );

    expect(find.text('RemindMeThere'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // First onboarding slide
    expect(find.text('Reminders tied to real places'), findsOneWidget);

    // Advance to last slide
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Get notified when you arrive'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Dashboard shows quick actions & tabs
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('My Reminders'), findsOneWidget);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);

    // Open Shared tab and confirm Demo Mode label is visible
    await tester.tap(find.text('Shared'));
    await tester.pumpAndSettle();
    expect(find.text('DEMO MODE — Local Only'), findsOneWidget);
  });

  testWidgets('Reminder form validates empty title', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    final controller = AppController(
      locationService: _FakeLocationService(),
      notificationService: _FakeNotificationService(),
    );

    await tester.pumpWidget(
      RemindMeThereApp(
        controller: controller,
        splashDelay: const Duration(milliseconds: 20),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    // Open Add Reminder form via FAB
    await tester.tap(find.byIcon(Icons.add_location_alt_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('New Reminder'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Save Reminder'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Reminder'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Please enter a reminder title.'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Please enter a reminder title.'), findsOneWidget);
  });
}
