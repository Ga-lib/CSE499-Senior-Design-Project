import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

String? register({String email = 'rahim@example.com', String pass = 'secret12', String? confirm}) {
  return AuthService.register(
    name: 'Rahim',
    email: email,
    phone: '+8801711000000',
    city: 'Dhaka',
    gender: 'male',
    location: 'Dhanmondi',
    password: pass,
    confirmPassword: confirm ?? pass,
  );
}

void main() {
  setUp(AuthService.reset);

  test('register checks the details', () {
    expect(register(email: 'not-an-email'), 'Please enter a valid email address.');
    expect(register(pass: 'abc'), contains('at least 6'));
    expect(register(pass: 'abcdefgh'), contains('letters and numbers'));
    expect(register(confirm: 'other123'), 'Passwords do not match.');
    expect(register(), isNull);
    expect(register(email: 'RAHIM@example.com'), contains('already exists'));
  });

  test('cannot sign in before the email is verified', () {
    register();
    expect(AuthService.signIn('rahim@example.com', 'secret12'), 'Please verify your email first.');
    final code = AuthService.requestCode('rahim@example.com', CodePurpose.verifyEmail);
    expect(code, matches(RegExp(r'^\d{6}$')));
    expect(AuthService.verifyCode('rahim@example.com', code, CodePurpose.verifyEmail), isNull);
    expect(AuthService.signIn(' Rahim@Example.com ', 'secret12'), isNull);
    expect(AuthService.currentUser?.name, 'Rahim');
    expect(AuthService.signIn('rahim@example.com', 'wrong123'), 'Wrong email or password.');
  });

  test('wrong codes run out after 5 tries', () {
    register();
    final code = AuthService.requestCode('rahim@example.com', CodePurpose.verifyEmail);
    final wrong = code == '111111' ? '222222' : '111111';
    for (var i = 4; i >= 1; i--) {
      expect(AuthService.verifyCode('rahim@example.com', wrong, CodePurpose.verifyEmail), 'Wrong code. $i tries left.');
    }
    expect(AuthService.verifyCode('rahim@example.com', wrong, CodePurpose.verifyEmail), contains('Too many'));
    expect(AuthService.verifyCode('rahim@example.com', code, CodePurpose.verifyEmail), contains('No code'));
  });

  test('codes expire after 5 minutes', () {
    register();
    var clock = DateTime(2026, 1, 1, 10);
    AuthService.now = () => clock;
    final code = AuthService.requestCode('rahim@example.com', CodePurpose.verifyEmail);
    clock = clock.add(const Duration(minutes: 5, seconds: 1));
    expect(AuthService.verifyCode('rahim@example.com', code, CodePurpose.verifyEmail), contains('expired'));
  });

  test('a code for one purpose does not work for the other', () {
    register();
    final code = AuthService.requestCode('rahim@example.com', CodePurpose.verifyEmail);
    expect(AuthService.verifyCode('rahim@example.com', code, CodePurpose.resetPassword), contains('No code'));
  });

  test('password reset needs a verified code', () {
    register();
    expect(AuthService.resetPassword('rahim@example.com', 'newpass1', 'newpass1'), contains('verify the code'));
    final code = AuthService.requestCode('rahim@example.com', CodePurpose.resetPassword);
    expect(AuthService.verifyCode('rahim@example.com', code, CodePurpose.resetPassword), isNull);
    expect(AuthService.resetPassword('rahim@example.com', 'newpass1', 'newpass2'), 'Passwords do not match.');
    expect(AuthService.resetPassword('rahim@example.com', 'newpass1', 'newpass1'), isNull);
    // The reset can only be used once.
    expect(AuthService.resetPassword('rahim@example.com', 'again123', 'again123'), contains('verify the code'));
  });
}
