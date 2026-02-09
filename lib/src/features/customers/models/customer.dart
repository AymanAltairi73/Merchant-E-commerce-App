import '../../orders/models/order.dart';

class Customer {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final double totalSpent;
  final List<Order> purchaseHistory;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.totalSpent,
    this.purchaseHistory = const [],
  });
}
