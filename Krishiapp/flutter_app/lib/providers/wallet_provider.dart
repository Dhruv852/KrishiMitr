import 'package:flutter/material.dart';
import 'package:krishimitr/models/transaction_history.dart';

class WalletProvider with ChangeNotifier {
  double _balance = 0.0;
  List<TransactionHistory> _history = [];
  bool _isLoading = false;
  String? _error;

  double get balance => _balance;
  List<TransactionHistory> get history => _history;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchWalletData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      // For demo purposes, set mock data
      _balance = 5000.0;
      
      _history = [
        TransactionHistory(
          id: 'tx1',
          amount: 1000.0,
          type: TransactionType.credit,
          description: 'Crop sale - Rice',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
        ),
        TransactionHistory(
          id: 'tx2',
          amount: 500.0,
          type: TransactionType.debit,
          description: 'Purchase - Seeds',
          timestamp: DateTime.now().subtract(const Duration(days: 5)),
        ),
        TransactionHistory(
          id: 'tx3',
          amount: 2000.0,
          type: TransactionType.credit,
          description: 'Government subsidy',
          timestamp: DateTime.now().subtract(const Duration(days: 10)),
        ),
        TransactionHistory(
          id: 'tx4',
          amount: 300.0,
          type: TransactionType.debit,
          description: 'Purchase - Fertilizer',
          timestamp: DateTime.now().subtract(const Duration(days: 15)),
        ),
      ];
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(TransactionHistory transaction) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      // Update balance
      if (transaction.type == TransactionType.credit) {
        _balance += transaction.amount;
      } else {
        _balance -= transaction.amount;
      }
      
      // Add to history
      _history.insert(0, transaction);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

