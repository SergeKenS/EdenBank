// lib/shared/widgets/recent_transactions_list.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/Currency_formatter.dart';
import '../../../shared/models/Transaction_model.dart';

class RecentTransactionsList extends StatelessWidget {
  final int? limit;

  const RecentTransactionsList({
    super.key,
    this.limit,
  });

  @override
  Widget build(BuildContext context) {
    // Données mockées pour la démo
    final transactions = _getMockTransactions();
    final displayTransactions = limit != null
        ? transactions.take(limit!).toList()
        : transactions;

    if (displayTransactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune transaction',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vos transactions apparaîtront ici',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayTransactions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final transaction = displayTransactions[index];
        return TransactionTile(transaction: transaction);
      },
    );
  }

  List<TransactionModel> _getMockTransactions() {
    return [
      TransactionModel(
        id: '1',
        type: TransactionType.transfer,
        amount: -25000,
        currency: 'XOF',
        description: 'Transfert vers Orange Money',
        recipientName: 'Aissatou Diallo',
        recipientPhone: '+227 96 12 34 56',
        status: TransactionStatus.completed,
        date: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      TransactionModel(
        id: '2',
        type: TransactionType.received,
        amount: 50000,
        currency: 'XOF',
        description: 'Salaire mensuel',
        senderName: 'Entreprise SARL Niger',
        status: TransactionStatus.completed,
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      TransactionModel(
        id: '3',
        type: TransactionType.mobileMoney,
        amount: -15000,
        currency: 'XOF',
        description: 'Recharge Airtel Money',
        recipientName: 'Airtel Niger',
        status: TransactionStatus.completed,
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
      TransactionModel(
        id: '4',
        type: TransactionType.payment,
        amount: -8500,
        currency: 'XOF',
        description: 'Paiement QR - Boutique Halidou',
        recipientName: 'Boutique Halidou',
        status: TransactionStatus.completed,
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      TransactionModel(
        id: '5',
        type: TransactionType.withdrawal,
        amount: -20000,
        currency: 'XOF',
        description: 'Retrait DAB EdenBank',
        status: TransactionStatus.completed,
        date: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionTile({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.amount > 0;
    final iconData = _getTransactionIcon(transaction.type);
    final iconColor = _getTransactionColor(transaction.type);

    return Card(
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            iconData,
            color: iconColor,
            size: 24,
          ),
        ),

        title: Text(
          transaction.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getTransactionSubtitle(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _formatDate(transaction.date),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),

        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isCredit ? '+' : ''}${CurrencyFormatter.formatXOFCompact(transaction.amount.abs())}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: isCredit ? AppTheme.success : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            _buildStatusBadge(),
          ],
        ),

        isThreeLine: true,
        onTap: () {
          // TODO: Ouvrir détails transaction
        },
      ),
    );
  }

  IconData _getTransactionIcon(TransactionType type) {
    switch (type) {
      case TransactionType.transfer:
        return Icons.send;
      case TransactionType.received:
        return Icons.call_received;
      case TransactionType.mobileMoney:
        return Icons.phone_android;
      case TransactionType.payment:
        return Icons.qr_code;
      case TransactionType.withdrawal:
        return Icons.atm;
      case TransactionType.deposit:
        return Icons.account_balance;
    }
  }

  Color _getTransactionColor(TransactionType type) {
    switch (type) {
      case TransactionType.transfer:
        return AppTheme.primaryGreen;
      case TransactionType.received:
        return AppTheme.success;
      case TransactionType.mobileMoney:
        return AppTheme.accentGold;
      case TransactionType.payment:
        return Colors.purple;
      case TransactionType.withdrawal:
        return AppTheme.error;
      case TransactionType.deposit:
        return Colors.blue;
    }
  }

  String _getTransactionSubtitle() {
    switch (transaction.type) {
      case TransactionType.transfer:
        return transaction.recipientName ?? 'Transfert';
      case TransactionType.received:
        return transaction.senderName ?? 'Reçu';
      case TransactionType.mobileMoney:
        return transaction.recipientName ?? 'Mobile Money';
      case TransactionType.payment:
        return transaction.recipientName ?? 'Paiement';
      case TransactionType.withdrawal:
        return 'Retrait DAB';
      case TransactionType.deposit:
        return 'Dépôt';
    }
  }

  Widget _buildStatusBadge() {
    Color badgeColor;
    String statusText;

    switch (transaction.status) {
      case TransactionStatus.completed:
        badgeColor = AppTheme.success;
        statusText = 'Terminé';
        break;
      case TransactionStatus.pending:
        badgeColor = AppTheme.warning;
        statusText = 'En cours';
        break;
      case TransactionStatus.failed:
        badgeColor = AppTheme.error;
        statusText = 'Échoué';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: badgeColor,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return 'Il y a ${diff.inMinutes}min';
    } else if (diff.inHours < 24) {
      return 'Il y a ${diff.inHours}h';
    } else if (diff.inDays < 7) {
      return 'Il y a ${diff.inDays}j';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
