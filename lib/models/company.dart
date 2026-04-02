class Company {
  final String name;
  double price;
  double lastPrice;

  Company({
    required this.name,
    required this.price,
  }) : lastPrice = price;

  double get change => price - lastPrice;
  double get percentChange => (change / lastPrice) * 100;
}
