import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import 'main_navigation_screen.dart';

class OrderReceiptScreen extends StatelessWidget {
  final Order order;

  const OrderReceiptScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy', 'bn_BD');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B5B95),
        foregroundColor: Colors.white,
        title: Text(
          'Order Receipt',
          style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w600),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6B5B95), Color(0xFF8B7BA8)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Receipt card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFD54F), Color(0xFFFFB74D)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          const Text('📅', style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 8),
                          Text(
                            'তারিখ: ${dateFormat.format(order.createdAt)}',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Items section
                      Text(
                        '• মসলা/গার্নিশ:',
                        style: GoogleFonts.notoSansBengali(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...order.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 16, bottom: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.productNameBn} ${item.unit} ........',
                                  style: GoogleFonts.notoSansBengali(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Text(
                                '${item.totalPrice.toInt()} টাকা',
                                style: GoogleFonts.notoSansBengali(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(color: Colors.black54, thickness: 1),
                      ),
                      // Total
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'মোট:',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${order.totalAmount.toInt()} টাকা',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Decorative diamonds
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '◆',
                      style: TextStyle(color: Color(0xFFD4AF37), fontSize: 20),
                    ),
                    SizedBox(width: 16),
                    Text(
                      '◆',
                      style: TextStyle(color: Color(0xFFD4AF37), fontSize: 24),
                    ),
                    SizedBox(width: 16),
                    Text(
                      '◆',
                      style: TextStyle(color: Color(0xFFD4AF37), fontSize: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                // Purchase button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainNavigationScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B5B95),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🛒', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 12),
                        Text(
                          'Purchase',
                          style: GoogleFonts.notoSansBengali(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Success message
                Text(
                  'Order placed successfully!',
                  style: GoogleFonts.notoSansBengali(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
