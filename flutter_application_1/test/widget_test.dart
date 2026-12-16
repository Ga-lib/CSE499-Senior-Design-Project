import 'package:flutter/material.dart';
import 'package:flutter_application_1/Backup_Restore_Screen.dart';
import 'package:flutter_application_1/VerifyOTPScreen.dart';
import 'package:flutter_application_1/forgot_password_screen.dart';
import 'package:flutter_application_1/services/app_data.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

const email = 'rahim@example.com';

void registerVerified() {
  AuthService.register(
    name: 'Rahim',
    email: email,
    phone: '+8801711000000',
    city: 'Dhaka',
    gender: 'male',
    location: 'Dhanmondi',
    password: 'secret12',
    confirmPassword: 'secret12',
  );
  final code = AuthService.requestCode(email, CodePurpose.verifyEmail);
  AuthService.verifyCode(email, code, CodePurpose.verifyEmail);
}

/// Opens [screen] from a home page and returns what it popped with.
Future<List<Object?>> pumpScreen(WidgetTester tester, Widget screen) async {
  final popped = <Object?>[];
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              popped.add(await Navigator.push(
                  context, MaterialPageRoute(builder: (_) => screen)));
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return popped;
}

void main() {
  setUp(() {
    AuthService.reset();
    AppData.reset();
    BackupService.reset();
  });

  testWidgets('verify screen rejects a wrong code and accepts the right one',
      (tester) async {
    registerVerified();
    AuthService.signOut();
    final code = AuthService.requestCode(email, CodePurpose.verifyEmail);
    final popped = await pumpScreen(tester, const VerifyOTPScreen(email: email));

    expect(find.text('Resend code in 30 s'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('otp-field')), '12');
    await tester.tap(find.text('Verify'));
    await tester.pump();
    expect(find.text('Enter the 6-digit code.'), findsOneWidget);

    final wrong = code == '111111' ? '222222' : '111111';
    await tester.enterText(find.byKey(const Key('otp-field')), wrong);
    await tester.tap(find.text('Verify'));
    await tester.pump();
    expect(find.text('Wrong code. 4 tries left.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp-field')), code);
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(popped, [true]);
  });

  testWidgets('resend becomes available after 30 seconds', (tester) async {
    registerVerified();
    AuthService.requestCode(email, CodePurpose.verifyEmail);
    await pumpScreen(tester, const VerifyOTPScreen(email: email));
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('Resend code'), findsOneWidget);
    await tester.tap(find.text('Resend code'));
    await tester.pump();
    expect(find.byKey(const Key('demo-code')), findsOneWidget);
  });

  testWidgets('forgot password changes the password', (tester) async {
    registerVerified();
    await pumpScreen(tester, ForgotPasswordScreen());

    await tester.enterText(find.byKey(const Key('reset-email')), email);
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    final code = AuthService.pendingCodeFor(email)!;
    await tester.enterText(find.byKey(const Key('reset-otp')), code);
    await tester.tap(find.text('Verify'));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('reset-new')), 'newpass1');
    await tester.enterText(find.byKey(const Key('reset-confirm')), 'newpass1');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget); // back on the first page
    expect(AuthService.signIn(email, 'secret12'), 'Wrong email or password.');
    expect(AuthService.signIn(email, 'newpass1'), isNull);
  });

  testWidgets('forgot password does not reveal unknown emails',
      (tester) async {
    await pumpScreen(tester, ForgotPasswordScreen());
    await tester.enterText(find.byKey(const Key('reset-email')), 'nobody@example.com');
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.textContaining('If an account exists'), findsOneWidget);
    expect(AuthService.pendingCodeFor('nobody@example.com'), isNull);
  });

  testWidgets('backup screen backs up and restores the audio history',
      (tester) async {
    AppData.audioHistory = ['Audio A', 'Audio B'];
    await tester.pumpWidget(const MaterialApp(home: BackupRestoreScreen()));
    expect(find.text('No backup yet'), findsOneWidget);

    await tester.tap(find.text('Back up now'));
    await tester.pump();
    expect(find.text('No backup yet'), findsNothing);
    expect(BackupService.lastBackup, isNotNull);

    AppData.audioHistory = [];
    await tester.tap(find.text('Restore last backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(AppData.audioHistory, ['Audio A', 'Audio B']);
    expect(find.text('Backup restored.'), findsOneWidget);
  });

  testWidgets('restore from text rejects text that is not a backup',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BackupRestoreScreen()));
    await tester.ensureVisible(find.text('Restore from text'));
    await tester.tap(find.text('Restore from text'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('restore-text')), 'hello');
    await tester.tap(find.widgetWithText(TextButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(find.text('This is not a valid backup.'), findsOneWidget);
  });
}
