// lib/shared/models/transaction_model.dart
import 'package:equatable/equatable.dart';

enum TransactionType {
  transfer,
  received,
  mobileMoney,
  payment,
  withdrawal,
  deposit,
}

enum TransactionStatus {
  completed,
  pending,
  failed,
}

class TransactionModel extends Equatable {
  final String id;
  final TransactionType type;
  final double amount;
  final String currency;
  final String description;
  final String? recipientName;
  final String? recipientPhone;
  final String? senderName;
  final TransactionStatus status;
  final DateTime date;
  final String? reference;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.currency,
    required this.description,
    this.recipientName,
    this.recipientPhone,
    this.senderName,
    required this.status,
    required this.date,
    this.reference,
  });

  @override
  List<Object?> get props => [
    id,
    type,
    amount,
    currency,
    description,
    recipientName,
    recipientPhone,
    senderName,
    status,
    date,
    reference,
  ];

  TransactionModel copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? currency,
    String? description,
    String? recipientName,
    String? recipientPhone,
    String? senderName,
    TransactionStatus? status,
    DateTime? date,
    String? reference,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      recipientName: recipientName ?? this.recipientName,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      senderName: senderName ?? this.senderName,
      status: status ?? this.status,
      date: date ?? this.date,
      reference: reference ?? this.reference,
    );
  }
}