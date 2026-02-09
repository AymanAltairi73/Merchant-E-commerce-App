import 'package:flutter/material.dart';

enum OrderStatus { pending, confirmed, completed, cancelled }

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.blue;
      case OrderStatus.completed:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }
}

class Order {
  final String id;
  final String customerName;
  final double totalAmount;
  final DateTime date;
  OrderStatus status;

  Order({
    required this.id,
    required this.customerName,
    required this.totalAmount,
    required this.date,
    this.status = OrderStatus.pending,
  });
}
