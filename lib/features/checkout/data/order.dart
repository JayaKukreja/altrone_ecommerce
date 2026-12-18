class CustomerDetails {
  const CustomerDetails({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.state,
    required this.pinCode,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final String address;
  final String city;
  final String state;
  final String pinCode;

  String get formattedAddress => '$address\n$city, $state $pinCode';
}

class MockOrder {
  const MockOrder({
    required this.orderId,
    required this.customer,
    required this.totalAmount,
  });

  final String orderId;
  final CustomerDetails customer;
  final double totalAmount;

  factory MockOrder.create({
    required CustomerDetails customer,
    required double totalAmount,
  }) {
    final orderId = 'ALT-${DateTime.now().microsecondsSinceEpoch}';
    return MockOrder(
      orderId: orderId,
      customer: customer,
      totalAmount: totalAmount,
    );
  }
}
