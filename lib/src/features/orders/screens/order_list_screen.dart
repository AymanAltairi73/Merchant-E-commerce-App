import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import 'qr_scanner_screen.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  // Mock Data
  final List<Order> _orders = [
    Order(
      id: 'ORD-001',
      customerName: 'Alice Johnson',
      totalAmount: 150.00,
      date: DateTime.now().subtract(const Duration(hours: 2)),
      status: OrderStatus.pending,
    ),
    Order(
      id: 'ORD-002',
      customerName: 'Bob Smith',
      totalAmount: 75.50,
      date: DateTime.now().subtract(const Duration(days: 1)),
      status: OrderStatus.confirmed,
    ),
    Order(
      id: 'ORD-003',
      customerName: 'Charlie Brown',
      totalAmount: 200.00,
      date: DateTime.now().subtract(const Duration(days: 2)),
      status: OrderStatus.completed,
    ),
  ];

  void _updateOrderStatus(Order order, OrderStatus newStatus) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm ${newStatus.displayName}'),
        content: Text(
          'Are you sure you want to mark this order as ${newStatus.displayName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                order.status = newStatus;
              });
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Order marked as ${newStatus.displayName}'),
                ),
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _scanQRCode() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerScreen()),
    );

    if (result != null && mounted) {
      // Simulate finding an order by ID from result
      // For demo, we just show a popup saying order confirmed
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Order Scanned'),
          content: Text('Scanned Code: $result\nOrder confirmed successfully!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Okay'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Orders',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _scanQRCode,
            tooltip: 'Scan QR Code',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: order.status.color.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.id,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: order.status.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          order.status.displayName,
                          style: GoogleFonts.poppins(
                            color: order.status.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.customerName,
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                  Text(
                    DateFormat('MMM d, yyyy • h:mm a').format(order.date),
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${order.totalAmount.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      if (order.status == OrderStatus.pending)
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                              onPressed: () => _updateOrderStatus(
                                order,
                                OrderStatus.confirmed,
                              ),
                              tooltip: 'Accept',
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => _updateOrderStatus(
                                order,
                                OrderStatus.cancelled,
                              ),
                              tooltip: 'Reject',
                            ),
                          ],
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
  }
}
