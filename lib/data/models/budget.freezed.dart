// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Budget _$BudgetFromJson(Map<String, dynamic> json) {
  return _Budget.fromJson(json);
}

/// @nodoc
mixin _$Budget {
  int get id => throw _privateConstructorUsedError;
  TxCategory get category => throw _privateConstructorUsedError;
  int get limitMinor => throw _privateConstructorUsedError;

  /// Serializes this Budget to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Budget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BudgetCopyWith<Budget> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BudgetCopyWith<$Res> {
  factory $BudgetCopyWith(Budget value, $Res Function(Budget) then) =
      _$BudgetCopyWithImpl<$Res, Budget>;
  @useResult
  $Res call({int id, TxCategory category, int limitMinor});
}

/// @nodoc
class _$BudgetCopyWithImpl<$Res, $Val extends Budget>
    implements $BudgetCopyWith<$Res> {
  _$BudgetCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Budget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? limitMinor = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as TxCategory,
      limitMinor: null == limitMinor
          ? _value.limitMinor
          : limitMinor // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BudgetImplCopyWith<$Res> implements $BudgetCopyWith<$Res> {
  factory _$$BudgetImplCopyWith(
          _$BudgetImpl value, $Res Function(_$BudgetImpl) then) =
      __$$BudgetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int id, TxCategory category, int limitMinor});
}

/// @nodoc
class __$$BudgetImplCopyWithImpl<$Res>
    extends _$BudgetCopyWithImpl<$Res, _$BudgetImpl>
    implements _$$BudgetImplCopyWith<$Res> {
  __$$BudgetImplCopyWithImpl(
      _$BudgetImpl _value, $Res Function(_$BudgetImpl) _then)
      : super(_value, _then);

  /// Create a copy of Budget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? limitMinor = null,
  }) {
    return _then(_$BudgetImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as TxCategory,
      limitMinor: null == limitMinor
          ? _value.limitMinor
          : limitMinor // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BudgetImpl implements _Budget {
  const _$BudgetImpl(
      {required this.id, required this.category, required this.limitMinor});

  factory _$BudgetImpl.fromJson(Map<String, dynamic> json) =>
      _$$BudgetImplFromJson(json);

  @override
  final int id;
  @override
  final TxCategory category;
  @override
  final int limitMinor;

  @override
  String toString() {
    return 'Budget(id: $id, category: $category, limitMinor: $limitMinor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.limitMinor, limitMinor) ||
                other.limitMinor == limitMinor));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, category, limitMinor);

  /// Create a copy of Budget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetImplCopyWith<_$BudgetImpl> get copyWith =>
      __$$BudgetImplCopyWithImpl<_$BudgetImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BudgetImplToJson(
      this,
    );
  }
}

abstract class _Budget implements Budget {
  const factory _Budget(
      {required final int id,
      required final TxCategory category,
      required final int limitMinor}) = _$BudgetImpl;

  factory _Budget.fromJson(Map<String, dynamic> json) = _$BudgetImpl.fromJson;

  @override
  int get id;
  @override
  TxCategory get category;
  @override
  int get limitMinor;

  /// Create a copy of Budget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BudgetImplCopyWith<_$BudgetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$BudgetProgress {
  Budget get budget => throw _privateConstructorUsedError;
  int get spentMinor => throw _privateConstructorUsedError;

  /// Create a copy of BudgetProgress
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BudgetProgressCopyWith<BudgetProgress> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BudgetProgressCopyWith<$Res> {
  factory $BudgetProgressCopyWith(
          BudgetProgress value, $Res Function(BudgetProgress) then) =
      _$BudgetProgressCopyWithImpl<$Res, BudgetProgress>;
  @useResult
  $Res call({Budget budget, int spentMinor});

  $BudgetCopyWith<$Res> get budget;
}

/// @nodoc
class _$BudgetProgressCopyWithImpl<$Res, $Val extends BudgetProgress>
    implements $BudgetProgressCopyWith<$Res> {
  _$BudgetProgressCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BudgetProgress
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? budget = null,
    Object? spentMinor = null,
  }) {
    return _then(_value.copyWith(
      budget: null == budget
          ? _value.budget
          : budget // ignore: cast_nullable_to_non_nullable
              as Budget,
      spentMinor: null == spentMinor
          ? _value.spentMinor
          : spentMinor // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }

  /// Create a copy of BudgetProgress
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BudgetCopyWith<$Res> get budget {
    return $BudgetCopyWith<$Res>(_value.budget, (value) {
      return _then(_value.copyWith(budget: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BudgetProgressImplCopyWith<$Res>
    implements $BudgetProgressCopyWith<$Res> {
  factory _$$BudgetProgressImplCopyWith(_$BudgetProgressImpl value,
          $Res Function(_$BudgetProgressImpl) then) =
      __$$BudgetProgressImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Budget budget, int spentMinor});

  @override
  $BudgetCopyWith<$Res> get budget;
}

/// @nodoc
class __$$BudgetProgressImplCopyWithImpl<$Res>
    extends _$BudgetProgressCopyWithImpl<$Res, _$BudgetProgressImpl>
    implements _$$BudgetProgressImplCopyWith<$Res> {
  __$$BudgetProgressImplCopyWithImpl(
      _$BudgetProgressImpl _value, $Res Function(_$BudgetProgressImpl) _then)
      : super(_value, _then);

  /// Create a copy of BudgetProgress
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? budget = null,
    Object? spentMinor = null,
  }) {
    return _then(_$BudgetProgressImpl(
      budget: null == budget
          ? _value.budget
          : budget // ignore: cast_nullable_to_non_nullable
              as Budget,
      spentMinor: null == spentMinor
          ? _value.spentMinor
          : spentMinor // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$BudgetProgressImpl extends _BudgetProgress {
  const _$BudgetProgressImpl({required this.budget, required this.spentMinor})
      : super._();

  @override
  final Budget budget;
  @override
  final int spentMinor;

  @override
  String toString() {
    return 'BudgetProgress(budget: $budget, spentMinor: $spentMinor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetProgressImpl &&
            (identical(other.budget, budget) || other.budget == budget) &&
            (identical(other.spentMinor, spentMinor) ||
                other.spentMinor == spentMinor));
  }

  @override
  int get hashCode => Object.hash(runtimeType, budget, spentMinor);

  /// Create a copy of BudgetProgress
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetProgressImplCopyWith<_$BudgetProgressImpl> get copyWith =>
      __$$BudgetProgressImplCopyWithImpl<_$BudgetProgressImpl>(
          this, _$identity);
}

abstract class _BudgetProgress extends BudgetProgress {
  const factory _BudgetProgress(
      {required final Budget budget,
      required final int spentMinor}) = _$BudgetProgressImpl;
  const _BudgetProgress._() : super._();

  @override
  Budget get budget;
  @override
  int get spentMinor;

  /// Create a copy of BudgetProgress
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BudgetProgressImplCopyWith<_$BudgetProgressImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
