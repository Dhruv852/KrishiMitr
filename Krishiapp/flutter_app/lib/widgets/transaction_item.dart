import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:krishimitr/models/transaction_history.dart';

class TransactionItem extends StatelessWidget {
  final TransactionHistory transaction;

  const TransactionItem({
    Key? key,
    required this.transaction,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 2,
      locale: 'en_IN',
    );
    
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: transaction.type == TransactionType.credit
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            transaction.type == TransactionType.credit
                ? Icons.arrow_downward
                : Icons.arrow_upward,
            color: transaction.type == TransactionType.credit
                ? Colors.green
                : Colors.red,
          ),
        ),
        title: Text(transaction.description),
        subtitle: Text(dateFormat.format(transaction.timestamp)),
        trailing: Text(
          '${transaction.type == TransactionType.credit ? '+' : '-'} ${currencyFormat.format(transaction.amount)}',
          style: TextStyle(
            color: transaction.type == TransactionType.credit
                ? Colors.green
                : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

