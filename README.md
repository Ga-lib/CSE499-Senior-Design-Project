# Bengali Accent Detector: Flutter app (CSE499 senior design)

[![Flutter tests](https://github.com/Ga-lib/CSE499-Senior-Design-Project/actions/workflows/flutter.yml/badge.svg)](https://github.com/Ga-lib/CSE499-Senior-Design-Project/actions/workflows/flutter.yml)

The Flutter front end of our senior design project, which identifies a speaker's Bangladeshi district accent from a voice recording. This repository holds the app: accounts, recording, audio history, profile and more than 25 settings screens.

## What works

- **Create account:** the form checks every field (email and phone format, password with letters and numbers, matching passwords, terms), then asks for an email verification code.
- **Email verification:** 6-digit codes that expire after 5 minutes, allow 5 wrong tries, and can be resent after 30 seconds.
- **Sign in:** checks the email and password. Unverified accounts are offered "Verify now".
- **Forgot password:** enter email → enter code → set a new password. The screen gives the same answer whether or not the email is registered, so it does not reveal who has an account.
- **Backup and restore:**
  - back up the account details, audio history and backup schedule as JSON
  - restore the last backup, after a confirmation
  - copy a backup as text and restore it on another device; broken or foreign backups are rejected
- **Audio history:** add, select and delete recordings. The list is included in backups.

### Demo mode

The project has no mail server, so verification codes appear on screen in a "Demo mode" message instead of being emailed. Accounts and backups are kept in memory while the app runs.

The **Detect** button on the home screen currently shows a sample result ("Noakhailla"). Connecting it to the trained accent model's API is the next step.

## Run it

```bash
cd flutter_application_1
flutter pub get
flutter run -d chrome      # or an emulator or phone
flutter test               # 14 unit and widget tests
```

## Code layout

```
flutter_application_1/lib/
  services/auth_service.dart   accounts, sign-in, one-time codes, password reset
  services/app_data.dart       shared app data and the backup/restore format
  widgets/demo_code.dart       shows the code in demo mode
  sign_in_screen.dart, create_account_screen.dart, VerifyOTPScreen.dart,
  forgot_password_screen.dart, Backup_Restore_Screen.dart, ...
flutter_application_1/test/    tests for auth, backups and the screens
```

GitHub Actions runs `flutter analyze` and `flutter test` on every push.

## 📸 Screenshots

### ➡️ Sign in, Create New account, Reset Password Page 

<img width="498" height="912" alt="image" src="https://github.com/user-attachments/assets/e1859b89-fcf7-4f62-811b-0f8e7d0bd3d4" />
<img width="496" height="913" alt="image" src="https://github.com/user-attachments/assets/d90675e9-a293-4550-b49b-cadec105f9ab" />
<img width="494" height="910" alt="image" src="https://github.com/user-attachments/assets/11402be6-a2be-4b22-aefd-4a897a7d1dd5" />

### ➡️ Home Page

<img width="494" height="913" alt="image" src="https://github.com/user-attachments/assets/9c02e4b9-57d2-412d-b367-a49abf849734" />
<img width="497" height="913" alt="image" src="https://github.com/user-attachments/assets/ef654df6-8d14-48e6-8ec6-093a1ae5df52" />
<img width="495" height="912" alt="image" src="https://github.com/user-attachments/assets/d1cf473f-03a9-4231-978e-3dfac8d9769d" />

### ➡️ History Page, Add and Delete audio

<img width="498" height="914" alt="image" src="https://github.com/user-attachments/assets/81e62246-5348-42ec-863d-fdb9e03c9378" />

### ➡️ My profile page, Edit Profile

<img width="498" height="916" alt="image" src="https://github.com/user-attachments/assets/d63adc53-a06a-432d-b4cc-e1af906c97e9" />
<img width="498" height="912" alt="image" src="https://github.com/user-attachments/assets/25f715fd-8494-4da8-b140-ff8690008b02" />

### ➡️ Settings Page

<img width="494" height="909" alt="image" src="https://github.com/user-attachments/assets/2a4d82a9-96b2-4220-8ba2-1b36266c455e" />

### ➡️ Passwords and Accounts Page

<img width="491" height="903" alt="image" src="https://github.com/user-attachments/assets/2a8e5a27-53dc-4e24-b4ce-092cc68b1b92" />

### ➡️ Notification Settings Page

<img width="492" height="913" alt="image" src="https://github.com/user-attachments/assets/fbd6d4f9-16b8-4602-ad77-395bf8e27bff" />

### ➡️ Recording Settings Page

<img width="493" height="908" alt="image" src="https://github.com/user-attachments/assets/3fedce2f-ebbb-483f-8d4c-b6086d6dd27f" />
<img width="494" height="910" alt="image" src="https://github.com/user-attachments/assets/eb9dc114-f57a-4342-bce9-b4b508292cc7" />

### ➡️ Privacy Settings Page

<img width="496" height="915" alt="image" src="https://github.com/user-attachments/assets/7fa08d41-18ed-4142-987f-cd0a6fa6912b" />
<img width="497" height="909" alt="image" src="https://github.com/user-attachments/assets/dd160571-6aa3-4871-9c5a-86c171ce3f9b" />

### ➡️ Feedback and Support Page

<img width="493" height="905" alt="image" src="https://github.com/user-attachments/assets/8d64ab61-eced-4639-a4db-f9678a70d3b1" />
<img width="494" height="911" alt="image" src="https://github.com/user-attachments/assets/036f7f52-6b10-4512-b477-462bf7f4c189" />

### ➡️ Backup and Restore Page

<img width="494" height="915" alt="image" src="https://github.com/user-attachments/assets/ba485785-8146-4ca8-85c9-d35ae570c7a6" />
<img width="495" height="912" alt="image" src="https://github.com/user-attachments/assets/d9037454-7f72-464e-abd1-8ddb7026ed31" />

### ➡️ Data Usage Page

<img width="495" height="859" alt="image" src="https://github.com/user-attachments/assets/480c2650-cb1a-40c0-835d-adbbfe4939dd" />

### ➡️ Accessibility Settings Page

<img width="493" height="910" alt="image" src="https://github.com/user-attachments/assets/1674d2e5-4199-4245-87a4-844bec9edd01" />

---

## License

MIT, see [LICENSE](LICENSE).
