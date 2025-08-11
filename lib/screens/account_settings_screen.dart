import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../widgets/about_us_footer.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  bool _emailNotifications = true;
  bool _smsNotifications = true;
  bool _twoFactorAuth = false;
  bool _biometricLogin = true;
  // Inline loading state for settings actions
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadInitial2FAStatus();
  }

  Future<void> _loadInitial2FAStatus() async {
    final status = await ApiService.getTwoFactorStatus();
    if (!mounted) return;
    if (status['success'] == true) {
      // Try to infer enabled flag if API includes it; fallback to current state
      final data = status['data'];
      final enabled = (data is Map && (data['enabled'] == true || data['twofactor'] == 1));
      setState(() => _twoFactorAuth = enabled);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const LogoWidget(),
        backgroundColor: const Color(0xFF14233D),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
          ),
        ],
      ),
      endDrawer: const MainDrawer(),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HeaderImageTitle(title: 'Account Settings'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: _QuickMenu(onSelect: (action) async {
                    switch (action) {
                      case 'profile':
                        Navigator.pushNamed(context, '/profile-settings');
                        break;
                      case 'transactions':
                        Navigator.pushNamed(context, '/transfer-history');
                        break;
                      case '2fa':
                        await showDialog<bool>(
                          context: context,
                          builder: (_) => const _TwoFactorSetupDialog(),
                        );
                        break;
                      case 'password':
                        final result = await showDialog<Map<String, String>>(
                          context: context,
                          builder: (_) => _ChangePasswordDialog(),
                        );
                        if (result != null) {
                          setState(() => _saving = true);
                          final res = await ApiService.changePassword(
                            currentPassword: result['current']!,
                            newPassword: result['new']!,
                            confirmPassword: result['confirm']!,
                          );
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res['message'] ?? (res['success'] == true ? 'Password updated' : 'Failed to update password')),
                              backgroundColor: res['success'] == true ? Colors.green : Colors.red,
                            ),
                          );
                          setState(() => _saving = false);
                        }
                        break;
                      case 'support':
                        Navigator.pushNamed(context, '/contact');
                        break;
                    }
                  }),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // Security Settings
                  _SettingsSection(
                    title: 'Security',
                    children: [
                      _SettingsTile(
                        title: 'Two-Factor Authentication',
                        subtitle: 'Add an extra layer of security',
                        trailing: Switch(
                          value: _twoFactorAuth,
                          onChanged: (value) async {
                            setState(() => _saving = true);
                            if (value) {
                              // Start enable flow with a dedicated modal
                              final res = await showDialog<bool>(
                                context: context,
                                builder: (context) => const _TwoFactorSetupDialog(),
                              );
                              if (!mounted) return;
                              if (res == true) setState(() => _twoFactorAuth = true);
                            } else {
                              // Disable flow requires code; show simple dialog to collect code
                              final code = await _promptCode(context, 'Disable Two-Factor', 'Enter 2FA code to disable');
                              if (code != null && code.isNotEmpty) {
                                final res = await ApiService.disableTwoFactor(code: code);
                                if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(res['message'] ?? (res['success'] == true ? '2FA disabled' : 'Failed to disable 2FA'))),
                            );
                                setState(() => _twoFactorAuth = res['success'] == true ? false : _twoFactorAuth);
                              }
                            }
                            if (mounted) setState(() => _saving = false);
                          },
                        ),
                      ),
                      _SettingsTile(
                        title: 'Biometric Login',
                        subtitle: 'Use fingerprint or face recognition',
                        trailing: Switch(
                          value: _biometricLogin,
                          onChanged: (value) {
                            setState(() {
                              _biometricLogin = value;
                            });
                          },
                        ),
                      ),
                      _SettingsTile(
                        title: 'Change Password',
                        subtitle: 'Update your account password',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () async {
                          final result = await showDialog<Map<String, String>>(
                            context: context,
                            builder: (context) => _ChangePasswordDialog(),
                          );
                          if (result != null) {
                            setState(() => _saving = true);
                            final res = await ApiService.changePassword(
                              currentPassword: result['current']!,
                              newPassword: result['new']!,
                              confirmPassword: result['confirm']!,
                            );
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(res['message'] ?? (res['success'] == true ? 'Password updated' : 'Failed to update password')),
                                backgroundColor: res['success'] == true ? Colors.green : Colors.red,
                              ),
                            );
                            setState(() => _saving = false);
                          }
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Notification Settings
                  _SettingsSection(
                    title: 'Notifications',
                    children: [
                      _SettingsTile(
                        title: 'Email Notifications',
                        subtitle: 'Receive updates via email',
                        trailing: Switch(
                          value: _emailNotifications,
                          onChanged: (value) {
                            setState(() {
                              _emailNotifications = value;
                            });
                          },
                        ),
                      ),
                      _SettingsTile(
                        title: 'SMS Notifications',
                        subtitle: 'Receive updates via SMS',
                        trailing: Switch(
                          value: _smsNotifications,
                          onChanged: (value) {
                            setState(() {
                              _smsNotifications = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Account Actions
                  _SettingsSection(
                    title: 'Account Actions',
                    children: [
                      _SettingsTile(
                        title: 'Transaction History',
                        subtitle: 'View all your transactions',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => Navigator.pushNamed(context, '/transfer-history'),
                      ),
                      _SettingsTile(
                        title: 'Profile Settings',
                        subtitle: 'Update your personal information',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => Navigator.pushNamed(context, '/profile-settings'),
                      ),
                      _SettingsTile(
                        title: 'Help & Support',
                        subtitle: 'Get help with your account',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => Navigator.pushNamed(context, '/faq'),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Danger Zone
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Danger Zone',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 15),
                        OutlinedButton(
                           onPressed: () async {
                             final password = await _promptPassword(context);
                             if (password != null && password.isNotEmpty) {
                               final res = await ApiService.deleteAccount(password: password);
                               if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                 SnackBar(
                                   content: Text(res['message'] ?? (res['success'] == true ? 'Account deletion requested' : 'Failed to delete account')),
                                   backgroundColor: res['success'] == true ? Colors.orange : Colors.red,
                                 ),
                               );
                               if (res['success'] == true) {
                                 await AuthService.logout();
                                 if (mounted) {
                                   Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                                 }
                               }
                             }
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: const Text('Close Account', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ),
                    ],
                  ),
                ),
                const AboutUsFooter(),
              ],
            ),
          ),
          if (_saving)
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: LinearProgressIndicator(minHeight: 3),
            ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF14233D),
          ),
        ),
        const SizedBox(height: 15),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF14233D),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.grey,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _saving = false;
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PasswordField(
              controller: _currentCtrl,
              label: 'Current Password',
              visible: _showCurrent,
              onToggle: () => setState(() => _showCurrent = !_showCurrent),
            ),
            const SizedBox(height: 12),
            _PasswordField(
              controller: _newCtrl,
              label: 'New Password',
              visible: _showNew,
              onToggle: () => setState(() => _showNew = !_showNew),
            ),
            const SizedBox(height: 12),
            _PasswordField(
              controller: _confirmCtrl,
              label: 'Confirm New Password',
              visible: _showConfirm,
              onToggle: () => setState(() => _showConfirm = !_showConfirm),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _saving
              ? null
              : () {
                  if (_newCtrl.text.isEmpty || _confirmCtrl.text.isEmpty || _currentCtrl.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All fields are required')));
                    return;
                  }
                  if (_newCtrl.text != _confirmCtrl.text) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New passwords do not match')));
                    return;
                  }
                  Navigator.pop<Map<String, String>>(context, {
                    'current': _currentCtrl.text,
                    'new': _newCtrl.text,
                    'confirm': _confirmCtrl.text,
                  });
                },
          child: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Update'),
        ),
      ],
    );
  }
}

