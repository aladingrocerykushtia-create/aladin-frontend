import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;
  final String? passwordForAutoLogin;

  const EmailVerificationScreen({
    super.key,
    required this.email,
    this.passwordForAutoLogin,
  });

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isVerifying = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.verifyEmail(email: widget.email.trim(), code: _codeController.text.trim());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ইমেইল যাচাই সফল!', style: GoogleFonts.notoSansBengali()),
          backgroundColor: Colors.green,
        ),
      );

      // Auto-login for smoother UX
      final password = widget.passwordForAutoLogin;
      if (password != null && password.isNotEmpty) {
        await auth.login(email: widget.email.trim(), password: password);
      }

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString(), style: GoogleFonts.notoSansBengali()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _isResending = true);
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.resendVerificationCode(widget.email.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('নতুন কোড পাঠানো হয়েছে', style: GoogleFonts.notoSansBengali()),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString(), style: GoogleFonts.notoSansBengali()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ইমেইল যাচাই', style: GoogleFonts.notoSansBengali()),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Text(
                  'আপনার ইমেইলে পাঠানো ৬ ডিজিট কোডটি দিন',
                  style: GoogleFonts.notoSansBengali(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(widget.email, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: 'ভেরিফিকেশন কোড',
                    labelStyle: GoogleFonts.notoSansBengali(),
                    prefixIcon: const Icon(Icons.verified_outlined),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'কোড প্রয়োজন';
                    if (v.length != 6) return '৬ ডিজিট কোড দিন';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _isVerifying ? null : _verify,
                  child: _isVerifying
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text('যাচাই করুন', style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _isResending ? null : _resend,
                  child: _isResending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text('কোড পাননি? আবার পাঠান', style: GoogleFonts.notoSansBengali()),
                ),
                const SizedBox(height: 6),
                Text(
                  'কোড না পেলে স্প্যাম ফোল্ডার চেক করুন।',
                  style: GoogleFonts.notoSansBengali(color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

