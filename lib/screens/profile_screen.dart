import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import 'admin_user_management.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'প্রোফাইল',
          style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Tile(
              icon: Icons.edit_outlined,
              title: 'Edit Profile',
              subtitle: 'Update name and phone',
              onTap: () async {
                final nameController = TextEditingController(
                  text: user?.displayName ?? '',
                );
                final phoneController = TextEditingController(
                  text: user?.phone ?? '',
                );
                final formKey = GlobalKey<FormState>();

                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(
                      'Edit Profile',
                      style: GoogleFonts.notoSansBengali(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    content: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            controller: nameController,
                            decoration: const InputDecoration(
                              labelText: 'Name',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Name is required'
                                : null,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: phoneController,
                            decoration: const InputDecoration(
                              labelText: 'Phone (11 digits, starts with 01)',
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return null; // optional
                              final p = v.trim();
                              final ok = RegExp(r'^01\d{9}$').hasMatch(p);
                              return ok
                                  ? null
                                  : 'Phone must be 11 digits and start with 01';
                            },
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.notoSansBengali(),
                        ),
                      ),
                      FilledButton(
                        onPressed: () async {
                          final ok = formKey.currentState?.validate() ?? false;
                          if (!ok) return;
                          Navigator.pop(context, true);
                        },
                        child: Text(
                          'Save',
                          style: GoogleFonts.notoSansBengali(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  try {
                    await Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    ).updateProfile(
                      displayName: nameController.text.trim(),
                      phone: phoneController.text.trim().isEmpty
                          ? null
                          : phoneController.text.trim(),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Profile updated',
                            style: GoogleFonts.notoSansBengali(),
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Update failed: $e',
                            style: GoogleFonts.notoSansBengali(),
                          ),
                        ),
                      );
                  }
                }
              },
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.person_outline, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (user?.displayName?.trim().isNotEmpty ?? false)
                                ? user!.displayName!
                                : 'Aladin User',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? '',
                            style: GoogleFonts.inter(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (auth.isAdmin)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'ADMIN',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  if (auth.isAdmin) ...[
                    _Tile(
                      icon: Icons.info_outline,
                      title: 'অ্যাপ সম্পর্কে',
                      subtitle: 'Version 1.0.0',
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(
                              'Aladin Grocery',
                              style: GoogleFonts.notoSansBengali(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            content: Text(
                              'Version 1.0.0\n\nAladin হলো একটি গ্রোসারি অর্ডারিং অ্যাপ—দৈনন্দিন বাজার এখন আরও সহজ।',
                              style: GoogleFonts.notoSansBengali(),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'OK',
                                  style: GoogleFonts.notoSansBengali(),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _Tile(
                      icon: Icons.supervised_user_circle_outlined,
                      title: 'User Management',
                      subtitle: 'Admin tools',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminUserManagementScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _Tile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'প্রাইভেসি',
                      subtitle: 'আপনার ডাটা নিরাপদ রাখি',
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(
                              'প্রাইভেসি',
                              style: GoogleFonts.notoSansBengali(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            content: Text(
                              'আমরা প্রয়োজনীয় তথ্য (ইমেইল/অর্ডার) শুধুমাত্র সার্ভিসের জন্য ব্যবহার করি।',
                              style: GoogleFonts.notoSansBengali(),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'ঠিক আছে',
                                  style: GoogleFonts.notoSansBengali(),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                  ],
                  _Tile(
                    icon: Icons.logout,
                    title: 'লগআউট',
                    subtitle: 'অ্যাকাউন্ট থেকে বের হন',
                    iconColor: Colors.red,
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(
                            'লগআউট',
                            style: GoogleFonts.notoSansBengali(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          content: Text(
                            'আপনি কি নিশ্চিত?',
                            style: GoogleFonts.notoSansBengali(),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(
                                'না',
                                style: GoogleFonts.notoSansBengali(),
                              ),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(
                                'হ্যাঁ',
                                style: GoogleFonts.notoSansBengali(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        await auth.signOut();
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: Text(
                  'Support',
                  style: GoogleFonts.notoSansBengali(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                subtitle: Text(
                  'WhatsApp',
                  style: GoogleFonts.inter(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final uri = Uri.parse('https://wa.me/+8801877566521');
                  final ok = await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Could not open WhatsApp',
                          style: GoogleFonts.notoSansBengali(),
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;

  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: iconColor ?? theme.colorScheme.primary),
      title: Text(
        title,
        style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w800),
      ),
      subtitle: Text(subtitle, style: GoogleFonts.notoSansBengali()),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
