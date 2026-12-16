import 'dart:async';

import 'package:flutter/material.dart';

import 'services/auth_service.dart';
import 'widgets/demo_code.dart';

/// Asks for the 6-digit code sent to [email]. Pops with `true` once the code
/// is right.
class VerifyOTPScreen extends StatefulWidget {
  final String email;
  final CodePurpose purpose;

  const VerifyOTPScreen({
    Key? key,
    required this.email,
    this.purpose = CodePurpose.verifyEmail,
  }) : super(key: key);

  @override
  State<VerifyOTPScreen> createState() => _VerifyOTPScreenState();
}

class _VerifyOTPScreenState extends State<VerifyOTPScreen> {
  static const int resendSeconds = 30;

  final TextEditingController _otpController = TextEditingController();
  String? _error;
  int _secondsLeft = resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  void _verify() {
    final code = _otpController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    final error = AuthService.verifyCode(widget.email, code, widget.purpose);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, true);
  }

  void _resend() {
    final code = AuthService.requestCode(widget.email, widget.purpose);
    _otpController.clear();
    setState(() => _error = null);
    showDemoCode(context, widget.email, code);
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Your Email'),
        centerTitle: true,
        backgroundColor: const Color.fromRGBO(32, 121, 222, 1),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 20),
            const Icon(Icons.mark_email_read_outlined,
                size: 72, color: Color.fromRGBO(32, 121, 222, 1)),
            const SizedBox(height: 20),
            Text(
              'Enter the 6-digit code sent to ${widget.email}.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'The code is valid for 5 minutes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),
            TextField(
              key: const Key('otp-field'),
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: InputDecoration(
                labelText: 'Code',
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
              onSubmitted: (_) => _verify(),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _verify,
              child: const Text('Verify'),
            ),
            TextButton(
              onPressed: _secondsLeft > 0 ? null : _resend,
              child: Text(_secondsLeft > 0
                  ? 'Resend code in $_secondsLeft s'
                  : 'Resend code'),
            ),
          ],
        ),
      ),
    );
  }
}
