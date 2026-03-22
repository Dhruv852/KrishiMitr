import 'package:flutter/material.dart';
import '../services/token_service.dart';
import '../services/wallet_service.dart';

class TokenScreen extends StatefulWidget {
  final WalletService walletService;
  
  const TokenScreen({
    Key? key,
    required this.walletService,
  }) : super(key: key);

  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

class _TokenScreenState extends State<TokenScreen> {
  final TokenService _tokenService = TokenService();
  final _tokenAddressController = TextEditingController();
  final _recipientAddressController = TextEditingController();
  final _amountController = TextEditingController();
  Map<String, dynamic>? _tokenDetails;
  bool _isLoading = false;
  String? _transactionHash;

  @override
  void dispose() {
    _tokenAddressController.dispose();
    _recipientAddressController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _getTokenDetails() async {
    if (_tokenAddressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a token address')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final details = await _tokenService.getTokenDetails(
        widget.walletService.address!,
        _tokenAddressController.text,
        widget.walletService.currentNetwork,
      );
      setState(() => _tokenDetails = details);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting token details: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _transferTokens() async {
    if (_recipientAddressController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    // Check if private key exists
    if (widget.walletService.privateKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please connect your wallet with a private key to make transfers'),
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Debug logging
      print('Debug - Transfer Parameters:');
      print('From Address: ${widget.walletService.address}');
      print('To Address: ${_recipientAddressController.text}');
      print('Token Address: ${_tokenAddressController.text}');
      print('Amount: ${_amountController.text}');
      print('Private Key exists: ${widget.walletService.privateKey != null}');
      print('Network: ${widget.walletService.currentNetwork}');
      print('Wallet Connected: ${widget.walletService.isConnected}');

      final hash = await _tokenService.transferTokens(
        widget.walletService.address!,
        _recipientAddressController.text,
        _tokenAddressController.text,
        double.parse(_amountController.text),
        widget.walletService.privateKey!,
        widget.walletService.currentNetwork,
      );
      setState(() => _transactionHash = hash);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transfer initiated successfully')),
      );
      // Refresh token details after transfer
      await _getTokenDetails();
    } catch (e) {
      print('Detailed transfer error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error transferring tokens: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.walletService.isConnected) {
      return const Center(
        child: Text('Please connect your wallet first'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _tokenAddressController,
            decoration: const InputDecoration(
              labelText: 'Token Contract Address',
              hintText: 'Enter the ERC20 token contract address',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isLoading ? null : _getTokenDetails,
            child: const Text('Get Token Details'),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_tokenDetails != null) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Token: ${_tokenDetails!['name']} (${_tokenDetails!['symbol']})',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Balance: ${_tokenDetails!['balance']}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text('Decimals: ${_tokenDetails!['decimals']}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Transfer Tokens',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _recipientAddressController,
              decoration: const InputDecoration(
                labelText: 'Recipient Address',
                hintText: 'Enter the recipient\'s wallet address',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount',
                hintText: 'Enter the amount to transfer',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _transferTokens,
              child: const Text('Transfer'),
            ),
          ],
          if (_transactionHash != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Last Transaction:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _transactionHash!,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
