import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../models/order.dart';
import '../ui/app_widgets.dart';
import 'order_receipt_screen.dart';
import '../utils/category_icon.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = auth.user?.displayName?.trim() ?? '';
      }
      if (_phoneController.text.trim().isEmpty) {
        _phoneController.text = auth.user?.phone?.trim() ?? '';
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = Provider.of<CartProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (cart.items.isEmpty) return;
    if (!auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'অনুগ্রহ করে প্রথমে লগইন করুন',
            style: GoogleFonts.notoSansBengali(),
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final order = Order(
        id: '',
        userId: auth.user!.uid,
        userEmail: auth.user!.email,
        userName: _nameController.text.trim(),
        userPhone: _phoneController.text.trim(),
        deliveryLocation: _addressController.text.trim(),
        items: cart.items
            .map(
              (item) => OrderItem(
                productId: item.product.id,
                productNameBn: item.product.nameBn,
                productNameEn: item.product.nameEn,
                unit: item.product.unit,
                unitPrice: item.product.price,
                quantity: item.quantity,
                totalPrice: item.totalPrice,
              ),
            )
            .toList(),
        totalAmount: cart.totalAmount,
        createdAt: DateTime.now(),
        status: 'pending',
      );

      final orderId = await orderProvider.createOrder(order);

      if (!mounted) return;
      cart.clear();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderReceiptScreen(
            order: Order(
              id: orderId,
              userId: order.userId,
              userEmail: order.userEmail,
              userName: order.userName,
              userPhone: order.userPhone,
              deliveryLocation: order.deliveryLocation,
              items: order.items,
              totalAmount: order.totalAmount,
              createdAt: order.createdAt,
              status: order.status,
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'অর্ডার করা যায়নি: $e',
            style: GoogleFonts.notoSansBengali(),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'কার্ট',
          style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w800),
        ),
      ),
      body: cart.items.isEmpty
          ? AppEmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'কার্ট খালি',
              subtitle: 'পণ্য যোগ করুন, তারপর অর্ডার করুন',
            )
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppSectionTitle(title: 'আপনার পণ্য'),
                  const SizedBox(height: 10),
                  ...cart.items.map((item) {
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                categoryIcon(item.product.categoryId),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.nameBn,
                                    style: GoogleFonts.notoSansBengali(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.product.unit} • ${item.product.price.toInt()} টাকা',
                                    style: GoogleFonts.notoSansBengali(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${item.totalPrice.toInt()} টাকা',
                                  style: GoogleFonts.notoSansBengali(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => cart.updateQuantity(
                                        item.product.id,
                                        item.quantity - 1,
                                      ),
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                    ),
                                    Text(
                                      '${item.quantity}',
                                      style: GoogleFonts.notoSansBengali(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => cart.updateQuantity(
                                        item.product.id,
                                        item.quantity + 1,
                                      ),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'মোট',
                            style: GoogleFonts.notoSansBengali(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${cart.totalAmount.toInt()} টাকা',
                            style: GoogleFonts.notoSansBengali(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppSectionTitle(title: 'ডেলিভারি তথ্য'),
                  const SizedBox(height: 10),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'নাম',
                            labelStyle: GoogleFonts.notoSansBengali(),
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'নাম প্রয়োজন'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'ফোন নম্বর',
                            labelStyle: GoogleFonts.notoSansBengali(),
                            prefixIcon: const Icon(Icons.phone_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'ফোন নম্বর প্রয়োজন'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'ঠিকানা',
                            labelStyle: GoogleFonts.notoSansBengali(),
                            prefixIcon: const Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'ঠিকানা প্রয়োজন'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _submitting ? null : _placeOrder,
                            icon: _submitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_outline),
                            label: Text(
                              _submitting
                                  ? 'অর্ডার হচ্ছে…'
                                  : 'অর্ডার কনফার্ম করুন',
                              style: GoogleFonts.notoSansBengali(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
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
}
