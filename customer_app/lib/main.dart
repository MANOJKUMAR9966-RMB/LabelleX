import 'dart:async';

import 'package:flutter/material.dart';

import 'role_selection_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const MetrifyApp(),
  );
}

class MetrifyApp extends StatelessWidget {
  const MetrifyApp({
    super.key,
    bool isLoggedIn = false,
  });

  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'METRIFY',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor:
            backgroundColor,
        colorScheme:
            ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.light,
        ),
        appBarTheme:
            const AppBarTheme(
          backgroundColor:
              backgroundColor,
          foregroundColor:
              darkTextColor,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme:
            const CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.all(
              Radius.circular(18),
            ),
          ),
        ),
        inputDecorationTheme:
            const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.all(
              Radius.circular(14),
            ),
            borderSide:
                BorderSide.none,
          ),
          enabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.all(
              Radius.circular(14),
            ),
            borderSide:
                BorderSide.none,
          ),
          focusedBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.all(
              Radius.circular(14),
            ),
            borderSide:
                BorderSide(
              color: primaryColor,
              width: 1.5,
            ),
          ),
        ),
      ),
      home:
          const _MetrifySplashPage(),
    );
  }
}

class _MetrifySplashPage extends StatefulWidget {
  const _MetrifySplashPage();

  @override
  State<_MetrifySplashPage> createState() =>
      _MetrifySplashPageState();
}

