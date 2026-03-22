import 'package:flutter/material.dart';
import '../services/wallet_service.dart';

class WalletDetailsScreen extends StatefulWidget {
  const WalletDetailsScreen({Key? key}) : super(key: key);

  @override
  _WalletDetailsScreenState createState() => _WalletDetailsScreenState();
}

class _WalletDetailsScreenState extends State<WalletDetailsScreen> {
  final WalletService _walletService = WalletService();
  final _addressController = TextEditingController();
  final _privateKeyController = TextEditingController();
  Map<String, dynamic>? _walletDetails;
  bool _isLoading = false;
  String _selectedNetwork = 'sepolia';

  final List<String> _networks = ['mainnet', 'goerli', 'sepolia'];

  @override
  void dispose() {
    _addressController.dispose();
    _privateKeyController.dispose();
    super.dispose();
  }

  Future<void> _connectWallet() async {
    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a wallet address')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final connected = await _walletService.connectWallet(
        _addressController.text,
        privateKey: _privateKeyController.text.isNotEmpty 
            ? _privateKeyController.text 
            : null,
      );
      
      if (connected) {
        await _fetchWalletDetails();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to connect wallet')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error connecting wallet: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchWalletDetails() async {
    setState(() => _isLoading = true);
    try {
      final details = await _walletService.getWalletDetails();
      setState(() => _walletDetails = details);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching wallet details: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changeNetwork(String? network) async {
    if (network != null && network != _selectedNetwork) {
      setState(() {
        _selectedNetwork = network;
        _isLoading = true;
      });
      
      try {
        await _walletService.setNetwork(network);
        if (_walletService.isConnected) {
          await _fetchWalletDetails();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error changing network: $e')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet Details'),
        actions: [
          if (_walletService.isConnected)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                _walletService.disconnect();
                setState(() {
                  _walletDetails = null;
                  _addressController.clear();
                  _privateKeyController.clear();
                });
              },
              tooltip: 'Disconnect Wallet',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : !_walletService.isConnected
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Wallet Address',
                          hintText: 'Enter your Ethereum wallet address',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _privateKeyController,
                        decoration: const InputDecoration(
                          labelText: 'Private Key (Optional)',
                          hintText: 'Enter your wallet private key',
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _connectWallet,
                        child: const Text('Connect Wallet'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Network Selector
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Network:',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              DropdownButton<String>(
                                value: _selectedNetwork,
                                isExpanded: true,
                                items: _networks.map((String network) {
                                  return DropdownMenuItem<String>(
                                    value: network,
                                    child: Text(
                                      network.toUpperCase(),
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: _changeNetwork,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Wallet Details
                      if (_walletDetails != null)
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Address:',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    SelectableText(
                                      _walletDetails!['address'] ?? 'N/A',
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                    const Divider(),
                                    Text(
                                      'Balance:',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${_walletDetails!['balance'] ?? '0'} ETH',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const Divider(),
                                    Text(
                                      'Network:',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(_walletDetails!['network']?.toUpperCase() ?? 'Unknown'),
                                    const Divider(),
                                    Text(
                                      'Transaction Count:',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _walletDetails!['transaction_count']?.toString() ??
                                          '0',
                                    ),
                                    if (_walletDetails!['chain_id'] != null) ...[
                                      const Divider(),
                                      Text(
                                        'Chain ID:',
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _walletDetails!['chain_id'].toString(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Center(
                        child: ElevatedButton(
                          onPressed: _fetchWalletDetails,
                          child: const Text('Refresh Details'),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
