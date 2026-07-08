// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BudgetImpl _$$BudgetImplFromJson(Map<String, dynamic> json) => _$BudgetImpl(
      id: (json['id'] as num).toInt(),
      category: $enumDecode(_$TxCategoryEnumMap, json['category']),
      limitMinor: (json['limitMinor'] as num).toInt(),
    );

Map<String, dynamic> _$$BudgetImplToJson(_$BudgetImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': _$TxCategoryEnumMap[instance.category]!,
      'limitMinor': instance.limitMinor,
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
