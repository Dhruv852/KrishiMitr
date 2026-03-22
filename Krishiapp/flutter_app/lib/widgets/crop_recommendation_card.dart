import 'package:flutter/material.dart';
import 'package:krishimitr/models/crop_recommendation.dart';

class CropRecommendationCard extends StatelessWidget {
  final CropRecommendation recommendation;

  const CropRecommendationCard({
    Key? key,
    required this.recommendation,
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
            Text(
              'Crop Recommendation for ${recommendation.district}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Recommended Crop', recommendation.recommendedCrop),
            _buildInfoRow('Expected Yield', '${recommendation.cropYield}'),
            _buildInfoRow('Market Price', recommendation.expectedPrice.toString().substring(3)),
            const Divider(height: 24),
            Text(
              'Potential Income',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Rs.${_calculateIncome('${recommendation.cropYield}', recommendation.expectedPrice)}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // View detailed analysis
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Detailed analysis coming soon')),
                  );
                },
                child: const Text('View Detailed Analysis'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _calculateIncome(String yieldStr, String price) {
    try {
      // Extract numeric value from yield string by removing "kg/ha"
      final yieldValue = double.parse(yieldStr.replaceAll(' kg/ha', ''));
      
      // Clean up price string - remove currency symbol, /kg and any non-numeric chars except dots
      final cleanPrice = price
          .replaceAll(RegExp(r'[^\d.]'), '') // Remove any non-digit and non-dot characters
          .trim();
      
      final priceValue = double.parse(cleanPrice);
      
      // Calculate total income
      final income = yieldValue * priceValue;
      // Return formatted string with no decimal places
      return income.toStringAsFixed(2); // Keep 2 decimal places
    } catch (e) {
      print('Error calculating income: $e');
      print('Yield string: $yieldStr');
      print('Price string: $price');
      return '0';
    }
  }
}