class _MetrifySplashPageState
    extends State<_MetrifySplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController
      _animationController;

  late final Animation<double>
      _fadeAnimation;

  late final Animation<double>
      _scaleAnimation;

  Timer? _navigationTimer;

  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color mutedTextColor =
      Color(0xFF71818A);

  @override
  void initState() {
    super.initState();

    _animationController =
        AnimationController(
      vsync: this,
      duration:
          const Duration(
        milliseconds: 1100,
      ),
    );

    _fadeAnimation =
        CurvedAnimation(
      parent:
          _animationController,
      curve:
          Curves.easeOut,
    );

    _scaleAnimation =
        Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent:
            _animationController,
        curve:
            Curves.easeOutBack,
      ),
    );

    _animationController.forward();

    _navigationTimer =
        Timer(
      const Duration(
        milliseconds: 2600,
      ),
      _openRoleSelection,
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _openRoleSelection() {
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return const RoleSelectionPage();
        },
        transitionsBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          final Animation<double> curved =
              CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );

          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
        transitionDuration:
            const Duration(
          milliseconds: 450,
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final Size size =
        MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor:
          backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter:
                    _SplashBackgroundPainter(),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity:
                    _fadeAnimation,
                child: ScaleTransition(
                  scale:
                      _scaleAnimation,
                  child:
                      SingleChildScrollView(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 24,
                    ),
                    child:
                        ConstrainedBox(
                      constraints:
                          BoxConstraints(
                        minHeight:
                            size.height -
                                48,
                        maxWidth:
                            520,
                      ),
                      child:
                          IntrinsicHeight(
                        child:
                            Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            _buildGovernmentHeader(),
                            const SizedBox(
                              height: 50,
                            ),
                            _buildMetrifyBrand(),
                            const SizedBox(
                              height: 19,
                            ),
                            const Text(
                              'Measure Right. Buy Safe.',
                              textAlign:
                                  TextAlign.center,
                              style:
                                  TextStyle(
                                fontSize: 20,
                                fontWeight:
                                    FontWeight.w900,
                                color:
                                    darkTextColor,
                              ),
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            const Text(
                              'Smart verification of packaged food products for a fair and transparent market.',
                              textAlign:
                                  TextAlign.center,
                              style:
                                  TextStyle(
                                fontSize: 13,
                                height:
                                    1.5,
                                fontWeight:
                                    FontWeight.w600,
                                color:
                                    mutedTextColor,
                              ),
                            ),
                            const SizedBox(
                              height: 36,
                            ),
                            _buildProductVisual(),
                            const SizedBox(
                              height: 42,
                            ),
                            _buildSecurityStatement(),
                            const SizedBox(
                              height: 28,
                            ),
                            _buildLoadingIndicator(),
                            const SizedBox(
                              height: 14,
                            ),
                            const Text(
                              'Preparing your secure verification workspace...',
                              textAlign:
                                  TextAlign.center,
                              style:
                                  TextStyle(
                                fontSize: 10,
                                fontWeight:
                                    FontWeight.w600,
                                color:
                                    mutedTextColor,
                              ),
                            ),
                            const SizedBox(
                              height: 36,
                            ),
                            _buildDigitalIndiaMark(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGovernmentHeader() {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration:
              BoxDecoration(
            color:
                Colors.white,
            borderRadius:
                BorderRadius.circular(
              14,
            ),
            border:
                Border.all(
              color:
                  const Color(
                0xFFDCE7EB,
              ),
            ),
          ),
          child:
              const Icon(
            Icons
                .account_balance_outlined,
            size: 30,
            color:
                darkTextColor,
          ),
        ),
        const SizedBox(
          width: 12,
        ),
        const Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Government of India',
                style:
                    TextStyle(
                  fontSize: 12,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      darkTextColor,
                ),
              ),
              SizedBox(
                height: 3,
              ),
              Text(
                'Department of Legal Metrology',
                style:
                    TextStyle(
                  fontSize: 10.5,
                  fontWeight:
                      FontWeight.w700,
                  color:
                      darkTextColor,
                ),
              ),
              SizedBox(
                height: 2,
              ),
              Text(
                'Consumer Affairs',
                style:
                    TextStyle(
                  fontSize: 9.5,
                  color:
                      mutedTextColor,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 8,
          ),
          decoration:
              BoxDecoration(
            color:
                Colors.white,
            borderRadius:
                BorderRadius.circular(
              11,
            ),
            border:
                Border.all(
              color:
                  const Color(
                0xFFDCE7EB,
              ),
            ),
          ),
          child:
              const Icon(
            Icons
                .verified_user_outlined,
            size: 22,
            color:
                primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildMetrifyBrand() {
    return Column(
      children: [
        Container(
          width: 86,
          height: 86,
          decoration:
              BoxDecoration(
            color:
                Colors.white,
            borderRadius:
                BorderRadius.circular(
              24,
            ),
            border:
                Border.all(
              color:
                  const Color(
                0xFFDCE7EB,
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color:
                    Color(0x10000000),
                blurRadius: 16,
                offset:
                    Offset(0, 7),
              ),
            ],
          ),
          child:
              Stack(
            alignment:
                Alignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFE9F4F7,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    15,
                  ),
                ),
              ),
              const Icon(
                Icons
                    .inventory_2_outlined,
                size: 31,
                color:
                    primaryColor,
              ),
              Positioned(
                right: 15,
                bottom: 14,
                child:
                    Container(
                  width: 20,
                  height: 20,
                  decoration:
                      const BoxDecoration(
                    color:
                        Color(
                      0xFF3F8F5A,
                    ),
                    shape:
                        BoxShape.circle,
                  ),
                  child:
                      const Icon(
                    Icons.check_rounded,
                    size: 13,
                    color:
                        Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 18,
        ),
        RichText(
          textAlign:
              TextAlign.center,
          text:
              const TextSpan(
            children: [
              TextSpan(
                text:
                    'METRIFY',
                style:
                    TextStyle(
                  fontSize: 42,
                  fontWeight:
                      FontWeight.w900,
                  letterSpacing:
                      0.4,
                  color:
                      Color(0xFF163746),
                ),
              ),
              TextSpan(
                text:
                    '✓',
                style:
                    TextStyle(
                  fontSize: 37,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(0xFF3F8F5A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductVisual() {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.fromLTRB(
        20,
        16,
        20,
        18,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          24,
        ),
        border:
            Border.all(
          color:
              const Color(
            0xFFDCE7EB,
          ),
        ),
      ),
      child:
          Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            crossAxisAlignment:
                CrossAxisAlignment.end,
            children: [
              _productPack(
                width: 76,
                height: 82,
                color:
                    const Color(
                  0xFFE6B56D,
                ),
                icon:
                    Icons
                        .inventory_2_outlined,
              ),
              const SizedBox(
                width: 12,
              ),
              _productPack(
                width: 62,
                height: 95,
                color:
                    const Color(
                  0xFFE7F0EC,
                ),
                icon:
                    Icons
                        .local_drink_outlined,
              ),
              const SizedBox(
                width: 12,
              ),
              _productPack(
                width: 72,
                height: 86,
                color:
                    const Color(
                  0xFF5DA776,
                ),
                icon:
                    Icons
                        .local_grocery_store_outlined,
              ),
              const SizedBox(
                width: 12,
              ),
              _productPack(
                width: 51,
                height: 74,
                color:
                    const Color(
                  0xFFF1C875,
                ),
                icon:
                    Icons
                        .local_drink_outlined,
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),
          const Text(
            'PACKAGED FOOD VERIFICATION',
            style:
                TextStyle(
              fontSize: 9,
              fontWeight:
                  FontWeight.w900,
              letterSpacing:
                  1.0,
              color:
                  primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _productPack({
    required double width,
    required double height,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: width,
      height: height,
      decoration:
          BoxDecoration(
        color:
            color,
        borderRadius:
            BorderRadius.circular(
          12,
        ),
        border:
            Border.all(
          color:
              Colors.black12,
        ),
      ),
      child:
          Stack(
        alignment:
            Alignment.center,
        children: [
          Icon(
            icon,
            size:
                width *
                    0.37,
            color:
                Colors.white
                    .withValues(
              alpha: 0.92,
            ),
          ),
          Positioned(
            right: 5,
            top: 5,
            child:
                Container(
              width: 20,
              height: 20,
              decoration:
                  const BoxDecoration(
                color:
                    Colors.white,
                shape:
                    BoxShape.circle,
              ),
              child:
                  const Icon(
                Icons.check_rounded,
                size: 13,
                color:
                    Color(
                  0xFF3F8F5A,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityStatement() {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.center,
      children: [
        _statementItem(
          icon:
              Icons.people_alt_outlined,
          text:
              'SAFE\\nCONSUMERS',
        ),
        const SizedBox(
          width: 22,
        ),
        _statementDivider(),
        const SizedBox(
          width: 22,
        ),
        _statementItem(
          icon:
              Icons.storefront_outlined,
          text:
              'FAIR\\nBUSINESSES',
        ),
        const SizedBox(
          width: 22,
        ),
        _statementDivider(),
        const SizedBox(
          width: 22,
        ),
        _statementItem(
          icon:
              Icons
                  .shield_outlined,
          text:
              'STRONGER\\nINDIA',
        ),
      ],
    );
  }

  Widget _statementItem({
    required IconData icon,
    required String text,
  }) {
    return Column(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration:
              BoxDecoration(
            color:
                const Color(
              0xFFEAF4F7,
            ),
            borderRadius:
                BorderRadius.circular(
              12,
            ),
          ),
          child:
              Icon(
            icon,
            size: 21,
            color:
                primaryColor,
          ),
        ),
        const SizedBox(
          height: 6,
        ),
        Text(
          text,
          textAlign:
              TextAlign.center,
          style:
              const TextStyle(
            fontSize: 7.5,
            height: 1.25,
            fontWeight:
                FontWeight.w900,
            color:
                darkTextColor,
          ),
        ),
      ],
    );
  }

  Widget _statementDivider() {
    return Container(
      width: 1,
      height: 43,
      color:
          const Color(
        0xFFD7E3E7,
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      width: 180,
      child:
          LinearProgressIndicator(
        minHeight: 4,
        borderRadius:
            BorderRadius.circular(
          999,
        ),
        backgroundColor:
            const Color(
          0xFFDCE7EB,
        ),
        valueColor:
            const AlwaysStoppedAnimation<
                Color>(
          primaryColor,
        ),
      ),
    );
  }

  Widget _buildDigitalIndiaMark() {
    return Column(
      children: [
        Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 25,
              height: 4,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFE98F3A,
                ),
                borderRadius:
                    BorderRadius.circular(
                  999,
                ),
              ),
            ),
            const SizedBox(
              width: 4,
            ),
            Container(
              width: 25,
              height: 4,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFFFFFFF,
                ),
                borderRadius:
                    BorderRadius.circular(
                  999,
                ),
                border:
                    Border.all(
                  color:
                      const Color(
                    0xFFD9E2E5,
                  ),
                ),
              ),
            ),
            const SizedBox(
              width: 4,
            ),
            Container(
              width: 25,
              height: 4,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFF3F8F5A,
                ),
                borderRadius:
                    BorderRadius.circular(
                  999,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 6,
        ),
        const Text(
          'Digital India',
          style:
              TextStyle(
            fontSize: 10,
            fontWeight:
                FontWeight.w900,
            color:
                Color(0xFF647780),
          ),
        ),
      ],
    );
  }
}

class _SplashBackgroundPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final Paint softBluePaint =
        Paint()
          ..color =
              const Color(
            0xFFEAF5F8,
          );

    final Paint softGreenPaint =
        Paint()
          ..color =
              const Color(
            0xFFEEF7F1,
          );

    final Paint linePaint =
        Paint()
          ..color =
              const Color(
            0xFFE1EBEE,
          )
          ..style =
              PaintingStyle.stroke
          ..strokeWidth =
              1.1;

    final Path topCurve =
        Path()
          ..moveTo(
            0,
            size.height * 0.18,
          )
          ..quadraticBezierTo(
            size.width * 0.35,
            size.height * 0.04,
            size.width * 0.75,
            size.height * 0.18,
          )
          ..quadraticBezierTo(
            size.width * 0.92,
            size.height * 0.24,
            size.width,
            size.height * 0.17,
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
      softBluePaint,
    );

    final Path bottomCurve =
        Path()
          ..moveTo(
            0,
            size.height * 0.84,
          )
          ..quadraticBezierTo(
            size.width * 0.32,
            size.height * 0.74,
            size.width * 0.68,
            size.height * 0.87,
          )
          ..quadraticBezierTo(
            size.width * 0.88,
            size.height * 0.95,
            size.width,
            size.height * 0.82,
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
      softGreenPaint,
    );

    for (
      int i = 0;
      i < 5;
      i++
    ) {
      final double offset =
          size.width *
              (0.08 +
                  i * 0.22);

      final Path curvedLine =
          Path()
            ..moveTo(
              offset -
                  size.width *
                      0.12,
              size.height *
                  0.96,
            )
            ..quadraticBezierTo(
              offset,
              size.height *
                  0.79,
              offset +
                  size.width *
                      0.10,
              size.height *
                      0.70,
            );

      canvas.drawPath(
        curvedLine,
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant
        _SplashBackgroundPainter
            oldDelegate,
  ) {
    return false;
  }
}