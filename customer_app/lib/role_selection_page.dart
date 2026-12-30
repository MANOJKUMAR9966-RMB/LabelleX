import 'package:flutter/material.dart';

import 'login_page.dart';
import 'inspector/inspector_login_page.dart';
import 'officer/officer_login_page.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({
    super.key,
  });

  static const Color primaryBlue =
      Color(0xFF0879E8);

  static const Color darkBlue =
      Color(0xFF103A66);

  static const Color darkText =
      Color(0xFF172D45);

  static const Color secondaryText =
      Color(0xFF667788);

  static const Color background =
      Color(0xFFF7FAFD);

  static const Color border =
      Color(0xFFDCE8F1);

  static const Color consumerLight =
      Color(0xFFE7F4FF);

  static const Color inspectorLight =
      Color(0xFFE8F8EF);

  static const Color authorityLight =
      Color(0xFFFFF1E3);

  static const Color inspectorGreen =
      Color(0xFF218C58);

  static const Color authorityOrange =
      Color(0xFFC76A15);

  void _openCustomerLogin(
    BuildContext context,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LoginPage(),
      ),
    );
  }

  void _openInspectorLogin(
    BuildContext context,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const InspectorLoginPage(),
      ),
    );
  }

  void _openAuthorityLogin(
    BuildContext context,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OfficerLoginPage(),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter:
                    _RoleBackgroundPainter(),
              ),
            ),
            SingleChildScrollView(
              padding:
                  const EdgeInsets.fromLTRB(
                20,
                24,
                20,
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
                        CrossAxisAlignment.center,
                    children: [
                      const SizedBox(
                        height: 18,
                      ),
                      _buildBrand(),
                      const SizedBox(
                        height: 34,
                      ),
                      _buildRoleCards(
                        context,
                      ),
                      const SizedBox(
                        height: 26,
                      ),
                      _buildBottomStatement(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Column(
      children: [
        RichText(
          textAlign:
              TextAlign.center,
          text:
              const TextSpan(
            children: [
              TextSpan(
                text:
                    'Welcome to\n',
                style:
                    TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w600,
                  color:
                      secondaryText,
                ),
              ),
              TextSpan(
                text:
                    'METRIFY',
                style:
                    TextStyle(
                  fontSize: 36,
                  height: 1.05,
                  fontWeight:
                      FontWeight.w900,
                  letterSpacing:
                      1.1,
                  color:
                      darkBlue,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        const Text(
          'Choose your login',
          style:
              TextStyle(
            fontSize: 13,
            fontWeight:
                FontWeight.w800,
            color:
                darkText,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleCards(
    BuildContext context,
  ) {
    return Column(
      children: [
        _RoleCard(
          icon:
              Icons.people_alt_outlined,
          iconBackground:
              consumerLight,
          iconColor:
              primaryBlue,
          title:
              'Consumer',
          description:
              'Verify packaged food products\nbefore you buy',
          accentColor:
              primaryBlue,
          onTap: () {
            _openCustomerLogin(
              context,
            );
          },
        ),
        const SizedBox(
          height: 12,
        ),
        _RoleCard(
          icon:
              Icons.shield_outlined,
          iconBackground:
              inspectorLight,
          iconColor:
              inspectorGreen,
          title:
              'Inspector',
          description:
              'Conduct field verification\nand manage cases',
          accentColor:
              inspectorGreen,
          onTap: () {
            _openInspectorLogin(
              context,
            );
          },
        ),
        const SizedBox(
          height: 12,
        ),
        _RoleCard(
          icon:
              Icons.account_balance_outlined,
          iconBackground:
              authorityLight,
          iconColor:
              authorityOrange,
          title:
              'Authority',
          description:
              'Monitor compliance and\ngenerate reports',
          accentColor:
              authorityOrange,
          onTap: () {
            _openAuthorityLogin(
              context,
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomStatement() {
    return Column(
      children: [
        const Text(
          '“Accurate Declarations. Fair Trade.\nStronger India.”',
          textAlign:
              TextAlign.center,
          style:
              TextStyle(
            fontSize: 12,
            height: 1.45,
            fontWeight:
                FontWeight.w600,
            color:
                darkBlue,
          ),
        ),
        const SizedBox(
          height: 12,
        ),
        Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 3,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFE88C33,
                ),
                borderRadius:
                    BorderRadius.circular(
                  99,
                ),
              ),
            ),
            const SizedBox(
              width: 4,
            ),
            Container(
              width: 30,
              height: 3,
              decoration:
                  BoxDecoration(
                color:
                    Colors.white,
                border:
                    Border.all(
                  color:
                      const Color(
                    0xFFDDE6EC,
                  ),
                ),
                borderRadius:
                    BorderRadius.circular(
                  99,
                ),
              ),
            ),
            const SizedBox(
              width: 4,
            ),
            Container(
              width: 30,
              height: 3,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFF3B945A,
                ),
                borderRadius:
                    BorderRadius.circular(
                  99,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleCard
    extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String description;
  final Color accentColor;
  final VoidCallback onTap;

  static const Color darkText =
      Color(0xFF172D45);

  static const Color secondaryText =
      Color(0xFF667788);

  static const Color cardBorder =
      Color(0xFFDCE8F1);

  @override
  Widget build(
    BuildContext context,
  ) {
    return Material(
      color:
          Colors.white,
      borderRadius:
          BorderRadius.circular(
        18,
      ),
      child: InkWell(
        onTap:
            onTap,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
        child:
            Container(
          width:
              double.infinity,
          padding:
              const EdgeInsets.all(
            14,
          ),
          decoration:
              BoxDecoration(
            color:
                Colors.white,
            borderRadius:
                BorderRadius.circular(
              18,
            ),
            border:
                Border.all(
              color:
                  cardBorder,
            ),
          ),
          child:
              Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration:
                    BoxDecoration(
                  color:
                      iconBackground,
                  borderRadius:
                      BorderRadius.circular(
                    15,
                  ),
                ),
                child:
                    Icon(
                  icon,
                  size: 30,
                  color:
                      iconColor,
                ),
              ),
              const SizedBox(
                width: 13,
              ),
              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:
                          const TextStyle(
                        fontSize: 15.5,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            darkText,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Text(
                      description,
                      style:
                          const TextStyle(
                        fontSize: 9.5,
                        height: 1.4,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                width: 6,
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color:
                    accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleBackgroundPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final Paint softBlue =
        Paint()
          ..color =
              const Color(
            0xFFEFF7FD,
          );

    final Paint softGold =
        Paint()
          ..color =
              const Color(
            0xFFFFF9F0,
          );

    final Paint linePaint =
        Paint()
          ..color =
              const Color(
            0xFFE4EEF4,
          )
          ..style =
              PaintingStyle.stroke
          ..strokeWidth =
              1;

    final Path topCurve =
        Path()
          ..moveTo(
            0,
            size.height *
                0.13,
          )
          ..quadraticBezierTo(
            size.width *
                0.34,
            0,
            size.width *
                0.65,
            size.height *
                0.12,
          )
          ..quadraticBezierTo(
            size.width *
                0.84,
            size.height *
                0.20,
            size.width,
            size.height *
                0.11,
          )
          ..lineTo(
            size.width,
            0,
          )
          ..lineTo(
            0,
            0,
          )
          ..close();

    canvas.drawPath(
      topCurve,
      softBlue,
    );

    final Path bottomCurve =
        Path()
          ..moveTo(
            0,
            size.height *
                0.90,
          )
          ..quadraticBezierTo(
            size.width *
                0.32,
            size.height *
                0.80,
            size.width *
                0.67,
            size.height *
                0.92,
          )
          ..quadraticBezierTo(
            size.width *
                0.85,
            size.height,
            size.width,
            size.height *
                0.88,
          )
          ..lineTo(
            size.width,
            size.height,
          )
          ..lineTo(
            0,
            size.height,
          )
          ..close();

    canvas.drawPath(
      bottomCurve,
      softGold,
    );

    final Path abstractLine =
        Path()
          ..moveTo(
            size.width *
                0.07,
            size.height *
                0.28,
          )
          ..quadraticBezierTo(
            size.width *
                0.30,
            size.height *
                0.18,
            size.width *
                0.57,
            size.height *
                0.27,
          )
          ..quadraticBezierTo(
            size.width *
                0.78,
            size.height *
                0.34,
            size.width *
                0.94,
            size.height *
                0.25,
          );

    canvas.drawPath(
      abstractLine,
      linePaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant
        _RoleBackgroundPainter
            oldDelegate,
  ) {
    return false;
  }
}