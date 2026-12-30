import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const String _loggedInKey =
      'metrify_customer_logged_in';

  static const String _customerNameKey =
      'metrify_customer_name';

  static const String _customerEmailKey =
      'metrify_customer_email';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 500),
    );

    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    final String email =
        _emailController.text.trim();

    await preferences.setBool(
      _loggedInKey,
      true,
    );

    await preferences.setString(
      _customerEmailKey,
      email,
    );

    await preferences.setString(
      _customerNameKey,
      _getDisplayName(email),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const HomePage(),
      ),
    );
  }

  String _getDisplayName(String email) {
    final String localPart =
        email.split('@').first.trim();

    if (localPart.isEmpty) {
      return 'Metrify Customer';
    }

    final List<String> parts =
        localPart.split(
      RegExp(r'[._-]+'),
    );

    final List<String> formattedParts =
        parts
            .where(
              (String part) =>
                  part.trim().isNotEmpty,
            )
            .map(
              (String part) =>
                  '${part[0].toUpperCase()}'
                  '${part.substring(1)}',
            )
            .toList();

    if (formattedParts.isEmpty) {
      return 'Metrify Customer';
    }

    return formattedParts.join(' ');
  }

  void _continueAsDemoCustomer() {
    _emailController.text =
        'customer@metrify.demo';

    _passwordController.text =
        'metrify123';

    _login();
  }

  void _showForgotPassword() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (BuildContext context) {
        return const Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            8,
            22,
            30,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Reset your password',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      darkTextColor,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Password reset will be connected to the production authentication service. '
                'The current prototype uses a local customer session.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color:
                      Color(0xFF647780),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCreateAccount() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            22,
            8,
            22,
            30,
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Text(
                'Create customer account',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      darkTextColor,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Account registration will be connected to the production authentication service. '
                'For the prototype, use the demo customer account below.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color:
                      Color(0xFF647780),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).pop();

                    _continueAsDemoCustomer();
                  },
                  style:
                      FilledButton.styleFrom(
                    backgroundColor:
                        primaryColor,
                    foregroundColor:
                        Colors.white,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),
                  child: const Text(
                    'USE DEMO CUSTOMER',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight.w900,
                      letterSpacing:
                          0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? _validateEmail(
    String? value,
  ) {
    final String email =
        value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Enter your email address.';
    }

    final bool valid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);

    if (!valid) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  String? _validatePassword(
    String? value,
  ) {
    final String password =
        value ?? '';

    if (password.isEmpty) {
      return 'Enter your password.';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.fromLTRB(
            22,
            22,
            22,
            30,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: 520,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _buildBrandHeader(),
                  const SizedBox(height: 34),
                  _buildIntro(),
                  const SizedBox(height: 24),
                  _buildLoginCard(),
                  const SizedBox(height: 18),
                  _buildDemoCard(),
                  const SizedBox(height: 22),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius:
                BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.verified_user_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'METRIFY',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.w900,
                  letterSpacing: 1.2,
                  color:
                      darkTextColor,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Smart packaged commodity verification',
                style: TextStyle(
                  fontSize: 12.5,
                  color:
                      Color(0xFF6B7B84),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIntro() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Verify with confidence.',
          style: TextStyle(
            fontSize: 31,
            height: 1.12,
            fontWeight:
                FontWeight.w900,
            color: darkTextColor,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'Sign in to keep your verification history, '
          'manage your preferences and access your customer account.',
          style: TextStyle(
            fontSize: 14.5,
            height: 1.5,
            color:
                Color(0xFF6B7B84),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(23),
        border: Border.all(
          color:
              const Color(0xFFDCE7EB),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration:
                      BoxDecoration(
                    color:
                        const Color(
                      0xFFEAF5F8,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),
                  child: const Icon(
                    Icons.lock_person_outlined,
                    color:
                        primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 11),
                const Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer login',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            darkTextColor,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Secure customer access',
                      style: TextStyle(
                        fontSize: 11,
                        color:
                            Color(0xFF71818A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller:
                  _emailController,
              keyboardType:
                  TextInputType.emailAddress,
              textInputAction:
                  TextInputAction.next,
              validator:
                  _validateEmail,
              decoration:
                  const InputDecoration(
                labelText:
                    'Email address',
                hintText:
                    'you@example.com',
                prefixIcon:
                    Icon(
                  Icons.email_outlined,
                ),
              ),
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller:
                  _passwordController,
              obscureText:
                  _obscurePassword,
              textInputAction:
                  TextInputAction.done,
              validator:
                  _validatePassword,
              onFieldSubmitted:
                  (_) => _login(),
              decoration:
                  InputDecoration(
                labelText:
                    'Password',
                hintText:
                    'Enter your password',
                prefixIcon:
                    const Icon(
                  Icons.lock_outline_rounded,
                ),
                suffixIcon:
                    IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword =
                          !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons
                            .visibility_outlined
                        : Icons
                            .visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment:
                  Alignment.centerRight,
              child: TextButton(
                onPressed:
                    _showForgotPassword,
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        primaryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed:
                    _isLoading
                        ? null
                        : _login,
                style:
                    FilledButton.styleFrom(
                  backgroundColor:
                      primaryColor,
                  foregroundColor:
                      Colors.white,
                  disabledBackgroundColor:
                      const Color(
                    0xFFB7CBD2,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      15,
                    ),
                  ),
                ),
                child:
                    _isLoading
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2.3,
                              color:
                                  Colors.white,
                            ),
                          )
                        : const Text(
                            'SIGN IN',
                            style:
                                TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  FontWeight.w900,
                              letterSpacing:
                                  0.7,
                            ),
                          ),
              ),
            ),
            const SizedBox(height: 13),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed:
                    _showCreateAccount,
                style:
                    OutlinedButton.styleFrom(
                  foregroundColor:
                      primaryColor,
                  side:
                      const BorderSide(
                    color:
                        Color(0xFFBDD5DE),
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),
                ),
                child: const Text(
                  'CREATE CUSTOMER ACCOUNT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        FontWeight.w900,
                    letterSpacing:
                        0.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration:
          const BoxDecoration(
        gradient:
            LinearGradient(
          begin:
              Alignment.topLeft,
          end:
              Alignment.bottomRight,
          colors: [
            Color(0xFF176B87),
            Color(0xFF0D526A),
          ],
        ),
        borderRadius:
            BorderRadius.all(
          Radius.circular(19),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration:
                BoxDecoration(
              color: Colors.white
                  .withValues(
                alpha: 0.14,
              ),
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),
            child: const Icon(
              Icons.play_circle_outline_rounded,
              color:
                  Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Prototype demo',
                  style:
                      TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Use the demo customer to enter the Metrify prototype.',
                  style:
                      TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color:
                        Color(0xFFD8EDF3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed:
                _isLoading
                    ? null
                    : _continueAsDemoCustomer,
            style:
                TextButton.styleFrom(
              foregroundColor:
                  Colors.white,
              backgroundColor:
                  Colors.white
                      .withValues(
                alpha: 0.12,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  10,
                ),
              ),
            ),
            child: const Text(
              'DEMO',
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.privacy_tip_outlined,
          size: 16,
          color:
              Color(0xFF71818A),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            'Customer data and verification history are handled within the customer account layer.',
            textAlign:
                TextAlign.center,
            style:
                const TextStyle(
              fontSize: 10.5,
              height: 1.4,
              color:
                  Color(0xFF71818A),
            ),
          ),
        ),
      ],
    );
  }
}