Future<String?> _promptCode(BuildContext context, String title, String label) async {
  final ctrl = TextEditingController();
  final res = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(controller: ctrl, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder())),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Submit')),
      ],
    ),
  );
  return res;
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool visible;
  final VoidCallback onToggle;

  const _PasswordField({
    required this.controller,
    required this.label,
    required this.visible,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: !visible,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
          onPressed: onToggle,
        ),
      ),
    );
  }
}

class _TwoFactorSetupDialog extends StatefulWidget {
  const _TwoFactorSetupDialog();
  @override
  State<_TwoFactorSetupDialog> createState() => _TwoFactorSetupDialogState();
}

class _TwoFactorSetupDialogState extends State<_TwoFactorSetupDialog> {
  String? _secret;
  String? _qrUrl;
  final _codeCtrl = TextEditingController();
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final status = await ApiService.getTwoFactorStatus();
    if (!mounted) return;
    if (status['success'] == true) {
      final data = status['data'] as Map?;
      setState(() {
        _secret = data?['secret']?.toString() ?? data?['key']?.toString();
        _qrUrl = data?['qrCodeUrl']?.toString() ?? data?['qr']?.toString();
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(status['message'] ?? 'Failed to fetch 2FA info')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enable Two-Factor Authentication'),
      content: SizedBox(
        width: 460,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_qrUrl != null)
                    Center(
                      child: Image.network(_qrUrl!, width: 180, height: 180, errorBuilder: (_, __, ___) => const SizedBox()),
                    ),
                  const SizedBox(height: 10),
                  if (_secret != null)
                    SelectableText('Secret: $_secret', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  const Text('Enter the 6-digit code from your authenticator app to complete enabling 2FA.'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Authenticator Code', border: OutlineInputBorder()),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _submitting
              ? null
              : () async {
                  setState(() => _submitting = true);
                  final res = await ApiService.enableTwoFactor(key: _secret ?? '', code: _codeCtrl.text.trim());
                  if (!mounted) return;
                  setState(() => _submitting = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message'] ?? (res['success'] == true ? 'Two-factor enabled' : 'Failed to enable 2FA'))),
                  );
                  if (res['success'] == true) {
                    Navigator.pop(context, true);
                  }
                },
          child: _submitting
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Enable'),
        ),
      ],
    );
  }
}

Future<String?> _promptPassword(BuildContext context) async {
  final ctrl = TextEditingController();
  final res = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirm Account Deletion'),
      content: TextField(
        controller: ctrl,
        obscureText: true,
        decoration: const InputDecoration(labelText: 'Enter your current password', border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Confirm')), 
      ],
    ),
  );
  return res;
}

