import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/environment.dart';

class WalletService {
  String get _baseUrl => Environment.apiBaseUrl;
  String? address;
  String? privateKey;
  String currentNetwork = 'sepolia';
  bool isConnected = false;

  Future<bool> connectWallet(String walletAddress, {String? privateKey}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/blockchain/wallet-details/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'address': walletAddress,
          'private_key': privateKey,
          'network': currentNetwork,
        }),
      );

      if (response.statusCode == 200) {
        address = walletAddress;
        this.privateKey = privateKey;
        isConnected = true;
        return true;
      }
      return false;
    } catch (e) {
      print('Error connecting wallet: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> getWalletDetails() async {
    if (!isConnected || address == null) {
      throw Exception('Wallet not connected');
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/blockchain/wallet-details/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'address': address,
          'private_key': privateKey,
          'network': currentNetwork,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      
      final error = json.decode(response.body)['error'] ?? 'Failed to get wallet details';
      throw Exception(error);
    } catch (e) {
      print('Error getting wallet details: $e');
      rethrow;
    }
  }

  Future<void> setNetwork(String network) async {
    currentNetwork = network;
    if (isConnected) {
      await getWalletDetails();
    }
  }

  void disconnect() {
    address = null;
    privateKey = null;
    isConnected = false;
  }
}
