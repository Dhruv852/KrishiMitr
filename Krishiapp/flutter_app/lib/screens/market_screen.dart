import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:krishimitr/providers/blockchain_provider.dart';
import 'package:krishimitr/widgets/crop_price_card.dart';
import 'package:krishimitr/widgets/crop_recommendation_card.dart';
import 'package:krishimitr/widgets/blockchain_info_card.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({Key? key}) : super(key: key);

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final TextEditingController _districtController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  @override
  void dispose() {
    _districtController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final provider = Provider.of<BlockchainProvider>(context, listen: false);
    await provider.fetchBlockchainInfo();
    await provider.fetchBlocks();
    await provider.fetchTransactions();
  }

  Future<void> _getRecommendation() async {
    if (_districtController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a district name')),
      );
      return;
    }

    await Provider.of<BlockchainProvider>(context, listen: false)
        .fetchCropRecommendation(_districtController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BlockchainProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Market Prices & Blockchain Data',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                
                // Crop prices section
                const Text(
                  'Current Crop Prices',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: const [
                      CropPriceCard(
                        cropName: 'Rice',
                        price: '₹25/kg',
                        change: '+2.5%',
                        isPositive: true,
                      ),
                      SizedBox(width: 12),
                      CropPriceCard(
                        cropName: 'Wheat',
                        price: '₹20/kg',
                        change: '-1.2%',
                        isPositive: false,
                      ),
                      SizedBox(width: 12),
                      CropPriceCard(
                        cropName: 'Potato',
                        price: '₹10/kg',
                        change: '+5.0%',
                        isPositive: true,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Blockchain info section
                const Text(
                  'Blockchain Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                BlockchainInfoCard(
                  blockchainInfo: provider.blockchainInfo,
                  isLoading: provider.isLoading,
                  error: provider.error,
                  onRefresh: _loadData,
                ),
                const SizedBox(height: 16),
                
                // Crop recommendation section
                const Text(
                  'Crop Recommendation',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _districtController,
                          decoration: const InputDecoration(
                            labelText: 'Enter District Name',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.location_on),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _getRecommendation,
                            child: const Text('Get Recommendation'),
                          ),
                        ),
                        if (provider.recommendation != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: CropRecommendationCard(
                              recommendation: provider.recommendation!,
                            ),
                          ),
                        if (provider.error != null && provider.recommendation == null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: Text(
                              provider.error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Recent blocks section
                const Text(
                  'Recent Blocks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.blocks.length > 3 ? 3 : provider.blocks.length,
                        itemBuilder: (context, index) {
                          final block = provider.blocks[index];
                          return ListTile(
                            title: Text('Block #${block.index}'),
                            subtitle: Text('Transactions: ${block.transactionCount}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              // View block details
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Block details coming soon')),
                              );
                            },
                          );
                        },
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}
