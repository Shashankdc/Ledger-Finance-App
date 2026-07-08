// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionEntryImpl _$$TransactionEntryImplFromJson(
        Map<String, dynamic> json) =>
    _$TransactionEntryImpl(
      id: (json['id'] as num).toInt(),
      merchant: json['merchant'] as String,
      category: $enumDecode(_$TxCategoryEnumMap, json['category']),
      amountMinor: (json['amountMinor'] as num).toInt(),
      isIncome: json['isIncome'] as bool,
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String?,
    );

Map<String, dynamic> _$$TransactionEntryImplToJson(
        _$TransactionEntryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'merchant': instance.merchant,
      'category': _$TxCategoryEnumMap[instance.category]!,
      'amountMinor': instance.amountMinor,
      'isIncome': instance.isIncome,
      'date': instance.date.toIso8601String(),
      'note': instance.note,
    };

const _$TxCategoryEnumMap = {
  TxCategory.food: 'food',
  TxCategory.transport: 'transport',
  TxCategory.bills: 'bills',
  TxCategory.shopping: 'shopping',
  TxCategory.entertainment: 'entertainment',
  TxCategory.health: 'health',
  TxCategory.salary: 'salary',
  TxCategory.other: 'other',
};
