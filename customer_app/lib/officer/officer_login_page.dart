import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'officer_dashboard_page.dart';

class OfficerLoginPage extends StatefulWidget {
  const OfficerLoginPage({
    super.key,
  });

  @override
  State<OfficerLoginPage> createState() =>
      _OfficerLoginPageState();
}

class _OfficerLoginPageState
    extends State<OfficerLoginPage> {
  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _isLoading = false;

  static const String _demoEmail =
      'officer@metrify.demo';

  static const String _demoPassword =
      'officer123';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn({
    String? email,
    String? password,
  }) async {
    final loginEmail =
        email ?? _emailController.text.trim();

    final loginPassword =
        password ?? _passwordController.text;

    if (email == null && password == null) {
      if (!(_formKey.currentState?.validate() ??
          false)) {
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 450),
    );

    if (!mounted) {
      return;
    }

    if (loginEmail == _demoEmail &&
        loginPassword == _demoPassword) {
      final preferences =
          await SharedPreferences.getInstance();

      await preferences.setBool(
        'metrify_officer_logged_in',
        true,
      );

      await preferences.setString(
        'metrify_officer_id',
        'OFF-1001',
      );

      await preferences.setString(
        'metrify_officer_email',
        loginEmail,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              const OfficerDashboardPage(),
        ),
      );

      return;
    }

    setState(() {
      _isLoading = false;
    });

    _showError(
      'Invalid officer credentials. Use the DEMO OFFICER option for the prototype.',
    );
  }

  Future<void> _useDemoOfficer() async {
    _emailController.text = _demoEmail;
    _passwordController.text = _demoPassword;

    await _signIn(
      email: _demoEmail,
      password: _demoPassword,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final controller =
            TextEditingController();

        return AlertDialog(
          title: const Text(
            'Reset password',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter your registered officer email. Password recovery will be connected to the authentication backend in the production system.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType:
                    TextInputType.emailAddress,
                decoration:
                    const InputDecoration(
                  labelText: 'Officer email',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'CANCEL',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Password reset request recorded for the prototype.',
                      ),
                      behavior:
                          SnackBarBehavior.floating,
                    ),
                  );
              },
              child: const Text(
                'SUBMIT',
              ),
            ),
          ],
        );
      },
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Enter your officer email';
    }

    if (!email.contains('@') ||
        !email.contains('.')) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }

    if (value.length < 6) {
      return 'Password must contain at least 6 characters';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F9FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 30,
            ),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: 460,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 30),
                    _buildLoginCard(),
                    const SizedBox(height: 18),
                    _buildDemoCard(),
                    const SizedBox(height: 24),
                    _buildSecurityNotice(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            color:
                const Color(0xFF176B87),
            borderRadius:
                BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xFF176B87,
                ).withValues(alpha: 0.18),
                blurRadius: 22,
                offset:
                    const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.account_balance_outlined,
            color: Colors.white,
            size: 38,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'METRIFY',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: Color(0xFF163746),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Supervisory Officer Portal',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7B84),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.035,
            ),
            blurRadius: 24,
            offset:
                const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Officer sign in',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: Color(0xFF163746),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Access supervisory case management and oversight tools.',
            style: TextStyle(
              fontSize: 11,
              height: 1.4,
              color: Color(0xFF6B7B84),
            ),
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _emailController,
            keyboardType:
                TextInputType.emailAddress,
            textInputAction:
                TextInputAction.next,
            validator: _validateEmail,
            decoration:
                const InputDecoration(
              labelText: 'Officer email',
              hintText:
                  'Enter your official email',
              prefixIcon: Icon(
                Icons.email_outlined,
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller:
                _passwordController,
            obscureText:
                _obscurePassword,
            textInputAction:
                TextInputAction.done,
            validator: _validatePassword,
            onFieldSubmitted: (_) {
              if (!_isLoading) {
                _signIn();
              }
            },
            decoration:
                InputDecoration(
              labelText: 'Password',
              hintText:
                  'Enter your password',
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
              ),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword =
                        !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons
                          .visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Align(
            alignment:
                Alignment.centerRight,
            child: TextButton(
              onPressed:
                  _showForgotPassword,
              child: const Text(
                'Forgot password?',
              ),
            ),
          ),
          const SizedBox(height: 7),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _isLoading
                  ? null
                  : _signIn,
              style:
                  FilledButton.styleFrom(
                backgroundColor:
                    const Color(
                  0xFF176B87,
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 21,
                      height: 21,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'SIGN IN',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(
          0xFF176B87,
        ).withValues(alpha: 0.055),
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color: const Color(
            0xFF176B87,
          ).withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.science_outlined,
                size: 19,
                color: Color(0xFF176B87),
              ),
              SizedBox(width: 8),
              Text(
                'Prototype access',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(0xFF163746),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Text(
            'Use the demo supervisory officer account to explore the complete Officer interface.',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.4,
              color: Color(0xFF6B7B84),
            ),
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: _isLoading
                  ? null
                  : _useDemoOfficer,
              icon: const Icon(
                Icons.play_arrow_rounded,
                size: 19,
              ),
              label: const Text(
                'DEMO OFFICER',
                style: TextStyle(
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
              style:
                  OutlinedButton.styleFrom(
                foregroundColor:
                    const Color(
                  0xFF176B87,
                ),
                side: const BorderSide(
                  color: Color(
                    0xFF176B87,
                  ),
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityNotice() {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.verified_user_outlined,
          size: 17,
          color: Color(0xFF6B7B84),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Authorized supervisory access only. Production authentication and server-side RBAC will enforce officer permissions.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              height: 1.4,
              color: const Color(
                0xFF6B7B84,
              ).withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}