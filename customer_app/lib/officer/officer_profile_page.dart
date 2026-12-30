import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OfficerProfilePage extends StatefulWidget {
  const OfficerProfilePage({
    super.key,
  });

  @override
  State<OfficerProfilePage> createState() =>
      _OfficerProfilePageState();
}

class _OfficerProfilePageState
    extends State<OfficerProfilePage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  String _officerId = 'OFF-1001';
  String _officerEmail =
      'officer@metrify.demo';

  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadOfficerDetails();
  }

  Future<void> _loadOfficerDetails() async {
    final preferences =
        await SharedPreferences.getInstance();

    if (!mounted) {
      return;
    }

    setState(() {
      _officerId =
          preferences.getString(
                'metrify_officer_id',
              ) ??
              'OFF-1001';

      _officerEmail =
          preferences.getString(
                'metrify_officer_email',
              ) ??
              'officer@metrify.demo';
    });
  }

  Future<void> _toggleNotifications(
    bool value,
  ) async {
    final preferences =
        await SharedPreferences.getInstance();

    await preferences.setBool(
      'metrify_officer_notifications',
      value,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _notificationsEnabled = value;
    });
  }

  Future<void> _signOut() async {
    final shouldSignOut =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Sign out?',
          ),
          content: const Text(
            'You will need to sign in again to access the supervisory officer dashboard.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(false);
              },
              child: const Text(
                'CANCEL',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(true);
              },
              child: const Text(
                'SIGN OUT',
              ),
            ),
          ],
        );
      },
    );

    if (shouldSignOut != true) {
      return;
    }

    final preferences =
        await SharedPreferences.getInstance();

    await preferences.setBool(
      'metrify_officer_logged_in',
      false,
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  void _showInfo(
    String title,
    String message,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'CLOSE',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkTextColor,
        elevation: 0,
        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Officer Profile',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Account and supervisory settings',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            6,
            16,
            28,
          ),
          children: [
            _buildIdentityCard(),
            const SizedBox(height: 14),
            _buildSectionTitle(
              'ACCOUNT',
            ),
            const SizedBox(height: 7),
            _buildAccountCard(),
            const SizedBox(height: 14),
            _buildSectionTitle(
              'PREFERENCES',
            ),
            const SizedBox(height: 7),
            _buildPreferencesCard(),
            const SizedBox(height: 14),
            _buildSectionTitle(
              'SECURITY & ACCESS',
            ),
            const SizedBox(height: 7),
            _buildSecurityCard(),
            const SizedBox(height: 14),
            _buildSectionTitle(
              'SYSTEM',
            ),
            const SizedBox(height: 7),
            _buildSystemCard(),
            const SizedBox(height: 20),
            _buildSignOutButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentityCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.14,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons
                  .admin_panel_settings_outlined,
              size: 31,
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
                  'Supervisory Officer',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _officerEmail,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withValues(
                      alpha: 0.12,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      999,
                    ),
                  ),
                  child: Text(
                    'OFFICER ID  $_officerId',
                    style: const TextStyle(
                      fontSize: 6.5,
                      fontWeight:
                          FontWeight.w900,
                      color: Colors.white,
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

  Widget _buildSectionTitle(
    String title,
  ) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.7,
        color: darkTextColor,
      ),
    );
  }

  Widget _buildAccountCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _profileRow(
            icon: Icons.badge_outlined,
            title: 'Role',
            value: 'Supervisory Officer',
          ),
          _divider(),
          _profileRow(
            icon: Icons
                .alternate_email_outlined,
            title: 'Email',
            value: _officerEmail,
          ),
          _divider(),
          _profileRow(
            icon: Icons.perm_identity_outlined,
            title: 'Officer ID',
            value: _officerId,
          ),
          _divider(),
          _profileRow(
            icon: Icons.account_balance_outlined,
            title: 'Department',
            value:
                'Legal Metrology Supervision',
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: _notificationsEnabled,
            onChanged:
                _toggleNotifications,
            activeThumbColor:
                primaryColor,
            title: const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
            ),
            subtitle: const Text(
              'Receive case, escalation and review alerts',
              style: TextStyle(
                fontSize: 8,
                color: secondaryTextColor,
              ),
            ),
            secondary: const Icon(
              Icons
                  .notifications_outlined,
              color: primaryColor,
            ),
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 3,
            ),
          ),
          _divider(),
          ListTile(
            leading: const Icon(
              Icons.language_outlined,
              color: primaryColor,
            ),
            title: const Text(
              'Language',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
            ),
            subtitle: const Text(
              'English',
              style: TextStyle(
                fontSize: 8,
                color: secondaryTextColor,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: secondaryTextColor,
            ),
            onTap: () {
              _showInfo(
                'Language',
                'English is currently selected for the officer interface.',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(
              Icons.lock_outline_rounded,
              color: primaryColor,
            ),
            title: const Text(
              'Authentication',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
            ),
            subtitle: const Text(
              'Authenticated officer session',
              style: TextStyle(
                fontSize: 8,
                color: secondaryTextColor,
              ),
            ),
            trailing: _statusBadge(
              'ACTIVE',
              Colors.green,
            ),
          ),
          _divider(),
          ListTile(
            leading: const Icon(
              Icons.security_outlined,
              color: primaryColor,
            ),
            title: const Text(
              'Role-based access',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
            ),
            subtitle: const Text(
              'Supervisory officer permissions',
              style: TextStyle(
                fontSize: 8,
                color: secondaryTextColor,
              ),
            ),
            trailing: _statusBadge(
              'ENABLED',
              primaryColor,
            ),
          ),
          _divider(),
          ListTile(
            leading: const Icon(
              Icons.history_outlined,
              color: primaryColor,
            ),
            title: const Text(
              'Audit trail',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
            ),
            subtitle: const Text(
              'Supervisory actions are recorded',
              style: TextStyle(
                fontSize: 8,
                color: secondaryTextColor,
              ),
            ),
            trailing: _statusBadge(
              'ON',
              Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _systemRow(
            icon: Icons.cloud_done_outlined,
            title: 'Metrify services',
            value: 'Operational',
            valueColor: Colors.green,
          ),
          const SizedBox(height: 11),
          _systemRow(
            icon: Icons.sync_outlined,
            title: 'Case synchronization',
            value: 'Active',
            valueColor: primaryColor,
          ),
          const SizedBox(height: 11),
          _systemRow(
            icon: Icons.verified_user_outlined,
            title: 'Security layer',
            value: 'Protected',
            valueColor: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _systemRow({
    required IconData icon,
    required String title,
    required String value,
    required Color valueColor,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: primaryColor,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: darkTextColor,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _profileRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: primaryColor,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: secondaryTextColor,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: darkTextColor,
        ),
      ),
      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 2,
      ),
    );
  }

  Widget _statusBadge(
    String text,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
            BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 6.5,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildSignOutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _signOut,
        icon: const Icon(
          Icons.logout_rounded,
          size: 18,
        ),
        label: const Text(
          'SIGN OUT',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: BorderSide(
            color: Colors.red.withValues(
              alpha: 0.35,
            ),
          ),
          padding:
              const EdgeInsets.symmetric(
            vertical: 14,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: secondaryTextColor.withValues(
        alpha: 0.08,
      ),
    );
  }
}