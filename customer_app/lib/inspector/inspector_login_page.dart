import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'inspector_dashboard_page.dart';

const Color inspectorLoginPrimaryColor =
    Color(0xFF176B87);

const Color inspectorLoginDarkTextColor =
    Color(0xFF163746);

const Color inspectorLoginSecondaryTextColor =
    Color(0xFF687A83);

const Color inspectorLoginBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorLoginPage extends StatefulWidget {
  const InspectorLoginPage({
    super.key,
    this.onAuthenticated,
  });

  final VoidCallback? onAuthenticated;

  @override
  State<InspectorLoginPage> createState() =>
      _InspectorLoginPageState();
}

class _InspectorLoginPageState
    extends State<InspectorLoginPage> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final TextEditingController _inspectorIdController =
      TextEditingController(
    text: 'inspector@metrify.demo',
  );

  final TextEditingController _passwordController =
      TextEditingController(
    text: 'inspector123',
  );

  bool _obscurePassword = true;
  bool _isSigningIn = false;

  static const String _loggedInKey =
      'metrify_inspector_logged_in';

  static const String _inspectorIdKey =
      'metrify_inspector_id';

  @override
  void dispose() {
    _inspectorIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn({
    bool demoMode = false,
  }) async {
    if (_isSigningIn) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    if (!demoMode) {
      final valid =
          _formKey.currentState?.validate() ?? false;

      if (!valid) {
        return;
      }
    }

    setState(() {
      _isSigningIn = true;
    });

    final preferences =
        await SharedPreferences.getInstance();

    await preferences.setBool(
      _loggedInKey,
      true,
    );

    await preferences.setString(
      _inspectorIdKey,
      _inspectorIdController.text.trim().isEmpty
          ? 'inspector@metrify.demo'
          : _inspectorIdController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isSigningIn = false;
    });

    widget.onAuthenticated?.call();

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            const InspectorDashboardPage(),
      ),
    );
  }

  void _fillDemoAccount() {
    setState(() {
      _inspectorIdController.text =
          'inspector@metrify.demo';
      _passwordController.text =
          'inspector123';
    });
  }

  void _showAccessInfo() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              22,
              8,
              22,
              28,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inspector access',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorLoginDarkTextColor,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Inspector accounts provide access to flagged product verifications, evidence review, assigned inspection cases and case-status workflows.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color:
                        inspectorLoginSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color:
                        inspectorLoginBackgroundColor,
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                  child: const Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.security_outlined,
                        color:
                            inspectorLoginPrimaryColor,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Production authentication should use the official government identity and role-control system.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.45,
                            color:
                                inspectorLoginSecondaryTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          inspectorLoginBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.fromLTRB(
              24,
              18,
              24,
              30,
            ),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: 680,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 38),
                  const Text(
                    'Inspector access.',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color:
                          inspectorLoginDarkTextColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to review flagged product verifications, inspect evidence and manage assigned cases.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                      color:
                          inspectorLoginSecondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildLoginCard(),
                  const SizedBox(height: 16),
                  _buildDemoCard(),
                  const SizedBox(height: 16),
                  _buildSecurityNote(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            color: inspectorLoginPrimaryColor,
            borderRadius:
                BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: Colors.white,
            size: 36,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'METRIFY',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                  color:
                      inspectorLoginDarkTextColor,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'Inspector workspace',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color:
                      inspectorLoginSecondaryTextColor,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Access information',
          onPressed: _showAccessInfo,
          icon: const Icon(
            Icons.info_outline_rounded,
            color:
                inspectorLoginSecondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        26,
        24,
        26,
        26,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(28),
        border: Border.all(
          color:
              inspectorLoginSecondaryTextColor
                  .withValues(alpha: 0.16),
        ),
        boxShadow: [
          BoxShadow(
            blurRadius: 28,
            offset: const Offset(0, 10),
            color: Colors.black.withValues(
              alpha: 0.035,
            ),
          ),
        ],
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
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color:
                        inspectorLoginPrimaryColor
                            .withValues(alpha: 0.09),
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color:
                        inspectorLoginPrimaryColor,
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
                        'Authorized inspector',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color:
                              inspectorLoginDarkTextColor,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Role-based access',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color:
                              inspectorLoginSecondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Inspector ID',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color:
                    inspectorLoginSecondaryTextColor,
              ),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _inspectorIdController,
              keyboardType:
                  TextInputType.emailAddress,
              textInputAction:
                  TextInputAction.next,
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.badge_outlined,
                ),
                hintText:
                    'Enter inspector ID',
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Enter your inspector ID';
                }
                return null;
              },
            ),
            const SizedBox(height: 17),
            const Text(
              'Password',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color:
                    inspectorLoginSecondaryTextColor,
              ),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction:
                  TextInputAction.done,
              onFieldSubmitted: (_) =>
                  _signIn(),
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                ),
                hintText: 'Enter password',
                suffixIcon: IconButton(
                  tooltip:
                      _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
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
              validator: (value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Enter your password';
                }

                if (value.length < 6) {
                  return 'Password must contain at least 6 characters';
                }

                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _isSigningIn
                    ? null
                    : () => _signIn(),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      inspectorLoginPrimaryColor,
                  disabledBackgroundColor:
                      inspectorLoginPrimaryColor
                          .withValues(alpha: 0.55),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
                child: _isSigningIn
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'SIGN IN AS INSPECTOR',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              FontWeight.w900,
                          letterSpacing: 0.2,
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
      padding: const EdgeInsets.fromLTRB(
        18,
        15,
        16,
        15,
      ),
      decoration: BoxDecoration(
        gradient:
            const LinearGradient(
          colors: [
            Color(0xFF176B87),
            Color(0xFF155A70),
          ],
        ),
        borderRadius:
            BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.15,
              ),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.code_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Prototype access',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Use the demo inspector account to enter the prototype.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE6F5F9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: _isSigningIn
                ? null
                : () async {
                    _fillDemoAccount();
                    await _signIn(
                      demoMode: true,
                    );
                  },
            style: TextButton.styleFrom(
              backgroundColor:
                  Colors.white.withValues(
                alpha: 0.14,
              ),
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(13),
              ),
            ),
            child: _isSigningIn
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'DEMO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w900,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            inspectorLoginBackgroundColor,
        borderRadius:
            BorderRadius.circular(17),
        border: Border.all(
          color:
              inspectorLoginSecondaryTextColor
                  .withValues(alpha: 0.13),
        ),
      ),
      child: const Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 19,
            color:
                inspectorLoginPrimaryColor,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Inspector access is separated from customer access. Final production authorization must come from the official identity and role-control system.',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color:
                    inspectorLoginSecondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}