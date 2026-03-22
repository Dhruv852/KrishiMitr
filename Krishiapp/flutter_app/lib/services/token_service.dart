import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/environment.dart';

class TokenService {
  String get _baseUrl => Environment.apiBaseUrl;

  Future<Map<String, dynamic>> getTokenDetails(String walletAddress, String tokenAddress, String network) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/blockchain/token-details/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'address': walletAddress,
          'token_address': tokenAddress,
          'network': network,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      
      final error = json.decode(response.body)['error'] ?? 'Failed to get token details';
      throw Exception(error);
    } catch (e) {
      print('Error getting token details: $e');
      rethrow;
    }
  }

  Future<String> transferTokens(
    String fromAddress,
    String toAddress,
    String tokenAddress,
    double amount,
    String privateKey,
    String network,
  ) async {
    try {
      print('TokenService - Making transfer request with:');
      print('From: $fromAddress');
      print('To: $toAddress');
      print('Token: $tokenAddress');
      print('Amount: $amount');
      print('Network: $network');

      final response = await http.post(
        Uri.parse('$_baseUrl/blockchain/token-transfer/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'from_address': fromAddress,
          'to_address': toAddress,
          'token_address': tokenAddress,
          'amount': amount,
          'private_key': privateKey,
          'network': network,
        }),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['transaction_hash'];
      }
      
      final error = json.decode(response.body)['error'] ?? 'Failed to transfer tokens';
      throw Exception(error);
    } catch (e) {
      print('Detailed error in TokenService.transferTokens: $e');
      rethrow;
    }
  }
}
