import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:krishimitr/models/block.dart';
import 'package:krishimitr/models/transaction.dart';
import 'package:krishimitr/models/crop_recommendation.dart';
import 'package:krishimitr/utils/constants.dart';

class BlockchainProvider with ChangeNotifier {
  Map<String, dynamic>? _blockchainInfo;
  List<Block> _blocks = [];
  List<Transaction> _transactions = [];
  CropRecommendation? _recommendation;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get blockchainInfo => _blockchainInfo;
  List<Block> get blocks => _blocks;
  List<Transaction> get transactions => _transactions;
  CropRecommendation? get recommendation => _recommendation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBlockchainInfo() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/blockchain/info/'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _blockchainInfo = {
          'chainLength': data['chain_length'],
          'isValid': data['is_valid'],
          'latestBlockHash': data['latest_block_hash'],
        };
        _isLoading = false;
        notifyListeners();
      } else {
        throw Exception('Failed to load blockchain info');
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchBlocks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, create mock blocks
      await Future.delayed(const Duration(seconds: 1));
      
      _blocks = List.generate(
        5,
        (index) => Block(
          index: index,
          hash: 'hash_${index}_${DateTime.now().millisecondsSinceEpoch}',
          previousHash: index > 0 ? 'hash_${index - 1}' : '0',
          timestamp: DateTime.now().subtract(Duration(days: index)).toIso8601String(),
          transactionCount: 10 - index,
        ),
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, create mock transactions
      await Future.delayed(const Duration(seconds: 1));
      
      _transactions = List.generate(
        10,
        (index) => Transaction(
          id: 'tx_${index}_${DateTime.now().millisecondsSinceEpoch}',
          blockIndex: index % 5,
          timestamp: DateTime.now().subtract(Duration(hours: index * 2)).toIso8601String(),
          data: {
            'Dist Name': ['Durg', 'Raipur', 'Bilaspur'][index % 3],
            'RICE PRODUCTION (1000 tons)': (100 + index * 5).toString(),
            'WHEAT PRODUCTION (1000 tons)': (50 + index * 3).toString(),
          },
        ),
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCropRecommendation(String district) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/recommend/crop/$district/'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data.containsKey('Error')) {
          throw Exception(data['Error']);
        }
        
        _recommendation = CropRecommendation.fromJson(data);
        
        _isLoading = false;
        notifyListeners();
      } else {
        throw Exception('Failed to load crop recommendation');
      }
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
