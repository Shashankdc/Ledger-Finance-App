// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'goal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Goal _$GoalFromJson(Map<String, dynamic> json) {
  return _Goal.fromJson(json);
}

/// @nodoc
mixin _$Goal {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get targetMinor => throw _privateConstructorUsedError;
  DateTime get targetDate => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this Goal to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GoalCopyWith<Goal> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GoalCopyWith<$Res> {
  factory $GoalCopyWith(Goal value, $Res Function(Goal) then) =
      _$GoalCopyWithImpl<$Res, Goal>;
  @useResult
  $Res call(
      {int id,
      String name,
      int targetMinor,
      DateTime targetDate,
      DateTime createdAt});
}

/// @nodoc
class _$GoalCopyWithImpl<$Res, $Val extends Goal>
    implements $GoalCopyWith<$Res> {
  _$GoalCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? targetMinor = null,
    Object? targetDate = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      targetMinor: null == targetMinor
          ? _value.targetMinor
          : targetMinor // ignore: cast_nullable_to_non_nullable
              as int,
      targetDate: null == targetDate
          ? _value.targetDate
          : targetDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GoalImplCopyWith<$Res> implements $GoalCopyWith<$Res> {
  factory _$$GoalImplCopyWith(
          _$GoalImpl value, $Res Function(_$GoalImpl) then) =
      __$$GoalImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      int targetMinor,
      DateTime targetDate,
      DateTime createdAt});
}

/// @nodoc
class __$$GoalImplCopyWithImpl<$Res>
    extends _$GoalCopyWithImpl<$Res, _$GoalImpl>
    implements _$$GoalImplCopyWith<$Res> {
  __$$GoalImplCopyWithImpl(_$GoalImpl _value, $Res Function(_$GoalImpl) _then)
      : super(_value, _then);

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? targetMinor = null,
    Object? targetDate = null,
    Object? createdAt = null,
  }) {
    return _then(_$GoalImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      targetMinor: null == targetMinor
          ? _value.targetMinor
          : targetMinor // ignore: cast_nullable_to_non_nullable
              as int,
      targetDate: null == targetDate
          ? _value.targetDate
          : targetDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GoalImpl implements _Goal {
  const _$GoalImpl(
      {required this.id,
      required this.name,
      required this.targetMinor,
      required this.targetDate,
      required this.createdAt});

  factory _$GoalImpl.fromJson(Map<String, dynamic> json) =>
      _$$GoalImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final int targetMinor;
  @override
  final DateTime targetDate;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'Goal(id: $id, name: $name, targetMinor: $targetMinor, targetDate: $targetDate, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoalImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.targetMinor, targetMinor) ||
                other.targetMinor == targetMinor) &&
            (identical(other.targetDate, targetDate) ||
                other.targetDate == targetDate) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, targetMinor, targetDate, createdAt);

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GoalImplCopyWith<_$GoalImpl> get copyWith =>
      __$$GoalImplCopyWithImpl<_$GoalImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GoalImplToJson(
      this,
    );
  }
}

abstract class _Goal implements Goal {
  const factory _Goal(
      {required final int id,
      required final String name,
      required final int targetMinor,
      required final DateTime targetDate,
      required final DateTime createdAt}) = _$GoalImpl;

