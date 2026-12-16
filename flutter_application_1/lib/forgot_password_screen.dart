import 'package:flutter/material.dart';

import 'services/auth_service.dart';
import 'widgets/demo_code.dart';

class ForgotPasswordScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Your Password?'),
        centerTitle: true,
        backgroundColor:
            Color.fromRGBO(32, 121, 222, 1), // Match SignInScreen color
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildLogo(), // No need to pass context here
              const SizedBox(height: 20),
              ForgotPasswordForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.lock,
          size: 60,
          color: Color.fromRGBO(32, 121, 222, 1), // Match SignInScreen color
        ),
      ),
    );
  }
}

class ForgotPasswordForm extends StatefulWidget {
  @override
  _ForgotPasswordFormState createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _emailSent = false;
  bool _otpVerified = false;
  bool _isLoading = false; // For showing loading indicator
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _sendResetEmail() {
    final email = _emailController.text.trim();
    if (!AuthService.isValidEmail(email)) {
      setState(() => _error = 'Please enter a valid email address.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    // Short pause so the button shows it is working.
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      // Same message whether or not the account exists, so the screen does
      // not reveal which emails are registered.
      if (AuthService.exists(email)) {
        final code = AuthService.requestCode(email, CodePurpose.resetPassword);
        showDemoCode(context, email, code);
      }
      setState(() {
        _emailSent = true;
        _isLoading = false;
      });
    });
  }

  void _resendCode() {
    final email = _emailController.text.trim();
    if (AuthService.exists(email)) {
      final code = AuthService.requestCode(email, CodePurpose.resetPassword);
      showDemoCode(context, email, code);
    }
    setState(() => _error = null);
  }

  void _verifyOTP() {
    final error = AuthService.verifyCode(
        _emailController.text, _otpController.text, CodePurpose.resetPassword);
    setState(() {
      _error = error;
      if (error == null) _otpVerified = true;
    });
  }

  void _continueToNewPassword() {
    final error = AuthService.resetPassword(_emailController.text,
        _newPasswordController.text, _confirmPasswordController.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password changed. Sign in with your new password.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildStepIndicator(),
        if (_emailSent && !_otpVerified)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              'If an account exists for ${_emailController.text.trim()}, '
              'we sent it a 6-digit code.',
              textAlign: TextAlign.center,
            ),
          ),
        _buildStepContent(),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!,
                key: const Key('reset-error'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red)),
          ),
      ],
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        _buildStepCircle('1', 'Enter Email', _emailSent),
        _buildStepLine(),
        _buildStepCircle('2', 'Verify Email', _otpVerified),
        _buildStepLine(),
        _buildStepCircle('3', 'Set New Password', false),
      ],
    );
  }

  Widget _buildStepCircle(String number, String title, bool completed) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed ? Colors.green : Colors.grey.withOpacity(0.5),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStepLine() {
    return Expanded(
      child: Container(
        height: 2,
        color: Colors.grey.withOpacity(0.5),
      ),
    );
  }

  Widget _buildStepContent() {
    if (!_emailSent) {
      return _buildEnterEmailUI();
    } else if (!_otpVerified) {
      return _buildVerifyEmailUI();
    } else {
      return _buildNewPasswordUI();
    }
  }

  Widget _buildEnterEmailUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 20),
        TextFormField(
          key: const Key('reset-email'),
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Enter your email',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _isLoading ? null : _sendResetEmail,
          child: _isLoading
              ? const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
              : const Text('Next'),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Color.fromRGBO(32, 121, 222, 1), // Match SignInScreen color
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyEmailUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 20),
        TextFormField(
          key: const Key('reset-otp'),
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            labelText: 'Enter OTP',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter OTP';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _verifyOTP,
          child: const Text('Verify'),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Color.fromRGBO(32, 121, 222, 1), // Match SignInScreen color
          ),
        ),
        TextButton(onPressed: _resendCode, child: const Text('Resend code')),
      ],
    );
  }

  Widget _buildNewPasswordUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 20),
        TextFormField(
          key: const Key('reset-new'),
          controller: _newPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Enter New Password',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter new password';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        TextFormField(
          key: const Key('reset-confirm'),
          controller: _confirmPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Confirm New Password',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm new password';
            } else if (value != _newPasswordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _continueToNewPassword,
          child: const Text('Continue'),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Color.fromRGBO(32, 121, 222, 1), // Match SignInScreen color
          ),
        ),
      ],
    );
  }
}
