import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'forgot_password_screen.dart';
import 'otp_verification_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      if (_isLogin) {
        await auth.login(email: email, password: password);
        return;
      }

      await auth.register(
        email: email,
        password: password,
        displayName: _nameController.text.trim(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EmailVerificationScreen(
            email: email,
            passwordForAutoLogin: password,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString(), style: GoogleFonts.notoSansBengali()),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SizedBox(height: 16),
                    _BrandHeader(),
                    const SizedBox(height: 20),
                    Card(
                      elevation: 0,
                      color: theme.colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: theme.colorScheme.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(value: true, label: Text('লগইন')),
                                  ButtonSegment(value: false, label: Text('রেজিস্টার')),
                                ],
                                selected: {_isLogin},
                                onSelectionChanged: auth.isLoading
                                    ? null
                                    : (value) {
                                        setState(() => _isLogin = value.first);
                                      },
                              ),
                              const SizedBox(height: 16),
                              if (!_isLogin) ...[
                                TextFormField(
                                  controller: _nameController,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: 'নাম',
                                    labelStyle: GoogleFonts.notoSansBengali(),
                                    prefixIcon: const Icon(Icons.person_outline),
                                  ),
                                  validator: (v) {
                                    if (_isLogin) return null;
                                    if (v == null || v.trim().isEmpty) return 'নাম প্রয়োজন';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: 'ফোন (optional)',
                                    labelStyle: GoogleFonts.notoSansBengali(),
                                    prefixIcon: const Icon(Icons.phone_outlined),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                decoration: InputDecoration(
                                  labelText: 'ইমেইল',
                                  labelStyle: GoogleFonts.notoSansBengali(),
                                  prefixIcon: const Icon(Icons.email_outlined),
                                ),
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  if (v.isEmpty) return 'ইমেইল প্রয়োজন';
                                  if (!v.contains('@')) return 'সঠিক ইমেইল দিন';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: _isLogin
                                    ? const [AutofillHints.password]
                                    : const [AutofillHints.newPassword],
                                decoration: InputDecoration(
                                  labelText: 'পাসওয়ার্ড',
                                  labelStyle: GoogleFonts.notoSansBengali(),
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  final v = value ?? '';
                                  if (v.isEmpty) return 'পাসওয়ার্ড প্রয়োজন';
                                  if (v.length < 6) {
                                    return 'কমপক্ষে ৬ অক্ষর দিন';
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              const SizedBox(height: 8),
                              if (_isLogin)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: auth.isLoading
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => ForgotPasswordScreen(
                                                  initialEmail: _emailController.text.trim().isEmpty
                                                      ? null
                                                      : _emailController.text.trim(),
                                                ),
                                              ),
                                            );
                                          },
                                    child: Text(
                                      'পাসওয়ার্ড ভুলে গেছেন?',
                                      style: GoogleFonts.notoSansBengali(),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: auth.isLoading ? null : _submit,
                                child: auth.isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Text(
                                        _isLogin ? 'লগইন' : 'রেজিস্টার করুন',
                                        style: GoogleFonts.notoSansBengali(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'ভেরিফিকেশন কোড না পেলে স্প্যাম ফোল্ডার চেক করুন।',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.notoSansBengali(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(Icons.emoji_objects_rounded, color: theme.colorScheme.onPrimaryContainer, size: 34),
        ),
        const SizedBox(height: 12),
        Text(
          'Aladin',
          style: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'আপনার প্রতিদিনের বাজার, এখন আরও সহজ',
          textAlign: TextAlign.center,
          style: GoogleFonts.notoSansBengali(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