  factory _Goal.fromJson(Map<String, dynamic> json) = _$GoalImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  int get targetMinor;
  @override
  DateTime get targetDate;
  @override
  DateTime get createdAt;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GoalImplCopyWith<_$GoalImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

GoalContribution _$GoalContributionFromJson(Map<String, dynamic> json) {
  return _GoalContribution.fromJson(json);
}

/// @nodoc
mixin _$GoalContribution {
  int get id => throw _privateConstructorUsedError;
  int get goalId => throw _privateConstructorUsedError;
  int get amountMinor => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;

  /// Serializes this GoalContribution to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of GoalContribution
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GoalContributionCopyWith<GoalContribution> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GoalContributionCopyWith<$Res> {
  factory $GoalContributionCopyWith(
          GoalContribution value, $Res Function(GoalContribution) then) =
      _$GoalContributionCopyWithImpl<$Res, GoalContribution>;
  @useResult
  $Res call({int id, int goalId, int amountMinor, DateTime date});
}

/// @nodoc
class _$GoalContributionCopyWithImpl<$Res, $Val extends GoalContribution>
    implements $GoalContributionCopyWith<$Res> {
  _$GoalContributionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GoalContribution
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? goalId = null,
    Object? amountMinor = null,
    Object? date = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      goalId: null == goalId
          ? _value.goalId
          : goalId // ignore: cast_nullable_to_non_nullable
              as int,
      amountMinor: null == amountMinor
          ? _value.amountMinor
          : amountMinor // ignore: cast_nullable_to_non_nullable
              as int,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GoalContributionImplCopyWith<$Res>
    implements $GoalContributionCopyWith<$Res> {
  factory _$$GoalContributionImplCopyWith(_$GoalContributionImpl value,
          $Res Function(_$GoalContributionImpl) then) =
      __$$GoalContributionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int id, int goalId, int amountMinor, DateTime date});
}

/// @nodoc
class __$$GoalContributionImplCopyWithImpl<$Res>
    extends _$GoalContributionCopyWithImpl<$Res, _$GoalContributionImpl>
    implements _$$GoalContributionImplCopyWith<$Res> {
  __$$GoalContributionImplCopyWithImpl(_$GoalContributionImpl _value,
      $Res Function(_$GoalContributionImpl) _then)
      : super(_value, _then);

  /// Create a copy of GoalContribution
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? goalId = null,
    Object? amountMinor = null,
    Object? date = null,
  }) {
    return _then(_$GoalContributionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      goalId: null == goalId
          ? _value.goalId
          : goalId // ignore: cast_nullable_to_non_nullable
              as int,
      amountMinor: null == amountMinor
          ? _value.amountMinor
          : amountMinor // ignore: cast_nullable_to_non_nullable
              as int,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GoalContributionImpl implements _GoalContribution {
  const _$GoalContributionImpl(
      {required this.id,
      required this.goalId,
      required this.amountMinor,
      required this.date});

  factory _$GoalContributionImpl.fromJson(Map<String, dynamic> json) =>
      _$$GoalContributionImplFromJson(json);

  @override
  final int id;
  @override
  final int goalId;
  @override
  final int amountMinor;
  @override
  final DateTime date;

  @override
  String toString() {
    return 'GoalContribution(id: $id, goalId: $goalId, amountMinor: $amountMinor, date: $date)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoalContributionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.goalId, goalId) || other.goalId == goalId) &&
            (identical(other.amountMinor, amountMinor) ||
                other.amountMinor == amountMinor) &&
            (identical(other.date, date) || other.date == date));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, goalId, amountMinor, date);

  /// Create a copy of GoalContribution
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GoalContributionImplCopyWith<_$GoalContributionImpl> get copyWith =>
      __$$GoalContributionImplCopyWithImpl<_$GoalContributionImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GoalContributionImplToJson(
      this,
    );
  }
}

abstract class _GoalContribution implements GoalContribution {
  const factory _GoalContribution(
      {required final int id,
      required final int goalId,
      required final int amountMinor,
      required final DateTime date}) = _$GoalContributionImpl;

  factory _GoalContribution.fromJson(Map<String, dynamic> json) =
      _$GoalContributionImpl.fromJson;

  @override
  int get id;
  @override
  int get goalId;
  @override
  int get amountMinor;
  @override
  DateTime get date;

  /// Create a copy of GoalContribution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GoalContributionImplCopyWith<_$GoalContributionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$GoalWithProgress {
  Goal get goal => throw _privateConstructorUsedError;
  List<GoalContribution> get contributions =>
      throw _privateConstructorUsedError;

