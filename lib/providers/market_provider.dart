import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/company.dart';
import '../models/portfolio_item.dart';

class MarketProvider with ChangeNotifier {
  final List<Company> _companies = [
    Company(name: 'Apple', price: 0),
    Company(name: 'Tesla', price: 0),
    Company(name: 'Amazon', price: 0),
    Company(name: 'Google', price: 0),
    Company(name: 'Microsoft', price: 0),
  ];

  double _balance = 10000.0;
  final List<PortfolioItem> _portfolio = [];
  Timer? _timer;

  MarketProvider() {
    _initializePrices();
    _startMarketUpdates();
  }

  List<Company> get companies => _companies;
  double get balance => _balance;
  List<PortfolioItem> get portfolio => _portfolio;

  void _initializePrices() {
    final random = Random();
    for (var company in _companies) {
      company.price = 100 + random.nextDouble() * 400; // ₹100 – ₹500
      company.lastPrice = company.price;
    }
    notifyListeners();
  }

  void _startMarketUpdates() {
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      final random = Random();
      for (var company in _companies) {
        company.lastPrice = company.price;
        // Increase or decrease by a random value between ₹1 – ₹20
        double change = (random.nextDouble() * 19) + 1;
        if (random.nextBool()) {
          company.price += change;
        } else {
          company.price -= change;
          if (company.price < 1) company.price = 1; // Prevent negative/zero prices
        }
      }
      notifyListeners();
    });
  }

  void buyShares(Company company, int amount) {
    double totalCost = company.price * amount;
    if (_balance >= totalCost) {
      _balance -= totalCost;
      
      int index = _portfolio.indexWhere((item) => item.companyName == company.name);
      if (index != -1) {
        _portfolio[index].shares += amount;
      } else {
        _portfolio.add(PortfolioItem(
          companyName: company.name,
          shares: amount,
          purchasePrice: company.price,
        ));
      }
      notifyListeners();
    }
  }

  void sellShares(Company company, int amount) {
    int index = _portfolio.indexWhere((item) => item.companyName == company.name);
    if (index != -1 && _portfolio[index].shares >= amount) {
      _balance += company.price * amount;
      _portfolio[index].shares -= amount;
      
      if (_portfolio[index].shares == 0) {
        _portfolio.removeAt(index);
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
