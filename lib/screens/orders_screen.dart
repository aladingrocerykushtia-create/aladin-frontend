import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../ui/app_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(force: false);
  }

  Future<void> _load({required bool force}) async {
    final provider = Provider.of<OrderProvider>(context, listen: false);
    setState(() {
      _isLoading = force ? true : !provider.hasLoaded;
      _error = null;
    });

    try {
      await provider.fetchOrders(force: force);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a', 'bn_BD');
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('অর্ডার', style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => _load(force: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? AppErrorView(
                  title: 'অর্ডার লোড করা যায়নি',
                  details: _error,
                  onRetry: () => _load(force: true),
                )
              : Consumer<OrderProvider>(
                  builder: (context, orderProvider, _) {
                    final orders = orderProvider.orders;
                    if (orders.isEmpty) {
                      return AppEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'কোনো অর্ডার নেই',
                        subtitle: 'আপনার অর্ডার এখানে দেখা যাবে',
                        action: FilledButton(
                          onPressed: () => _load(force: true),
                          child: Text('Reload', style: GoogleFonts.notoSansBengali()),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => _load(force: true),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Order #${order.id.length > 8 ? order.id.substring(0, 8) : order.id}',
                                          style: GoogleFonts.inter(fontWeight: FontWeight.w900),
                                        ),
                                      ),
                                      _StatusPill(status: order.status),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(Icons.calendar_today_outlined, size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        dateFormat.format(order.createdAt),
                                        style: GoogleFonts.inter(
                                          color: theme.colorScheme.onSurfaceVariant,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_outlined, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          order.deliveryLocation,
                                          style: GoogleFonts.notoSansBengali(
                                            color: theme.colorScheme.onSurfaceVariant,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  if (!auth.isAdmin &&
                                      (order.status == 'pending' || order.status == 'confirmed')) ...[
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () async {
                                          final confirmed = await showDialog<bool>(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              title: Text(
                                                'Cancel order?',
                                                style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w900),
                                              ),
                                              content: Text(
                                                'আপনি কি এই অর্ডারটি বাতিল করতে চান?',
                                                style: GoogleFonts.notoSansBengali(),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context, false),
                                                  child: Text('না', style: GoogleFonts.notoSansBengali()),
                                                ),
                                                FilledButton(
                                                  onPressed: () => Navigator.pop(context, true),
                                                  child: Text(
                                                    'Cancel',
                                                    style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w800),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirmed == true && context.mounted) {
                                            try {
                                              await Provider.of<OrderProvider>(context, listen: false)
                                                  .updateOrderStatus(order.id, 'cancelled');
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text('Order cancelled', style: GoogleFonts.notoSansBengali()),
                                                  ),
                                                );
                                              }
                                            } catch (e) {
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Error: $e')),
                                                );
                                              }
                                            }
                                          }
                                        },
                                        icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                                        label: Text(
                                          'Cancel',
                                          style: GoogleFonts.notoSansBengali(
                                            fontWeight: FontWeight.w900,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('মোট', style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w800)),
                                      Text(
                                        '${order.totalAmount.toInt()} টাকা',
                                        style: GoogleFonts.notoSansBengali(
                                          fontWeight: FontWeight.w900,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  Color _color(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'received':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(999)),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white),
      ),
    );
  }
}

