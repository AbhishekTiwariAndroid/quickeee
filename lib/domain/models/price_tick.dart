class PriceTick {
  final double price;
  final int inventory;
  final DateTime timestamp;

  const PriceTick({
    required this.price,
    required this.inventory,
    required this.timestamp,
  });
}
