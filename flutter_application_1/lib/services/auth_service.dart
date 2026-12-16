import 'dart:math';

/// What a one-time code is for.
enum CodePurpose { verifyEmail, resetPassword }

class AppAccount {
  final String name;
  final String email;
  final String phone;
  final String city;
  final String gender;
  final String location;
  bool verified;

  AppAccount({
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.gender,
    required this.location,
    this.verified = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'city': city,
        'gender': gender,
        'location': location,
      };
}

class _PendingCode {
  final String code;
  final CodePurpose purpose;
  final DateTime expiresAt;
  int attemptsLeft;

  _PendingCode(this.code, this.purpose, this.expiresAt, this.attemptsLeft);
}

/// Accounts, sign-in and one-time codes for this app session.
///
/// There is no mail server in this project, so [requestCode] returns the code
/// and the screens show it in a "demo mode" notice instead of emailing it.
class AuthService {
  static const int minPasswordLength = 6;
  static const Duration codeLifetime = Duration(minutes: 5);
  static const int maxAttempts = 5;

  static final Map<String, AppAccount> _accounts = {};
  static final Map<String, String> _passwords = {};
  static final Map<String, _PendingCode> _codes = {};
  static final Set<String> _resetAllowed = {};
  static final Random _random = Random.secure();

  /// Lets tests move the clock.
  static DateTime Function() now = DateTime.now;

  static AppAccount? currentUser;

  static String normalize(String email) => email.trim().toLowerCase();

  static bool isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

  static String? passwordProblem(String password, String confirm) {
    if (password.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters.';
    }
    if (!RegExp(r'[0-9]').hasMatch(password) ||
        !RegExp(r'[A-Za-z]').hasMatch(password)) {
      return 'Password must contain letters and numbers.';
    }
    if (password != confirm) return 'Passwords do not match.';
    return null;
  }

  static bool exists(String email) => _accounts.containsKey(normalize(email));

  static AppAccount? accountFor(String email) => _accounts[normalize(email)];

  /// Returns an error message, or null when the account was created.
  static String? register({
    required String name,
    required String email,
    required String phone,
    required String city,
    required String gender,
    required String location,
    required String password,
    required String confirmPassword,
  }) {
    if ([name, email, phone, city, gender, location]
        .any((v) => v.trim().isEmpty)) {
      return 'Please fill in every field.';
    }
    if (!isValidEmail(email)) return 'Please enter a valid email address.';
    if (!RegExp(r'^\+?[0-9 -]{7,15}$').hasMatch(phone.trim())) {
      return 'Please enter a valid phone number.';
    }
    final key = normalize(email);
    if (_accounts.containsKey(key)) {
      return 'An account with this email already exists.';
    }
    final problem = passwordProblem(password, confirmPassword);
    if (problem != null) return problem;

    _accounts[key] = AppAccount(
      name: name.trim(),
      email: key,
      phone: phone.trim(),
      city: city.trim(),
      gender: gender,
      location: location.trim(),
    );
    _passwords[key] = password;
    return null;
  }

  /// Creates a new 6-digit code and returns it. Any older code for the same
  /// email is replaced.
  static String requestCode(String email, CodePurpose purpose) {
    final code = (100000 + _random.nextInt(900000)).toString();
    _codes[normalize(email)] =
        _PendingCode(code, purpose, now().add(codeLifetime), maxAttempts);
    return code;
  }

  /// The code waiting for this email, if any. The screens use it for the
  /// demo-mode notice, and tests use it to type the right code.
  static String? pendingCodeFor(String email) => _codes[normalize(email)]?.code;

  /// Returns an error message, or null when the code is right.
  static String? verifyCode(String email, String code, CodePurpose purpose) {
    final key = normalize(email);
    final pending = _codes[key];
    if (pending == null || pending.purpose != purpose) {
      return 'No code was requested. Tap "Resend code".';
    }
    if (now().isAfter(pending.expiresAt)) {
      _codes.remove(key);
      return 'This code has expired. Tap "Resend code".';
    }
    if (pending.code != code.trim()) {
      pending.attemptsLeft--;
      if (pending.attemptsLeft <= 0) {
        _codes.remove(key);
        return 'Too many wrong codes. Tap "Resend code".';
      }
      return 'Wrong code. ${pending.attemptsLeft} tries left.';
    }

    _codes.remove(key);
    if (purpose == CodePurpose.verifyEmail) {
      _accounts[key]?.verified = true;
    } else {
      _resetAllowed.add(key);
    }
    return null;
  }

  /// Returns an error message, or null when signed in.
  static String? signIn(String email, String password) {
    final key = normalize(email);
    if (key.isEmpty || password.isEmpty) {
      return 'Please enter your email and password.';
    }
    final account = _accounts[key];
    if (account == null || _passwords[key] != password) {
      return 'Wrong email or password.';
    }
    if (!account.verified) return 'Please verify your email first.';
    currentUser = account;
    return null;
  }

  /// Sets a new password after a reset code was verified.
  static String? resetPassword(String email, String password, String confirm) {
    final key = normalize(email);
    if (!_resetAllowed.contains(key)) {
      return 'Please verify the code sent to your email first.';
    }
    final problem = passwordProblem(password, confirm);
    if (problem != null) return problem;
    _passwords[key] = password;
    _resetAllowed.remove(key);
    return null;
  }

  static void signOut() => currentUser = null;

  /// Clears everything. Used by tests.
  static void reset() {
    _accounts.clear();
    _passwords.clear();
    _codes.clear();
    _resetAllowed.clear();
    currentUser = null;
    now = DateTime.now;
  }
}
