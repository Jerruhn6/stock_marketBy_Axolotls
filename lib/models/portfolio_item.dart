class PortfolioItem {
  final String companyName;
  int shares;
  double purchasePrice;

  PortfolioItem({
    required this.companyName,
    required this.shares,
    required this.purchasePrice,
  });

  double getTotalValue(double currentPrice) => shares * currentPrice;
}
