// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GoalImpl _$$GoalImplFromJson(Map<String, dynamic> json) => _$GoalImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      targetMinor: (json['targetMinor'] as num).toInt(),
      targetDate: DateTime.parse(json['targetDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$GoalImplToJson(_$GoalImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'targetMinor': instance.targetMinor,
      'targetDate': instance.targetDate.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

_$GoalContributionImpl _$$GoalContributionImplFromJson(
        Map<String, dynamic> json) =>
    _$GoalContributionImpl(
      id: (json['id'] as num).toInt(),
      goalId: (json['goalId'] as num).toInt(),
      amountMinor: (json['amountMinor'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$$GoalContributionImplToJson(
        _$GoalContributionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'goalId': instance.goalId,
      'amountMinor': instance.amountMinor,
      'date': instance.date.toIso8601String(),
    };