  /// Create a copy of GoalWithProgress
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GoalWithProgressCopyWith<GoalWithProgress> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GoalWithProgressCopyWith<$Res> {
  factory $GoalWithProgressCopyWith(
          GoalWithProgress value, $Res Function(GoalWithProgress) then) =
      _$GoalWithProgressCopyWithImpl<$Res, GoalWithProgress>;
  @useResult
  $Res call({Goal goal, List<GoalContribution> contributions});

  $GoalCopyWith<$Res> get goal;
}

/// @nodoc
class _$GoalWithProgressCopyWithImpl<$Res, $Val extends GoalWithProgress>
    implements $GoalWithProgressCopyWith<$Res> {
  _$GoalWithProgressCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GoalWithProgress
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? goal = null,
    Object? contributions = null,
  }) {
    return _then(_value.copyWith(
      goal: null == goal
          ? _value.goal
          : goal // ignore: cast_nullable_to_non_nullable
              as Goal,
      contributions: null == contributions
          ? _value.contributions
          : contributions // ignore: cast_nullable_to_non_nullable
              as List<GoalContribution>,
    ) as $Val);
  }

  /// Create a copy of GoalWithProgress
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GoalCopyWith<$Res> get goal {
    return $GoalCopyWith<$Res>(_value.goal, (value) {
      return _then(_value.copyWith(goal: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$GoalWithProgressImplCopyWith<$Res>
    implements $GoalWithProgressCopyWith<$Res> {
  factory _$$GoalWithProgressImplCopyWith(_$GoalWithProgressImpl value,
          $Res Function(_$GoalWithProgressImpl) then) =
      __$$GoalWithProgressImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Goal goal, List<GoalContribution> contributions});

  @override
  $GoalCopyWith<$Res> get goal;
}

/// @nodoc
class __$$GoalWithProgressImplCopyWithImpl<$Res>
    extends _$GoalWithProgressCopyWithImpl<$Res, _$GoalWithProgressImpl>
    implements _$$GoalWithProgressImplCopyWith<$Res> {
  __$$GoalWithProgressImplCopyWithImpl(_$GoalWithProgressImpl _value,
      $Res Function(_$GoalWithProgressImpl) _then)
      : super(_value, _then);

  /// Create a copy of GoalWithProgress
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? goal = null,
    Object? contributions = null,
  }) {
    return _then(_$GoalWithProgressImpl(
      goal: null == goal
          ? _value.goal
          : goal // ignore: cast_nullable_to_non_nullable
              as Goal,
      contributions: null == contributions
          ? _value._contributions
          : contributions // ignore: cast_nullable_to_non_nullable
              as List<GoalContribution>,
    ));
  }
}

/// @nodoc

class _$GoalWithProgressImpl extends _GoalWithProgress {
  const _$GoalWithProgressImpl(
      {required this.goal, required final List<GoalContribution> contributions})
      : _contributions = contributions,
        super._();

  @override
  final Goal goal;
  final List<GoalContribution> _contributions;
  @override
  List<GoalContribution> get contributions {
    if (_contributions is EqualUnmodifiableListView) return _contributions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_contributions);
  }

  @override
  String toString() {
    return 'GoalWithProgress(goal: $goal, contributions: $contributions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoalWithProgressImpl &&
            (identical(other.goal, goal) || other.goal == goal) &&
            const DeepCollectionEquality()
                .equals(other._contributions, _contributions));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, goal, const DeepCollectionEquality().hash(_contributions));

  /// Create a copy of GoalWithProgress
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GoalWithProgressImplCopyWith<_$GoalWithProgressImpl> get copyWith =>
      __$$GoalWithProgressImplCopyWithImpl<_$GoalWithProgressImpl>(
          this, _$identity);
}

abstract class _GoalWithProgress extends GoalWithProgress {
  const factory _GoalWithProgress(
          {required final Goal goal,
          required final List<GoalContribution> contributions}) =
      _$GoalWithProgressImpl;
  const _GoalWithProgress._() : super._();

  @override
  Goal get goal;
  @override
  List<GoalContribution> get contributions;

  /// Create a copy of GoalWithProgress
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GoalWithProgressImplCopyWith<_$GoalWithProgressImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
