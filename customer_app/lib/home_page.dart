import 'package:flutter/material.dart';

import 'consumer_alerts_page.dart';
import 'declaration_parser.dart';
import 'history_page.dart';
import 'models/compliance_result.dart';
import 'models/verification_history_record.dart';
import 'scan_result_page.dart';
import 'services/compliance_engine.dart';
import 'services/verification_history_service.dart';
import 'scanner_page.dart';
import 'upload_page.dart';
import 'visual_identification_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
  });

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  late Future<
      List<VerificationHistoryRecord>>
      _historyFuture;

  @override
  void initState() {
    super.initState();

    _historyFuture =
        VerificationHistoryService
            .instance
            .getRecords();
  }

  Future<void> _refreshHistory() async {
    final Future<
        List<VerificationHistoryRecord>>
        future =
        VerificationHistoryService
            .instance
            .getRecords();

    setState(() {
      _historyFuture = future;
    });

    await future;
  }

  void _onNavigationChanged(
    int index,
  ) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openScanner() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const ScannerPage(),
      ),
    );
  }

  void _openUpload() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const UploadPage(),
      ),
    );
  }

  void _openVisualFoodQuality() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const UploadPage(
          visualFoodQualityMode:
              true,
        ),
      ),
    );
  }

  void _openVisualIdentification() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const VisualIdentificationPage(),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const HistoryPage(),
      ),
    );
  }

  void _openProductInfo() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const ProductInfoPage(),
      ),
    );
  }

  void _showSavedProducts() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Saved products will appear here when you save a verified product.',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 1:
        return _SearchPage(
          onScanPressed:
              _openScanner,
          onUploadPressed:
              _openUpload,
          onProductInfoPressed:
              _openProductInfo,
          onVisualFoodQualityPressed:
              _openVisualFoodQuality,
          onVisualIdentificationPressed:
              _openVisualIdentification,
        );

      case 2:
        return _ScanHomeTab(
          onScanPressed:
              _openScanner,
          onUploadPressed:
              _openUpload,
        );

      case 3:
        return const ConsumerAlertsPage();

      case 4:
        return _ConsumerProfilePage(
          onHistoryPressed:
              _openHistory,
          onUploadPressed:
              _openUpload,
          onProductInfoPressed:
              _openProductInfo,
          onVisualFoodQualityPressed:
              _openVisualFoodQuality,
          onVisualIdentificationPressed:
              _openVisualIdentification,
        );

      case 0:
      default:
        return _HomeContent(
          historyFuture:
              _historyFuture,
          onRefresh:
              _refreshHistory,
          onScanPressed:
              _openScanner,
          onUploadPressed:
              _openUpload,
          onHistoryPressed:
              _openHistory,
          onProductInfoPressed:
              _openProductInfo,
          onVisualFoodQualityPressed:
              _openVisualFoodQuality,
          onVisualIdentificationPressed:
              _openVisualIdentification,
          onSavedPressed:
              _showSavedProducts,
          onAlertsPressed: () {
            setState(() {
              _selectedIndex =
                  3;
            });
          },
          onSearchPressed: () {
            setState(() {
              _selectedIndex =
                  1;
            });
          },
        );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F8FC),
      body: SafeArea(
        child:
            _buildBody(),
      ),
      bottomNavigationBar:
          NavigationBar(
        backgroundColor:
            Colors.white,
        elevation: 8,
        height: 70,
        indicatorColor:
            const Color(0xFFDCEEFF),
        selectedIndex:
            _selectedIndex,
        onDestinationSelected:
            _onNavigationChanged,
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
              color:
                  Color(0xFF49627B),
            ),
            selectedIcon:
                Icon(
              Icons.home_rounded,
              color:
                  Color(0xFF0879E8),
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.search_rounded,
              color:
                  Color(0xFF49627B),
            ),
            selectedIcon:
                Icon(
              Icons.search_rounded,
              color:
                  Color(0xFF0879E8),
            ),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(
              Icons
                  .qr_code_scanner_outlined,
              color:
                  Color(0xFF49627B),
            ),
            selectedIcon:
                Icon(
              Icons
                  .qr_code_scanner_rounded,
              color:
                  Color(0xFF0879E8),
            ),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(
              Icons
                  .notifications_none_rounded,
              color:
                  Color(0xFF49627B),
            ),
            selectedIcon:
                Icon(
              Icons
                  .notifications_rounded,
              color:
                  Color(0xFF0879E8),
            ),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(
              Icons
                  .person_outline_rounded,
              color:
                  Color(0xFF49627B),
            ),
            selectedIcon:
                Icon(
              Icons.person_rounded,
              color:
                  Color(0xFF0879E8),
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeContent
    extends StatelessWidget {
  const _HomeContent({
    required this.historyFuture,
    required this.onRefresh,
    required this.onScanPressed,
    required this.onUploadPressed,
    required this.onHistoryPressed,
    required this.onProductInfoPressed,
    required this.onVisualFoodQualityPressed,
    required this.onVisualIdentificationPressed,
    required this.onSavedPressed,
    required this.onAlertsPressed,
    required this.onSearchPressed,
  });

  final Future<
      List<VerificationHistoryRecord>>
      historyFuture;

  final Future<void> Function()
      onRefresh;

  final VoidCallback
      onScanPressed;

  final VoidCallback
      onUploadPressed;

  final VoidCallback
      onHistoryPressed;

  final VoidCallback
      onProductInfoPressed;

  final VoidCallback
      onVisualFoodQualityPressed;

  final VoidCallback
      onVisualIdentificationPressed;

  final VoidCallback
      onSavedPressed;

  final VoidCallback
      onAlertsPressed;

  final VoidCallback
      onSearchPressed;

  static const Color
      primaryBlue =
      Color(0xFF0879E8);

  static const Color
      darkBlue =
      Color(0xFF103A66);

  static const Color
      darkText =
      Color(0xFF172D45);

  static const Color
      secondaryText =
      Color(0xFF667788);

  @override
  Widget build(
    BuildContext context,
  ) {
    return RefreshIndicator(
      color:
          primaryBlue,
      backgroundColor:
          Colors.white,
      onRefresh:
          onRefresh,
      child:
          SingleChildScrollView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.fromLTRB(
          12,
          0,
          12,
          18,
        ),
        child:
            Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            _buildTopHeader(),
            const SizedBox(
              height: 10,
            ),
            _buildSearchBar(),
            const SizedBox(
              height: 10,
            ),
            _buildScanCard(),
            const SizedBox(
              height: 10,
            ),
            _buildQuickActions(),
            const SizedBox(
              height: 11,
            ),
            _buildResponsibleBanner(),
            const SizedBox(
              height: 11,
            ),
            _buildLatestSafetyAlerts(),
            const SizedBox(
              height: 8,
            ),
            _buildLiveRecentVerification(),
            const SizedBox(
              height: 12,
            ),
            _buildHiddenToolsAccess(
              context,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.fromLTRB(
        8,
        12,
        8,
        7,
      ),
      decoration:
          const BoxDecoration(
        color:
            primaryBlue,
        borderRadius:
            BorderRadius.vertical(
          bottom:
              Radius.circular(22),
        ),
      ),
      child:
          Row(
        crossAxisAlignment:
            CrossAxisAlignment.center,
        children: [
          Expanded(
            child:
                Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                const Text(
                  'Hello,',
                  style:
                      TextStyle(
                    color:
                        Colors.white,
                    fontSize:
                        14,
                    fontWeight:
                        FontWeight
                            .w800,
                  ),
                ),
                const SizedBox(
                  height: 1,
                ),
                const Text(
                  'Stay Informed, Stay Safe! 👋',
                  style:
                      TextStyle(
                    color:
                        Colors.white,
                    fontSize:
                        13,
                    fontWeight:
                        FontWeight
                            .w700,
                  ),
                ),
                const SizedBox(
                  height: 1,
                ),
                Text(
                  'Legal Metrology consumer protection',
                  style:
                      TextStyle(
                    color:
                        Colors.white
                            .withValues(
                      alpha:
                          0.78,
                    ),
                    fontSize:
                        8.5,
                    fontWeight:
                        FontWeight
                            .w500,
                  ),
                ),
              ],
            ),
          ),
          Stack(
            clipBehavior:
                Clip.none,
            children: [
              Container(
                width: 35,
                height: 35,
                decoration:
                    BoxDecoration(
                  color:
                      Colors.white
                          .withValues(
                    alpha:
                        0.15,
                  ),
                  shape:
                      BoxShape.circle,
                ),
                child:
                    const Icon(
                  Icons
                      .notifications_none_rounded,
                  color:
                      Colors.white,
                  size: 22,
                ),
              ),
              Positioned(
                right: 1,
                top: 0,
                child:
                    Container(
                  width: 8,
                  height: 8,
                  decoration:
                      BoxDecoration(
                    color:
                        const Color(
                      0xFFFF4B5C,
                    ),
                    shape:
                        BoxShape.circle,
                    border:
                        Border.all(
                      color:
                          primaryBlue,
                      width:
                          1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            width: 7,
          ),
          GestureDetector(
            onTap: () {},
            child:
                Container(
              width: 36,
              height: 36,
              decoration:
                  BoxDecoration(
                color:
                    Colors.white,
                shape:
                    BoxShape.circle,
                border:
                    Border.all(
                  color:
                      const Color(
                    0xFFD6E7FB,
                  ),
                  width: 1.5,
                ),
              ),
              child:
                  const Icon(
                Icons.person_rounded,
                color:
                    primaryBlue,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap:
          onSearchPressed,
      child:
          Container(
        height: 43,
        width:
            double.infinity,
        decoration:
            BoxDecoration(
          color:
              Colors.white,
          borderRadius:
              BorderRadius.circular(
            13,
          ),
          border:
              Border.all(
            color:
                const Color(
              0xFFDCE6F0,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withValues(
                alpha:
                    0.035,
              ),
              blurRadius:
                  8,
              offset:
                  const Offset(
                0,
                3,
              ),
            ),
          ],
        ),
        child:
            Row(
          children: [
            const SizedBox(
              width: 12,
            ),
            const Icon(
              Icons.search_rounded,
              size: 21,
              color:
                  Color(0xFF31516E),
            ),
            const SizedBox(
              width: 8,
            ),
            const Expanded(
              child:
                  Text(
                'Search product, brand or barcode...',
                style:
                    TextStyle(
                  fontSize:
                      10.5,
                  color:
                      secondaryText,
                  fontWeight:
                      FontWeight
                          .w500,
                ),
              ),
            ),
            Container(
              width: 35,
              height: 35,
              margin:
                  const EdgeInsets.only(
                right: 4,
              ),
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFEAF3FF,
                ),
                borderRadius:
                    BorderRadius.circular(
                  10,
                ),
              ),
              child:
                  const Icon(
                Icons
                    .qr_code_scanner_rounded,
                size: 21,
                color:
                    primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanCard() {
    return GestureDetector(
      onTap:
          onScanPressed,
      child:
          Container(
        width:
            double.infinity,
        height: 105,
        decoration:
            BoxDecoration(
          gradient:
              const LinearGradient(
            begin:
                Alignment.topLeft,
            end:
                Alignment.bottomRight,
            colors: [
              Color(0xFF147FEA),
              Color(0xFF075FC5),
            ],
          ),
          borderRadius:
              BorderRadius.circular(
            15,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  primaryBlue.withValues(
                alpha:
                    0.22,
              ),
              blurRadius:
                  10,
              offset:
                  const Offset(
                0,
                5,
              ),
            ),
          ],
        ),
        child:
            Stack(
          children: [
            Positioned(
              left: -45,
              top: -34,
              child:
                  Container(
                width: 135,
                height: 135,
                decoration:
                    BoxDecoration(
                  color: Colors.white
                      .withValues(
                    alpha:
                        0.035,
                  ),
                  shape:
                      BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: -25,
              bottom: -35,
              child:
                  Container(
                width: 120,
                height: 120,
                decoration:
                    BoxDecoration(
                  color: Colors.white
                      .withValues(
                    alpha:
                        0.045,
                  ),
                  shape:
                      BoxShape.circle,
                ),
              ),
            ),
            Positioned.fill(
              child:
                  Row(
                children: [
                  const SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child:
                        Column(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                      children: [
                        Container(
                          width: 52,
                          height: 49,
                          decoration:
                              BoxDecoration(
                            color: Colors
                                .white
                                .withValues(
                              alpha:
                                  0.90,
                            ),
                            borderRadius:
                                BorderRadius
                                    .circular(
                              11,
                            ),
                          ),
                          child:
                              const Icon(
                            Icons
                                .photo_camera_rounded,
                            color:
                                primaryBlue,
                            size:
                                31,
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        const Text(
                          'SCAN PRODUCT',
                          style:
                              TextStyle(
                            color:
                                Colors.white,
                            fontSize:
                                13,
                            fontWeight:
                                FontWeight
                                    .w900,
                            letterSpacing:
                                0.15,
                          ),
                        ),
                        const SizedBox(
                          height: 1,
                        ),
                        const Text(
                          'Check compliance instantly',
                          style:
                              TextStyle(
                            color:
                                Color(
                              0xFFE7F2FF,
                            ),
                            fontSize:
                                8.5,
                            fontWeight:
                                FontWeight
                                    .w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding:
                        EdgeInsets.only(
                      right: 14,
                    ),
                    child:
                        Icon(
                      Icons
                          .chevron_right_rounded,
                      color:
                          Colors.white,
                      size:
                          31,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child:
              _quickAction(
            icon:
                Icons
                    .history_rounded,
            title:
                'Recent\nScans',
            iconColor:
                const Color(
              0xFF0879E8,
            ),
            onTap:
                onHistoryPressed,
          ),
        ),
        const SizedBox(
          width: 7,
        ),
        Expanded(
          child:
              _quickAction(
            icon:
                Icons
                    .notifications_active_rounded,
            title:
                'Safety\nAlerts',
            iconColor:
                const Color(
              0xFFFFB703,
            ),
            onTap:
                onAlertsPressed,
          ),
        ),
        const SizedBox(
          width: 7,
        ),
        Expanded(
          child:
              _quickAction(
            icon:
                Icons
                    .bar_chart_rounded,
            title:
                'Trending\nProducts',
            iconColor:
                const Color(
              0xFF176B87,
            ),
            onTap:
                onSearchPressed,
          ),
        ),
        const SizedBox(
          width: 7,
        ),
        Expanded(
          child:
              _quickAction(
            icon:
                Icons
                    .bookmark_rounded,
            title:
                'Saved\nProducts',
            iconColor:
                const Color(
              0xFF20965F,
            ),
            onTap:
                onSavedPressed,
          ),
        ),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color:
          Colors.white,
      borderRadius:
          BorderRadius.circular(
        11,
      ),
      child:
          InkWell(
        onTap:
            onTap,
        borderRadius:
            BorderRadius.circular(
          11,
        ),
        child:
            Container(
          height: 74,
          padding:
              const EdgeInsets.symmetric(
            vertical: 9,
            horizontal: 3,
          ),
          decoration:
              BoxDecoration(
            borderRadius:
                BorderRadius.circular(
              11,
            ),
            border:
                Border.all(
              color:
                  const Color(
                0xFFE5ECF3,
              ),
            ),
          ),
          child:
              Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color:
                    iconColor,
                size:
                    27,
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                title,
                textAlign:
                    TextAlign.center,
                style:
                    const TextStyle(
                  fontSize:
                      8,
                  height:
                      1.15,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      Color(
                    0xFF354B60,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResponsibleBanner() {
    return Container(
      width:
          double.infinity,
      height: 57,
      decoration:
          BoxDecoration(
        color:
            const Color(
          0xFFE8F5FF,
        ),
        borderRadius:
            BorderRadius.circular(
          13,
        ),
      ),
      child:
          Row(
        children: [
          const SizedBox(
            width: 12,
          ),
          const Expanded(
            child:
                Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  'Be a Responsible Consumer',
                  style:
                      TextStyle(
                    fontSize:
                        10.5,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        darkBlue,
                  ),
                ),
                SizedBox(
                  height: 2,
                ),
                Text(
                  'Check before you buy!',
                  style:
                      TextStyle(
                    fontSize:
                        9,
                    fontWeight:
                        FontWeight.w500,
                    color:
                        Color(
                      0xFF4B6277,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 72,
            child:
                _ConsumerIllustration(),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestSafetyAlerts() {
    return FutureBuilder<
        List<VerificationHistoryRecord>>(
      future:
          historyFuture,
      builder: (
        BuildContext context,
        AsyncSnapshot<
                List<VerificationHistoryRecord>>
            snapshot,
      ) {
        final List<
            VerificationHistoryRecord> records =
            snapshot.data ??
                const <
                    VerificationHistoryRecord>[];

        final List<
                VerificationHistoryRecord>
            alerts =
            records.where(
          (
            VerificationHistoryRecord
                record,
          ) =>
              record.overallStatus ==
                  ComplianceStatus.fail ||
              record.overallStatus ==
                  ComplianceStatus.review,
        ).toList();

        return Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child:
                      Text(
                    'Latest Safety Alerts',
                    style:
                        TextStyle(
                      fontSize:
                          13,
                      fontWeight:
                          FontWeight.w900,
                      color:
                          darkText,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap:
                      onAlertsPressed,
                  child:
                      const Text(
                    'View All',
                    style:
                        TextStyle(
                      fontSize:
                          9,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 6,
            ),
            if (snapshot.connectionState ==
                ConnectionState.waiting)
              _buildAlertLoading()
            else if (alerts.isNotEmpty)
              _LiveAlertCard(
                record:
                    alerts.first,
                onTap:
                    () {},
              )
            else
              _buildNoAlertCard(),
          ],
        );
      },
    );
  }

  Widget _buildAlertLoading() {
    return Container(
      width:
          double.infinity,
      height: 72,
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
            0xFFE4EBF1,
          ),
        ),
      ),
      child:
          const Center(
        child:
            SizedBox(
          width: 22,
          height: 22,
          child:
              CircularProgressIndicator(
            strokeWidth:
                2.5,
            color:
                Color(
              0xFF0879E8,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoAlertCard() {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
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
            0xFFE4EBF1,
          ),
        ),
      ),
      child:
          Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFEAF7F1,
              ),
              borderRadius:
                  BorderRadius.circular(
                10,
              ),
            ),
            child:
                const Icon(
              Icons
                  .verified_user_rounded,
              color:
                  Color(
                0xFF20965F,
              ),
              size:
                  21,
            ),
          ),
          const SizedBox(
            width: 10,
          ),
          const Expanded(
            child:
                Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  'No safety alerts yet',
                  style:
                      TextStyle(
                    fontSize:
                        10.5,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        Color(
                      0xFF344C61,
                    ),
                  ),
                ),
                SizedBox(
                  height: 3,
                ),
                Text(
                  'Your latest verification results will appear here when a product needs attention.',
                  style:
                      TextStyle(
                    fontSize:
                        8.5,
                    height:
                        1.35,
                    color:
                        Color(
                      0xFF758493,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveRecentVerification() {
    return FutureBuilder<
        List<VerificationHistoryRecord>>(
      future:
          historyFuture,
      builder: (
        BuildContext context,
        AsyncSnapshot<
                List<VerificationHistoryRecord>>
            snapshot,
      ) {
        final List<
            VerificationHistoryRecord> records =
            snapshot.data ??
                const <
                    VerificationHistoryRecord>[];

        if (records.isEmpty) {
          return const SizedBox.shrink();
        }

        final VerificationHistoryRecord
            latest =
            records.first;

        return Container(
          width:
              double.infinity,
          padding:
              const EdgeInsets.all(
            12,
          ),
          decoration:
              BoxDecoration(
            color:
                Colors.white,
            borderRadius:
                BorderRadius.circular(
              12,
            ),
            border:
                Border.all(
              color:
                  const Color(
                0xFFE4EBF1,
              ),
            ),
          ),
          child:
              Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration:
                    BoxDecoration(
                  color:
                      _statusBackground(
                    latest.overallStatus,
                  ),
                  borderRadius:
                      BorderRadius
                          .circular(
                    10,
                  ),
                ),
                child:
                    Icon(
                  _statusIcon(
                    latest.overallStatus,
                  ),
                  color:
                      _statusColor(
                    latest.overallStatus,
                  ),
                  size:
                      20,
                ),
              ),
              const SizedBox(
                width: 9,
              ),
              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    const Text(
                      'Latest verification',
                      style:
                          TextStyle(
                        fontSize:
                            8,
                        fontWeight:
                            FontWeight
                                .w700,
                        color:
                            Color(
                          0xFF778694,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                    Text(
                      _displayText(
                        latest.productName,
                        fallback:
                            'Food product',
                      ),
                      maxLines:
                          1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize:
                            10,
                        fontWeight:
                            FontWeight
                                .w900,
                        color:
                            darkText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                width:
                    7,
              ),
              Text(
                _statusLabel(
                  latest.overallStatus,
                ),
                style:
                    TextStyle(
                  fontSize:
                      8,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      _statusColor(
                    latest.overallStatus,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHiddenToolsAccess(
    BuildContext context,
  ) {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child:
          TextButton(
        onPressed:
            () {
          showModalBottomSheet<void>(
            context:
                context,
            backgroundColor:
                Colors.white,
            showDragHandle:
                true,
            builder:
                (
              BuildContext sheetContext,
            ) {
              return SafeArea(
                child:
                    Padding(
                  padding:
                      const EdgeInsets.fromLTRB(
                    18,
                    8,
                    18,
                    24,
                  ),
                  child:
                      Column(
                    mainAxisSize:
                        MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      const Text(
                        'More verification tools',
                        style:
                            TextStyle(
                          fontSize:
                              18,
                          fontWeight:
                              FontWeight
                                  .w900,
                          color:
                              darkText,
                        ),
                      ),
                      const SizedBox(
                        height:
                            5,
                      ),
                      const Text(
                        'All existing verification capabilities remain available without changing the main home layout.',
                        style:
                            TextStyle(
                          fontSize:
                              11,
                          height:
                              1.4,
                          color:
                              secondaryText,
                        ),
                      ),
                      const SizedBox(
                        height:
                            14,
                      ),
                      _ToolBottomSheetItem(
                        icon:
                            Icons
                                .photo_library_outlined,
                        title:
                            'Upload Product',
                        onTap:
                            () {
                          Navigator.of(
                            sheetContext,
                          ).pop();
                          onUploadPressed();
                        },
                      ),
                      _ToolBottomSheetItem(
                        icon:
                            Icons
                                .edit_note_rounded,
                        title:
                            'Product Information',
                        onTap:
                            () {
                          Navigator.of(
                            sheetContext,
                          ).pop();
                          onProductInfoPressed();
                        },
                      ),
                      _ToolBottomSheetItem(
                        icon:
                            Icons
                                .visibility_outlined,
                        title:
                            'Visual Food Quality',
                        onTap:
                            () {
                          Navigator.of(
                            sheetContext,
                          ).pop();
                          onVisualFoodQualityPressed();
                        },
                      ),
                      _ToolBottomSheetItem(
                        icon:
                            Icons
                                .image_search_rounded,
                        title:
                            'What Is This?',
                        onTap:
                            () {
                          Navigator.of(
                            sheetContext,
                          ).pop();
                          onVisualIdentificationPressed();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        child:
            const Text(
          'More verification tools',
          style:
              TextStyle(
            fontSize:
                9,
            color:
                Color(
              0xFF768695,
            ),
            fontWeight:
                FontWeight
                    .w700,
          ),
        ),
      ),
    );
  }

  String _displayText(
    String? value, {
    required String fallback,
  }) {
    if (value == null ||
        value.trim().isEmpty) {
      return fallback;
    }

    return value.trim();
  }
}

class _LiveAlertCard
    extends StatelessWidget {
  const _LiveAlertCard({
    required this.record,
    required this.onTap,
  });

  final VerificationHistoryRecord
      record;

  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    final bool failed =
        record.overallStatus ==
            ComplianceStatus.fail;

    final Color color =
        failed
            ? const Color(
                0xFFDE3346,
              )
            : const Color(
                0xFFD98A00,
              );

    final Color background =
        failed
            ? const Color(
                0xFFFFF0F2,
              )
            : const Color(
                0xFFFFF7E8,
              );

    final String productName =
        record.productName
                ?.trim()
                .isNotEmpty ==
            true
            ? record.productName!
            : 'Verified food product';

    final String issue =
        _issueText(record);

    return Material(
      color:
          background,
      borderRadius:
          BorderRadius.circular(
        11,
      ),
      child:
          InkWell(
        onTap:
            onTap,
        borderRadius:
            BorderRadius.circular(
          11,
        ),
        child:
            Container(
          width:
              double.infinity,
          padding:
              const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 9,
          ),
          child:
              Row(
            crossAxisAlignment:
                CrossAxisAlignment
                    .center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration:
                    BoxDecoration(
                  color:
                      Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    10,
                  ),
                ),
                child:
                    Icon(
                  failed
                      ? Icons
                          .gpp_bad_rounded
                      : Icons
                          .warning_amber_rounded,
                  color:
                      color,
                  size:
                      21,
                ),
              ),
              const SizedBox(
                width: 9,
              ),
              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration:
                          BoxDecoration(
                        color:
                            color,
                        borderRadius:
                            BorderRadius
                                .circular(
                          5,
                        ),
                      ),
                      child:
                          Text(
                        failed
                            ? 'NON-COMPLIANT'
                            : 'REVIEW',
                        style:
                            const TextStyle(
                          color:
                              Colors.white,
                          fontSize:
                              6.8,
                          fontWeight:
                              FontWeight
                                  .w900,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Text(
                      productName,
                      maxLines:
                          1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize:
                            10,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            Color(
                          0xFF33475A,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 1,
                    ),
                    Text(
                      issue,
                      maxLines:
                          1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize:
                            8,
                        color:
                            Color(
                          0xFF778695,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 1,
                    ),
                    Text(
                      _relativeTime(
                        record.verifiedAt,
                      ),
                      style:
                          const TextStyle(
                        fontSize:
                            7.5,
                        color:
                            Color(
                          0xFF8C9AA6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons
                    .chevron_right_rounded,
                color:
                    color,
                size:
                    22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _issueText(
    VerificationHistoryRecord record,
  ) {
    if (record.failedChecks >
        0) {
      return '${record.failedChecks} declaration check(s) require attention';
    }

    if (record.reviewChecks >
        0) {
      return '${record.reviewChecks} declaration check(s) require review';
    }

    if (record.crossVerificationFindings
        .isNotEmpty) {
      return 'Cross-verification requires attention';
    }

    return 'Verification result requires attention';
  }
}

class _ConsumerIllustration
    extends StatelessWidget {
  @override
  Widget build(
    BuildContext context,
  ) {
    return Stack(
      alignment:
          Alignment.bottomCenter,
      children: [
        Container(
          width: 56,
          height: 50,
          decoration:
              BoxDecoration(
            color:
                const Color(
              0xFFF7C29B,
            ),
            borderRadius:
                const BorderRadius
                    .vertical(
              top:
                  Radius.circular(
                27,
              ),
              bottom:
                  Radius.circular(
                11,
              ),
            ),
          ),
        ),
        Positioned(
          top: 1,
          child:
              Container(
            width: 34,
            height: 24,
            decoration:
                const BoxDecoration(
              color:
                  Color(
                0xFF1F2937,
              ),
              borderRadius:
                  BorderRadius.vertical(
                top:
                    Radius.circular(
                  17,
                ),
                bottom:
                    Radius.circular(
                  8,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 14,
          left: 6,
          child:
              Container(
            width: 10,
            height: 19,
            decoration:
                const BoxDecoration(
              color:
                  Color(
                0xFF60A5FA,
              ),
              borderRadius:
                  BorderRadius.vertical(
                top:
                    Radius.circular(
                  4,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 18,
          right: 6,
          child:
              Container(
            width: 12,
            height: 16,
            decoration:
                const BoxDecoration(
              color:
                  Color(
                0xFFF3C13A,
              ),
              borderRadius:
                  BorderRadius.vertical(
                top:
                    Radius.circular(
                  4,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 3,
          left: 2,
          child:
              Container(
            width: 16,
            height: 17,
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFF2A9D67,
              ),
              borderRadius:
                  BorderRadius.circular(
                4,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 3,
          right: 0,
          child:
              Container(
            width: 17,
            height: 22,
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFFE7A72B,
              ),
              borderRadius:
                  BorderRadius.circular(
                4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchPage
    extends StatefulWidget {
  const _SearchPage({
    required this.onScanPressed,
    required this.onUploadPressed,
    required this.onProductInfoPressed,
    required this.onVisualFoodQualityPressed,
    required this.onVisualIdentificationPressed,
  });

  final VoidCallback onScanPressed;
  final VoidCallback onUploadPressed;
  final VoidCallback onProductInfoPressed;
  final VoidCallback onVisualFoodQualityPressed;
  final VoidCallback onVisualIdentificationPressed;

  @override
  State<_SearchPage> createState() =>
      _SearchPageState();
}

class _SearchPageState
    extends State<_SearchPage> {
  final TextEditingController
      _controller =
      TextEditingController();

  String _query = '';

  @override
  void initState() {
    super.initState();

    _controller.addListener(
      () {
        setState(() {
          _query =
              _controller.text.trim();
        });
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final bool hasQuery =
        _query.isNotEmpty;

    return SingleChildScrollView(
      padding:
          const EdgeInsets.fromLTRB(
        18,
        22,
        18,
        30,
      ),
      child:
          Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Search',
            style:
                TextStyle(
              fontSize:
                  27,
              fontWeight:
                  FontWeight.w900,
              color:
                  Color(0xFF172D45),
            ),
          ),
          const SizedBox(
            height:
                6,
          ),
          const Text(
            'Search by food product name, brand or barcode.',
            style:
                TextStyle(
              fontSize:
                  12.5,
              height:
                  1.45,
              color:
                  Color(0xFF71818A),
            ),
          ),
          const SizedBox(
            height:
                18,
          ),
          TextField(
            controller:
                _controller,
            decoration:
                InputDecoration(
              hintText:
                  'Search product, brand or barcode...',
              prefixIcon:
                  const Icon(
                Icons.search_rounded,
              ),
              suffixIcon:
                  hasQuery
                      ? IconButton(
                          onPressed:
                              _controller
                                  .clear,
                          icon:
                              const Icon(
                            Icons
                                .close_rounded,
                          ),
                        )
                      : IconButton(
                          onPressed:
                              widget
                                  .onScanPressed,
                          icon:
                              const Icon(
                            Icons
                                .qr_code_scanner_rounded,
                            color:
                                Color(
                              0xFF0879E8,
                            ),
                          ),
                        ),
              border:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius
                        .circular(
                  15,
                ),
                borderSide:
                    BorderSide.none,
              ),
              filled:
                  true,
              fillColor:
                  Colors.white,
            ),
          ),
          const SizedBox(
            height:
                20,
          ),
          if (hasQuery)
            Container(
              width:
                  double.infinity,
              padding:
                  const EdgeInsets.all(
                16,
              ),
              decoration:
                  BoxDecoration(
                color:
                    Colors.white,
                borderRadius:
                    BorderRadius.circular(
                  15,
                ),
                border:
                    Border.all(
                  color:
                      const Color(
                    0xFFE1EAF2,
                  ),
                ),
              ),
              child:
                  Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration:
                        BoxDecoration(
                      color:
                          const Color(
                        0xFFEAF3FF,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                    ),
                    child:
                        const Icon(
                      Icons.search_rounded,
                      color:
                          Color(
                        0xFF0879E8,
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 11,
                  ),
                  Expanded(
                    child:
                        Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        const Text(
                          'Search entered',
                          style:
                              TextStyle(
                            fontSize:
                                11,
                            fontWeight:
                                FontWeight
                                    .w900,
                            color:
                                Color(
                              0xFF172D45,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        Text(
                          _query,
                          maxLines:
                              2,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                          style:
                              const TextStyle(
                            fontSize:
                                10,
                            color:
                                Color(
                              0xFF6C7B89,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else ...[
            _searchTool(
              icon:
                  Icons
                      .qr_code_scanner_rounded,
              title:
                  'Scan Product',
              subtitle:
                  'Use the camera to verify a packaged food product.',
              onTap:
                  widget.onScanPressed,
            ),
            const SizedBox(
              height:
                  10,
            ),
            _searchTool(
              icon:
                  Icons
                      .photo_library_outlined,
              title:
                  'Upload Product',
              subtitle:
                  'Upload a clear package-label image.',
              onTap:
                  widget.onUploadPressed,
            ),
            const SizedBox(
              height:
                  10,
            ),
            _searchTool(
              icon:
                  Icons
                      .edit_note_rounded,
              title:
                  'Product Information',
              subtitle:
                  'Enter declarations manually for automated screening.',
              onTap:
                  widget.onProductInfoPressed,
            ),
            const SizedBox(
              height:
                  10,
            ),
            _searchTool(
              icon:
                  Icons
                      .visibility_outlined,
              title:
                  'Visual Food Quality',
              subtitle:
                  'Screen visible food-item image patterns.',
              onTap:
                  widget
                      .onVisualFoodQualityPressed,
            ),
            const SizedBox(
              height:
                  10,
            ),
            _searchTool(
              icon:
                  Icons
                      .image_search_rounded,
              title:
                  'What Is This?',
              subtitle:
                  'Identify and understand the visible item in an image.',
              onTap:
                  widget
                      .onVisualIdentificationPressed,
            ),
          ],
        ],
      ),
    );
  }

  Widget _searchTool({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color:
          Colors.white,
      borderRadius:
          BorderRadius.circular(
        15,
      ),
      child:
          InkWell(
        onTap:
            onTap,
        borderRadius:
            BorderRadius.circular(
          15,
        ),
        child:
            Padding(
          padding:
              const EdgeInsets.all(
            14,
          ),
          child:
              Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFEAF3FF,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child:
                    Icon(
                  icon,
                  color:
                      const Color(
                    0xFF0879E8,
                  ),
                  size:
                      23,
                ),
              ),
              const SizedBox(
                width: 11,
              ),
              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      title,
                      style:
                          const TextStyle(
                        fontSize:
                            12,
                        fontWeight:
                            FontWeight
                                .w900,
                        color:
                            Color(
                          0xFF172D45,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 3,
                    ),
                    Text(
                      subtitle,
                      style:
                          const TextStyle(
                        fontSize:
                            9.5,
                        height:
                            1.35,
                        color:
                            Color(
                          0xFF71818A,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons
                    .chevron_right_rounded,
                color:
                    Color(0xFF0879E8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanHomeTab
    extends StatelessWidget {
  const _ScanHomeTab({
    required this.onScanPressed,
    required this.onUploadPressed,
  });

  final VoidCallback onScanPressed;
  final VoidCallback onUploadPressed;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Center(
      child:
          SingleChildScrollView(
        padding:
            const EdgeInsets.all(
          22,
        ),
        child:
            Column(
          children: [
            Container(
              width: 84,
              height: 84,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFE7F2FF,
                ),
                borderRadius:
                    BorderRadius.circular(
                  28,
                ),
              ),
              child:
                  const Icon(
                Icons
                    .qr_code_scanner_rounded,
                color:
                    Color(
                  0xFF0879E8,
                ),
                size:
                    44,
              ),
            ),
            const SizedBox(
              height: 18,
            ),
            const Text(
              'Scan a Product',
              textAlign:
                  TextAlign.center,
              style:
                  TextStyle(
                fontSize: 27,
                fontWeight:
                    FontWeight.w900,
                color:
                    Color(
                  0xFF172D45,
                ),
              ),
            ),
            const SizedBox(
              height: 8,
            ),
            const Text(
              'Capture the package barcode and label to run the complete verification pipeline.',
              textAlign:
                  TextAlign.center,
              style:
                  TextStyle(
                fontSize:
                    12.5,
                height:
                    1.45,
                color:
                    Color(
                  0xFF71818A,
                ),
              ),
            ),
            const SizedBox(
              height: 24,
            ),
            SizedBox(
              width:
                  double.infinity,
              height: 54,
              child:
                  FilledButton.icon(
                onPressed:
                    onScanPressed,
                icon:
                    const Icon(
                  Icons
                      .photo_camera_rounded,
                ),
                label:
                    const Text(
                  'OPEN CAMERA SCANNER',
                ),
                style:
                    FilledButton.styleFrom(
                  backgroundColor:
                      const Color(
                    0xFF0879E8,
                  ),
                  foregroundColor:
                      Colors.white,
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      15,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            SizedBox(
              width:
                  double.infinity,
              height: 50,
              child:
                  OutlinedButton.icon(
                onPressed:
                    onUploadPressed,
                icon:
                    const Icon(
                  Icons
                      .photo_library_outlined,
                ),
                label:
                    const Text(
                  'UPLOAD PRODUCT IMAGE',
                ),
                style:
                    OutlinedButton
                        .styleFrom(
                  foregroundColor:
                      const Color(
                    0xFF0879E8,
                  ),
                  side:
                      const BorderSide(
                    color:
                        Color(
                      0xFFBCD7EF,
                    ),
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      15,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            const _VerificationPipelineCard(),
          ],
        ),
      ),
    );
  }
}

class _VerificationPipelineCard
    extends StatelessWidget {
  const _VerificationPipelineCard();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width:
          double.infinity,
      padding:
          const EdgeInsets.all(
        15,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        border:
            Border.all(
          color:
              const Color(
            0xFFE2EAF1,
          ),
        ),
      ),
      child:
          const Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,
        children: [
          Text(
            'Verification pipeline',
            style:
                TextStyle(
              fontSize:
                  12,
              fontWeight:
                  FontWeight.w900,
              color:
                  Color(
                0xFF172D45,
              ),
            ),
          ),
          SizedBox(
            height:
                9,
          ),
          _PipelineRow(
            icon:
                Icons
                    .qr_code_rounded,
            text:
                'Barcode / QR identity signal',
          ),
          _PipelineRow(
            icon:
                Icons
                    .document_scanner_rounded,
            text:
                'OCR and declaration extraction',
          ),
          _PipelineRow(
            icon:
                Icons.gavel_rounded,
            text:
                'Legal Metrology compliance checks',
          ),
          _PipelineRow(
            icon:
                Icons
                    .fact_check_rounded,
            text:
                'Evidence-backed verification result',
          ),
        ],
      ),
    );
  }
}

class _PipelineRow
    extends StatelessWidget {
  const _PipelineRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 7,
      ),
      child:
          Row(
        children: [
          Icon(
            icon,
            size:
                17,
            color:
                const Color(
              0xFF0879E8,
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          Expanded(
            child:
                Text(
              text,
              style:
                  const TextStyle(
                fontSize:
                    9.5,
                color:
                    Color(
                  0xFF697A88,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveAlertsPage
    extends StatelessWidget {
  const _LiveAlertsPage({
    required this.historyFuture,
    required this.onRefresh,
  });

  final Future<
      List<VerificationHistoryRecord>>
      historyFuture;

  final Future<void> Function()
      onRefresh;

  @override
  Widget build(
    BuildContext context,
  ) {
    return RefreshIndicator(
      color:
          const Color(
        0xFF0879E8,
      ),
      onRefresh:
          onRefresh,
      child:
          FutureBuilder<
              List<VerificationHistoryRecord>>(
        future:
            historyFuture,
        builder: (
          BuildContext context,
          AsyncSnapshot<
                  List<VerificationHistoryRecord>>
              snapshot,
        ) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(
                color:
                    Color(
                  0xFF0879E8,
                ),
              ),
            );
          }

          final List<
              VerificationHistoryRecord> alerts =
              (snapshot.data ??
                      const <
                          VerificationHistoryRecord>[])
                  .where(
            (
              VerificationHistoryRecord
                  record,
            ) =>
                record.overallStatus ==
                    ComplianceStatus.fail ||
                record.overallStatus ==
                    ComplianceStatus.review,
          )
                  .toList();

          return ListView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding:
                const EdgeInsets.fromLTRB(
              18,
              22,
              18,
              30,
            ),
            children: [
              const Text(
                'Safety Alerts',
                style:
                    TextStyle(
                  fontSize:
                      27,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(
                    0xFF172D45,
                  ),
                ),
              ),
              const SizedBox(
                height:
                    6,
              ),
              const Text(
                'Live alerts generated from your actual verification history.',
                style:
                    TextStyle(
                  fontSize:
                      12,
                  height:
                      1.45,
                  color:
                      Color(
                    0xFF71818A,
                  ),
                ),
              ),
              const SizedBox(
                height:
                    18,
              ),
              if (alerts.isEmpty)
                Container(
                  padding:
                      const EdgeInsets.all(
                    22,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        Colors.white,
                    borderRadius:
                        BorderRadius.circular(
                      17,
                    ),
                    border:
                        Border.all(
                      color:
                          const Color(
                        0xFFE2EAF1,
                      ),
                    ),
                  ),
                  child:
                      const Column(
                    children: [
                      Icon(
                        Icons
                            .verified_user_rounded,
                        size:
                            46,
                        color:
                            Color(
                          0xFF20965F,
                        ),
                      ),
                      SizedBox(
                        height:
                            11,
                      ),
                      Text(
                        'No active safety alerts',
                        style:
                            TextStyle(
                          fontSize:
                              15,
                          fontWeight:
                              FontWeight
                                  .w900,
                          color:
                              Color(
                            0xFF344B5E,
                          ),
                        ),
                      ),
                      SizedBox(
                        height:
                            5,
                      ),
                      Text(
                        'Products requiring attention will appear here automatically after verification.',
                        textAlign:
                            TextAlign.center,
                        style:
                            TextStyle(
                          fontSize:
                              11.5,
                          height:
                              1.4,
                          color:
                              Color(
                            0xFF71818A,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (
                  final VerificationHistoryRecord
                      record
                  in alerts
                )
                  Padding(
                    padding:
                        const EdgeInsets.only(
                      bottom:
                          10,
                    ),
                    child:
                        _LiveAlertCard(
                      record:
                          record,
                      onTap:
                          () {},
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _ConsumerProfilePage
    extends StatelessWidget {
  const _ConsumerProfilePage({
    required this.onHistoryPressed,
    required this.onUploadPressed,
    required this.onProductInfoPressed,
    required this.onVisualFoodQualityPressed,
    required this.onVisualIdentificationPressed,
  });

  final VoidCallback onHistoryPressed;
  final VoidCallback onUploadPressed;
  final VoidCallback onProductInfoPressed;
  final VoidCallback onVisualFoodQualityPressed;
  final VoidCallback onVisualIdentificationPressed;

  @override
  Widget build(
    BuildContext context,
  ) {
    return SingleChildScrollView(
      padding:
          const EdgeInsets.fromLTRB(
        18,
        22,
        18,
        30,
      ),
      child:
          Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile',
            style:
                TextStyle(
              fontSize:
                  27,
              fontWeight:
                  FontWeight.w900,
              color:
                  Color(
                0xFF172D45,
              ),
            ),
          ),
          const SizedBox(
            height:
                16,
          ),
          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.all(
              18,
            ),
            decoration:
                BoxDecoration(
              color:
                  const Color(
                0xFF0879E8,
              ),
              borderRadius:
                  BorderRadius.circular(
                18,
              ),
            ),
            child:
                const Row(
              children: [
                CircleAvatar(
                  radius:
                      29,
                  backgroundColor:
                      Colors.white,
                  child:
                      Icon(
                    Icons
                        .person_rounded,
                    color:
                        Color(
                      0xFF0879E8,
                    ),
                    size:
                        32,
                  ),
                ),
                SizedBox(
                  width:
                      12,
                ),
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      'Consumer',
                      style:
                          TextStyle(
                        color:
                            Colors.white,
                        fontSize:
                            17,
                        fontWeight:
                            FontWeight
                                .w900,
                      ),
                    ),
                    SizedBox(
                      height:
                          3,
                    ),
                    Text(
                      'METRIFY consumer account',
                      style:
                          TextStyle(
                        color:
                            Color(
                          0xFFDDEEFF,
                        ),
                        fontSize:
                            10.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(
            height:
                14,
          ),
          _profileOption(
            icon:
                Icons.history_rounded,
            title:
                'Verification History',
            subtitle:
                'View your completed product checks.',
            onTap:
                onHistoryPressed,
          ),
          const SizedBox(
            height:
                10,
          ),
          _profileOption(
            icon:
                Icons.photo_library_outlined,
            title:
                'Upload Product',
            subtitle:
                'Submit a package-label image for verification.',
            onTap:
                onUploadPressed,
          ),
          const SizedBox(
            height:
                10,
          ),
          _profileOption(
            icon:
                Icons.edit_note_rounded,
            title:
                'Product Information',
            subtitle:
                'Enter product declarations manually.',
            onTap:
                onProductInfoPressed,
          ),
          const SizedBox(
            height:
                10,
          ),
          _profileOption(
            icon:
                Icons.visibility_outlined,
            title:
                'Visual Food Quality',
            subtitle:
                'Screen visible quality patterns.',
            onTap:
                onVisualFoodQualityPressed,
          ),
          const SizedBox(
            height:
                10,
          ),
          _profileOption(
            icon:
                Icons.image_search_rounded,
            title:
                'What Is This?',
            subtitle:
                'Identify visible food items.',
            onTap:
                onVisualIdentificationPressed,
          ),
        ],
      ),
    );
  }

  Widget _profileOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color:
          Colors.white,
      borderRadius:
          BorderRadius.circular(
        15,
      ),
      child:
          InkWell(
        onTap:
            onTap,
        borderRadius:
            BorderRadius.circular(
          15,
        ),
        child:
            Padding(
          padding:
              const EdgeInsets.all(
            14,
          ),
          child:
              Row(
            children: [
              Container(
                width:
                    45,
                height:
                    45,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFEAF3FF,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child:
                    Icon(
                  icon,
                  color:
                      const Color(
                    0xFF0879E8,
                  ),
                  size:
                      23,
                ),
              ),
              const SizedBox(
                width:
                    11,
              ),
              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      title,
                      style:
                          const TextStyle(
                        fontSize:
                            12,
                        fontWeight:
                            FontWeight
                                .w900,
                        color:
                            Color(
                          0xFF172D45,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height:
                          3,
                    ),
                    Text(
                      subtitle,
                      style:
                          const TextStyle(
                        fontSize:
                            9.5,
                        height:
                            1.35,
                        color:
                            Color(
                          0xFF71818A,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons
                    .chevron_right_rounded,
                color:
                    Color(
                  0xFF0879E8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolBottomSheetItem
    extends StatelessWidget {
  const _ToolBottomSheetItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return ListTile(
      contentPadding:
          EdgeInsets.zero,
      leading:
          Container(
        width:
            40,
        height:
            40,
        decoration:
            BoxDecoration(
          color:
              const Color(
            0xFFEAF3FF,
          ),
          borderRadius:
              BorderRadius.circular(
            11,
          ),
        ),
        child:
            Icon(
          icon,
          color:
              const Color(
            0xFF0879E8,
          ),
        ),
      ),
      title:
          Text(
        title,
        style:
            const TextStyle(
          fontSize:
              12,
          fontWeight:
              FontWeight.w800,
          color:
              Color(
            0xFF172D45,
          ),
        ),
      ),
      trailing:
          const Icon(
        Icons
            .chevron_right_rounded,
        color:
            Color(
          0xFF708392,
        ),
      ),
      onTap:
          onTap,
    );
  }
}

Color _statusColor(
  ComplianceStatus status,
) {
  switch (status) {
    case ComplianceStatus.pass:
      return const Color(
        0xFF20965F,
      );

    case ComplianceStatus.fail:
      return const Color(
        0xFFDE3346,
      );

    case ComplianceStatus.review:
      return const Color(
        0xFFD98A00,
      );

    case ComplianceStatus.notApplicable:
      return const Color(
        0xFF71818A,
      );
  }
}

Color _statusBackground(
  ComplianceStatus status,
) {
  switch (status) {
    case ComplianceStatus.pass:
      return const Color(
        0xFFEAF7F1,
      );

    case ComplianceStatus.fail:
      return const Color(
        0xFFFFEDEF,
      );

    case ComplianceStatus.review:
      return const Color(
        0xFFFFF6E8,
      );

    case ComplianceStatus.notApplicable:
      return const Color(
        0xFFF0F3F5,
      );
  }
}

IconData _statusIcon(
  ComplianceStatus status,
) {
  switch (status) {
    case ComplianceStatus.pass:
      return Icons
          .verified_rounded;

    case ComplianceStatus.fail:
      return Icons
          .gpp_bad_rounded;

    case ComplianceStatus.review:
      return Icons
          .warning_amber_rounded;

    case ComplianceStatus.notApplicable:
      return Icons
          .remove_circle_outline;
  }
}

String _statusLabel(
  ComplianceStatus status,
) {
  switch (status) {
    case ComplianceStatus.pass:
      return 'COMPLIANT';

    case ComplianceStatus.fail:
      return 'NON-COMPLIANT';

    case ComplianceStatus.review:
      return 'REVIEW';

    case ComplianceStatus.notApplicable:
      return 'N/A';
  }
}

String _relativeTime(
  DateTime time,
) {
  final Duration difference =
      DateTime.now().difference(
    time,
  );

  if (difference.isNegative) {
    return 'Just now';
  }

  if (difference.inMinutes <
      1) {
    return 'Just now';
  }

  if (difference.inMinutes <
      60) {
    return '${difference.inMinutes} min ago';
  }

  if (difference.inHours < 24) {
    return '${difference.inHours} hr ago';
  }

  if (difference.inDays < 7) {
    return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
  }

  return '${time.day.toString().padLeft(2, '0')}/'
      '${time.month.toString().padLeft(2, '0')}/'
      '${time.year}';
}

class ProductInfoPage
    extends StatefulWidget {
  const ProductInfoPage({
    super.key,
  });

  @override
  State<ProductInfoPage> createState() =>
      _ProductInfoPageState();
}

class _ProductInfoPageState
    extends State<ProductInfoPage> {
  final TextEditingController
      _productNameController =
      TextEditingController();

  final TextEditingController
      _genericNameController =
      TextEditingController();

  final TextEditingController
      _manufacturerController =
      TextEditingController();

  final TextEditingController
      _quantityController =
      TextEditingController();

  final TextEditingController
      _mrpController =
      TextEditingController();

  final TextEditingController
      _countryController =
      TextEditingController();

  bool _isAnalyzing =
      false;

  @override
  void dispose() {
    _productNameController.dispose();
    _genericNameController.dispose();
    _manufacturerController.dispose();
    _quantityController.dispose();
    _mrpController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _isAnalyzing =
          true;
    });

    await Future<void>.delayed(
      const Duration(
        milliseconds: 350,
      ),
    );

    final String productName =
        _productNameController
            .text
            .trim();

    final String genericName =
        _genericNameController
            .text
            .trim();

    final String manufacturer =
        _manufacturerController
            .text
            .trim();

    final String quantity =
        _quantityController
            .text
            .trim();

    final String mrp =
        _mrpController
            .text
            .trim();

    final String country =
        _countryController
            .text
            .trim();

    final String rawText = [
      if (productName.isNotEmpty)
        'PRODUCT NAME: $productName',
      if (genericName.isNotEmpty)
        'COMMON OR GENERIC NAME: $genericName',
      if (manufacturer.isNotEmpty)
        'MANUFACTURER: $manufacturer',
      if (country.isNotEmpty)
        'COUNTRY OF ORIGIN: $country',
      if (quantity.isNotEmpty)
        'NET QUANTITY: $quantity',
      if (mrp.isNotEmpty)
        'MRP: $mrp',
    ].join('\n');

    final ProductDeclarations
        declarations =
        DeclarationParser.parse(
      ocrText:
          rawText,
    );

    final ComplianceResult
        complianceResult =
        ComplianceEngine.analyze(
      declarations:
          declarations,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isAnalyzing =
          false;
    });

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ScanResultPage(
          declarations:
              declarations,
          complianceResult:
              complianceResult,
          ocrText:
              rawText,
          verificationMethod:
              'Manual Product Information',
          verificationTime:
              DateTime.now(),
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(
        0xFFF5F8FC,
      ),
      appBar:
          AppBar(
        backgroundColor:
            Colors.white,
        foregroundColor:
            const Color(
          0xFF172D45,
        ),
        elevation:
            0,
        title:
            const Text(
          'Product Information',
          style:
              TextStyle(
            fontSize:
                16,
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ),
      body:
          SafeArea(
        child:
            SingleChildScrollView(
          padding:
              const EdgeInsets.fromLTRB(
            16,
            15,
            16,
            25,
          ),
          child:
              Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter Product Details',
                style:
                    TextStyle(
                  fontSize:
                      24,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(
                    0xFF172D45,
                  ),
                ),
              ),
              const SizedBox(
                height:
                    6,
              ),
              const Text(
                'Provide visible package declarations for a rule-based compliance screening.',
                style:
                    TextStyle(
                  fontSize:
                      11.5,
                  height:
                      1.4,
                  color:
                      Color(
                    0xFF71818A,
                  ),
                ),
              ),
              const SizedBox(
                height:
                    18,
              ),
              _inputField(
                controller:
                    _productNameController,
                label:
                    'Product Name',
                hint:
                    'e.g. Wheat Flour',
                icon:
                    Icons.inventory_2_outlined,
              ),
              const SizedBox(
                height:
                    10,
              ),
              _inputField(
                controller:
                    _genericNameController,
                label:
                    'Common / Generic Name',
                hint:
                    'e.g. Whole Wheat Flour',
                icon:
                    Icons.label_outline_rounded,
              ),
              const SizedBox(
                height:
                    10,
              ),
              _inputField(
                controller:
                    _manufacturerController,
                label:
                    'Manufacturer',
                hint:
                    'Manufacturer or packer',
                icon:
                    Icons.factory_outlined,
              ),
              const SizedBox(
                height:
                    10,
              ),
              _inputField(
                controller:
                    _countryController,
                label:
                    'Country of Origin',
                hint:
                    'e.g. India',
                icon:
                    Icons.public_outlined,
              ),
              const SizedBox(
                height:
                    10,
              ),
              _inputField(
                controller:
                    _quantityController,
                label:
                    'Net Quantity',
                hint:
                    'e.g. 1 kg',
                icon:
                    Icons.scale_outlined,
              ),
              const SizedBox(
                height:
                    10,
              ),
              _inputField(
                controller:
                    _mrpController,
                label:
                    'MRP',
                hint:
                    'e.g. ₹120',
                icon:
                    Icons.currency_rupee_rounded,
              ),
              const SizedBox(
                height:
                    18,
              ),
              Container(
                width:
                    double.infinity,
                padding:
                    const EdgeInsets.all(
                  13,
                ),
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFEAF3FF,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    13,
                  ),
                ),
                child:
                    const Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Icon(
                      Icons
                          .info_outline_rounded,
                      size:
                          18,
                      color:
                          Color(
                        0xFF0879E8,
                      ),
                    ),
                    SizedBox(
                      width:
                          8,
                    ),
                    Expanded(
                      child:
                          Text(
                        'This screening evaluates the information you provide against the available Legal Metrology declaration rules.',
                        style:
                            TextStyle(
                          fontSize:
                              9.5,
                          height:
                              1.4,
                          color:
                              Color(
                            0xFF4F6575,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height:
                    18,
              ),
              SizedBox(
                width:
                    double.infinity,
                height:
                    52,
                child:
                    FilledButton.icon(
                  onPressed:
                      _isAnalyzing
                          ? null
                          : _analyze,
                  icon:
                      _isAnalyzing
                          ? const SizedBox(
                              width:
                                  18,
                              height:
                                  18,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth:
                                    2,
                                color:
                                    Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons
                                  .fact_check_rounded,
                            ),
                  label:
                      Text(
                    _isAnalyzing
                        ? 'ANALYZING...'
                        : 'ANALYZE COMPLIANCE',
                  ),
                  style:
                      FilledButton.styleFrom(
                    backgroundColor:
                        const Color(
                      0xFF0879E8,
                    ),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController
        controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment
              .start,
      children: [
        Padding(
          padding:
              const EdgeInsets.only(
            left: 2,
            bottom: 5,
          ),
          child:
              Text(
            label,
            style:
                const TextStyle(
              fontSize:
                  10,
              fontWeight:
                  FontWeight.w800,
              color:
                  Color(
                0xFF314A5D,
              ),
            ),
          ),
        ),
        TextField(
          controller:
              controller,
          decoration:
              InputDecoration(
            hintText:
                hint,
            prefixIcon:
                Icon(
              icon,
              size:
                  19,
            ),
            filled:
                true,
            fillColor:
                Colors.white,
            border:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
              borderSide:
                  const BorderSide(
                color:
                    Color(
                  0xFFE1E8EE,
                ),
              ),
            ),
            enabledBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
              borderSide:
                  const BorderSide(
                color:
                    Color(
                  0xFFE1E8EE,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}