class _QuickMenu extends StatelessWidget {
  final void Function(String action) onSelect;
  const _QuickMenu({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    if (isMobile) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.menu),
              label: const Text('Account Menu'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF14233D)),
              onPressed: () => _openBottomSheet(context),
            ),
          ),
        ],
      );
    }

    return Align(
      alignment: Alignment.centerRight,
      child: PopupMenuButton<String>(
        onSelected: onSelect,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'profile', child: _MenuItem(icon: Icons.person, text: 'Profile Settings')),
          PopupMenuItem(value: 'transactions', child: _MenuItem(icon: Icons.receipt_long, text: 'Transactions')),
          PopupMenuItem(value: '2fa', child: _MenuItem(icon: Icons.shield, text: '2FA Security')),
          PopupMenuItem(value: 'password', child: _MenuItem(icon: Icons.lock, text: 'Change Password')),
          PopupMenuItem(value: 'support', child: _MenuItem(icon: Icons.support_agent, text: 'Support')), 
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.menu, color: Color(0xFF14233D)),
              SizedBox(width: 8),
              Text('Quick Actions', style: TextStyle(color: Color(0xFF14233D), fontWeight: FontWeight.w600)),
              SizedBox(width: 4),
              Icon(Icons.arrow_drop_down, color: Color(0xFF14233D)),
            ],
          ),
        ),
      ),
    );
  }

  void _openBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 8),
            ListTile(leading: const Icon(Icons.person), title: const Text('Profile Settings'), onTap: () { Navigator.pop(context); onSelect('profile'); }),
            ListTile(leading: const Icon(Icons.receipt_long), title: const Text('Transactions'), onTap: () { Navigator.pop(context); onSelect('transactions'); }),
            ListTile(leading: const Icon(Icons.shield), title: const Text('2FA Security'), onTap: () { Navigator.pop(context); onSelect('2fa'); }),
            ListTile(leading: const Icon(Icons.lock), title: const Text('Change Password'), onTap: () { Navigator.pop(context); onSelect('password'); }),
            ListTile(leading: const Icon(Icons.support_agent), title: const Text('Support'), onTap: () { Navigator.pop(context); onSelect('support'); }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon; final String text;
  const _MenuItem({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black87),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }
}