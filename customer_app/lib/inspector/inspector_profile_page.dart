import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color inspectorProfilePrimaryColor =
    Color(0xFF176B87);

const Color inspectorProfileDarkTextColor =
    Color(0xFF163746);

const Color inspectorProfileSecondaryTextColor =
    Color(0xFF6B7B84);

const Color inspectorProfileBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorProfilePage extends StatefulWidget {
  const InspectorProfilePage({
    super.key,
  });

  @override
  State<InspectorProfilePage> createState() =>
      _InspectorProfilePageState();
}

class _InspectorProfilePageState
    extends State<InspectorProfilePage> {
  static const String _inspectorIdKey =
      'metrify_inspector_id';

  static const String _loggedInKey =
      'metrify_inspector_logged_in';

  String _inspectorId = 'INS-1042';
  bool _notificationsEnabled = true;
  bool _priorityAlertsEnabled = true;
  bool _slaAlertsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final preferences =
        await SharedPreferences.getInstance();

    final savedId = preferences.getString(
      _inspectorIdKey,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      if (savedId != null &&
          savedId.trim().isNotEmpty) {
        _inspectorId = savedId;
      }
    });
  }

  Future<void> _setNotifications(
    bool value,
  ) async {
    if (!mounted) {
      return;
    }

    setState(() {
      _notificationsEnabled = value;

      if (!value) {
        _priorityAlertsEnabled = false;
        _slaAlertsEnabled = false;
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  void _showRoleInfo() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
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
                Text(
                  'Inspector role',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorProfileDarkTextColor,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Inspector access is intended for reviewing flagged product verifications, examining evidence, recording inspection observations and managing assigned cases.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color:
                        inspectorProfileSecondaryTextColor,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Automated OCR, computer-vision and barcode signals are assistive inputs. The inspector remains responsible for the recorded inspection decision.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color:
                        inspectorProfileSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSecurityInfo() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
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
                Text(
                  'Account security',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorProfileDarkTextColor,
                  ),
                ),
                SizedBox(height: 12),
                _SecurityRow(
                  icon:
                      Icons.verified_user_outlined,
                  title: 'Role-based access',
                  detail:
                      'Inspector access is separated from customer access.',
                ),
                SizedBox(height: 10),
                _SecurityRow(
                  icon: Icons.lock_outline_rounded,
                  title: 'Session protection',
                  detail:
                      'The prototype stores only the local inspector session state.',
                ),
                SizedBox(height: 10),
                _SecurityRow(
                  icon:
                      Icons.admin_panel_settings_outlined,
                  title: 'Production control',
                  detail:
                      'Official identity and authorization services should govern production access.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSignOutDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Sign out?',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color:
                  inspectorProfileDarkTextColor,
            ),
          ),
          content: const Text(
            'This will end the current Inspector prototype session on this device.',
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color:
                  inspectorProfileSecondaryTextColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(
                dialogContext,
              ).pop(false),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(
                dialogContext,
              ).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor:
                    inspectorProfilePrimaryColor,
              ),
              child: const Text('SIGN OUT'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final preferences =
        await SharedPreferences.getInstance();

    await preferences.setBool(
      _loggedInKey,
      false,
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();

    _showMessage(
      'Inspector session signed out.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          inspectorProfileBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Inspector Profile',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color:
                inspectorProfileDarkTextColor,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Role information',
            onPressed: _showRoleInfo,
            icon: const Icon(
              Icons.info_outline_rounded,
              color:
                  inspectorProfileDarkTextColor,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            8,
            16,
            30,
          ),
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 16),
            _buildWorkSummary(),
            const SizedBox(height: 18),
            _buildSectionTitle(
              'Inspector information',
              'Role and organizational access',
            ),
            const SizedBox(height: 10),
            _buildInspectorInformation(),
            const SizedBox(height: 18),
            _buildSectionTitle(
              'Notifications',
              'Choose which operational alerts to receive',
            ),
            const SizedBox(height: 10),
            _buildNotificationCard(),
            const SizedBox(height: 18),
            _buildSectionTitle(
              'Security',
              'Account protection and access information',
            ),
            const SizedBox(height: 10),
            _buildSecurityCard(),
            const SizedBox(height: 18),
            _buildSectionTitle(
              'Account',
              'Manage the current inspector session',
            ),
            const SizedBox(height: 10),
            _buildAccountCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color:
            inspectorProfilePrimaryColor,
        borderRadius:
            BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.14,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: 0.22,
                ),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Government Inspector',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _inspectorId,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        Color(0xFFE1F2F6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: 0.12,
                    ),
                    borderRadius:
                        BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize:
                        MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 13,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'INSPECTOR ACCESS',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight:
                              FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkSummary() {
    return Row(
      children: [
        Expanded(
          child: _summaryTile(
            value: '08',
            label: 'Assigned',
            icon:
                Icons.assignment_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryTile(
            value: '03',
            label: 'High Risk',
            icon:
                Icons.priority_high_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryTile(
            value: '12',
            label: 'Reviewed',
            icon:
                Icons.fact_check_outlined,
          ),
        ),
      ],
    );
  }

  Widget _summaryTile({
    required String value,
    required String label,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(17),
        border: Border.all(
          color:
              inspectorProfileSecondaryTextColor
                  .withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 20,
            color:
                inspectorProfilePrimaryColor,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color:
                  inspectorProfileDarkTextColor,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color:
                  inspectorProfileSecondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color:
                inspectorProfileDarkTextColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 10.5,
            height: 1.35,
            color:
                inspectorProfileSecondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildInspectorInformation() {
    return _card(
      child: Column(
        children: [
          _infoRow(
            icon: Icons.badge_outlined,
            label: 'Inspector ID',
            value: _inspectorId,
          ),
          _infoRow(
            icon: Icons.work_outline_rounded,
            label: 'Role',
            value: 'Government Inspector',
          ),
          _infoRow(
            icon:
                Icons.account_balance_outlined,
            label: 'Department',
            value: 'Legal Metrology',
          ),
          _infoRow(
            icon: Icons.location_city_outlined,
            label: 'Jurisdiction',
            value: 'District Inspection Circle',
          ),
          _infoRow(
            icon: Icons.verified_user_outlined,
            label: 'Access level',
            value: 'Inspector',
            last: true,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard() {
    return _card(
      child: Column(
        children: [
          SwitchListTile.adaptive(
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 1,
            ),
            title: const Text(
              'Inspector notifications',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color:
                    inspectorProfileDarkTextColor,
              ),
            ),
            subtitle: const Text(
              'Enable operational alerts',
              style: TextStyle(
                fontSize: 9.5,
                color:
                    inspectorProfileSecondaryTextColor,
              ),
            ),
            value: _notificationsEnabled,
            activeThumbColor:
                inspectorProfilePrimaryColor,
            onChanged: _setNotifications,
          ),
          const Divider(height: 1),
          SwitchListTile.adaptive(
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 1,
            ),
            title: const Text(
              'Priority case alerts',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color:
                    inspectorProfileDarkTextColor,
              ),
            ),
            subtitle: const Text(
              'High-risk and escalated cases',
              style: TextStyle(
                fontSize: 9.5,
                color:
                    inspectorProfileSecondaryTextColor,
              ),
            ),
            value: _priorityAlertsEnabled,
            activeThumbColor:
                inspectorProfilePrimaryColor,
            onChanged:
                !_notificationsEnabled
                    ? null
                    : (value) {
                        setState(() {
                          _priorityAlertsEnabled =
                              value;
                        });
                      },
          ),
          const Divider(height: 1),
          SwitchListTile.adaptive(
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 1,
            ),
            title: const Text(
              'SLA reminders',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color:
                    inspectorProfileDarkTextColor,
              ),
            ),
            subtitle: const Text(
              'Cases approaching review deadlines',
              style: TextStyle(
                fontSize: 9.5,
                color:
                    inspectorProfileSecondaryTextColor,
              ),
            ),
            value: _slaAlertsEnabled,
            activeThumbColor:
                inspectorProfilePrimaryColor,
            onChanged:
                !_notificationsEnabled
                    ? null
                    : (value) {
                        setState(() {
                          _slaAlertsEnabled =
                              value;
                        });
                      },
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return _card(
      child: Column(
        children: [
          _actionRow(
            icon:
                Icons.security_outlined,
            title: 'Account security',
            subtitle:
                'Review inspector access controls',
            onTap: _showSecurityInfo,
          ),
          const Divider(height: 1),
          _actionRow(
            icon:
                Icons.admin_panel_settings_outlined,
            title: 'Role permissions',
            subtitle:
                'Inspector-level case and evidence access',
            onTap: _showRoleInfo,
          ),
          const Divider(height: 1),
          _actionRow(
            icon:
                Icons.history_rounded,
            title: 'Audit activity',
            subtitle:
                'Case actions are designed to remain traceable',
            onTap: () {
              _showMessage(
                'Inspector audit activity will open here.',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard() {
    return _card(
      child: Column(
        children: [
          _actionRow(
            icon:
                Icons.help_outline_rounded,
            title: 'Inspector help',
            subtitle:
                'Guidance for the inspection workflow',
            onTap: () {
              _showMessage(
                'Inspector help will open here.',
              );
            },
          ),
          const Divider(height: 1),
          _actionRow(
            icon:
                Icons.logout_rounded,
            title: 'Sign out',
            subtitle:
                'End the current Inspector session',
            destructive: true,
            onTap: _showSignOutDialog,
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(19),
        border: Border.all(
          color:
              inspectorProfileSecondaryTextColor
                  .withValues(alpha: 0.08),
        ),
      ),
      child: child,
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    bool last = false,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical: 11,
      ),
      decoration: last
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color:
                      inspectorProfileSecondaryTextColor
                          .withValues(
                    alpha: 0.07,
                  ),
                ),
              ),
            ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color:
                inspectorProfileSecondaryTextColor,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color:
                    inspectorProfileSecondaryTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color:
                    inspectorProfileDarkTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final color = destructive
        ? Colors.red.shade700
        : inspectorProfileDarkTextColor;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: destructive
                    ? Colors.red.withValues(
                        alpha: 0.07,
                      )
                    : inspectorProfilePrimaryColor
                        .withValues(
                        alpha: 0.08,
                      ),
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: destructive
                    ? Colors.red.shade700
                    : inspectorProfilePrimaryColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight.w800,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 9.5,
                      height: 1.35,
                      color:
                          inspectorProfileSecondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color:
                  inspectorProfileSecondaryTextColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _SecurityRow extends StatelessWidget {
  const _SecurityRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color:
                inspectorProfilePrimaryColor
                    .withValues(alpha: 0.09),
            borderRadius:
                BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 20,
            color:
                inspectorProfilePrimaryColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color:
                      inspectorProfileDarkTextColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.4,
                  color:
                      inspectorProfileSecondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}