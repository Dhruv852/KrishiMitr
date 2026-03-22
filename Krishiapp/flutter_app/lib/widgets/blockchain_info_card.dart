import 'package:flutter/material.dart';

class BlockchainInfoCard extends StatelessWidget {
  final Map<String, dynamic>? blockchainInfo;
  final bool isLoading;
  final String? error;
  final VoidCallback onRefresh;

  const BlockchainInfoCard({
    Key? key,
    required this.blockchainInfo,
    required this.isLoading,
    required this.error,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Blockchain Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: onRefresh,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (error != null)
              Text(
                'Error: $error',
                style: const TextStyle(color: Colors.red),
              )
            else if (blockchainInfo != null)
              Column(
                children: [
                  _buildInfoRow(
                    'Chain Length',
                    blockchainInfo!['chainLength'].toString(),
                    Icons.link,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Chain Status',
                    blockchainInfo!['isValid'] ? 'Valid' : 'Invalid',
                    blockchainInfo!['isValid'] ? Icons.check_circle : Icons.error,
                    color: blockchainInfo!['isValid'] ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Latest Block Hash',
                    blockchainInfo!['latestBlockHash'],
                    Icons.security,
                  ),
                ],
              )
            else
              const Text('No blockchain information available'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: color ?? Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
