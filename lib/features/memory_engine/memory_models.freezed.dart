// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memory_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MatchedVocabularyCue {

 String get id; String get canonicalTerm; String get matchedSpokenSpan; VocabCategory get category; double get score; bool get isExactCueMatch;
/// Create a copy of MatchedVocabularyCue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchedVocabularyCueCopyWith<MatchedVocabularyCue> get copyWith => _$MatchedVocabularyCueCopyWithImpl<MatchedVocabularyCue>(this as MatchedVocabularyCue, _$identity);

  /// Serializes this MatchedVocabularyCue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MatchedVocabularyCue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchedVocabularyCue&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.canonicalTerm, _this.canonicalTerm) || other.canonicalTerm == _this.canonicalTerm)&&(identical(other.matchedSpokenSpan, _this.matchedSpokenSpan) || other.matchedSpokenSpan == _this.matchedSpokenSpan)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.isExactCueMatch, _this.isExactCueMatch) || other.isExactCueMatch == _this.isExactCueMatch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MatchedVocabularyCue;
  return Object.hash(runtimeType,_this.id,_this.canonicalTerm,_this.matchedSpokenSpan,_this.category,_this.score,_this.isExactCueMatch);
}

@override
String toString() {
  final _this = this as MatchedVocabularyCue;
  return 'MatchedVocabularyCue(id: ${_this.id}, canonicalTerm: ${_this.canonicalTerm}, matchedSpokenSpan: ${_this.matchedSpokenSpan}, category: ${_this.category}, score: ${_this.score}, isExactCueMatch: ${_this.isExactCueMatch})';
}


}

/// @nodoc
abstract mixin class $MatchedVocabularyCueCopyWith<$Res>  {
  factory $MatchedVocabularyCueCopyWith(MatchedVocabularyCue value, $Res Function(MatchedVocabularyCue) _then) = _$MatchedVocabularyCueCopyWithImpl;
@useResult
$Res call({
 String id, String canonicalTerm, String matchedSpokenSpan, VocabCategory category, double score, bool isExactCueMatch
});




}
/// @nodoc
class _$MatchedVocabularyCueCopyWithImpl<$Res>
    implements $MatchedVocabularyCueCopyWith<$Res> {
  _$MatchedVocabularyCueCopyWithImpl(this._self, this._then);

  final MatchedVocabularyCue _self;
  final $Res Function(MatchedVocabularyCue) _then;

/// Create a copy of MatchedVocabularyCue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? canonicalTerm = null,Object? matchedSpokenSpan = null,Object? category = null,Object? score = null,Object? isExactCueMatch = null,}) {
  return _then(MatchedVocabularyCue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,canonicalTerm: null == canonicalTerm ? _self.canonicalTerm : canonicalTerm // ignore: cast_nullable_to_non_nullable
as String,matchedSpokenSpan: null == matchedSpokenSpan ? _self.matchedSpokenSpan : matchedSpokenSpan // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as VocabCategory,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,isExactCueMatch: null == isExactCueMatch ? _self.isExactCueMatch : isExactCueMatch // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchedVocabularyCue].
extension MatchedVocabularyCuePatterns on MatchedVocabularyCue {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchedVocabularyCue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchedVocabularyCue() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchedVocabularyCue value)  $default,){
final _that = this;
switch (_that) {
case _MatchedVocabularyCue():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchedVocabularyCue value)?  $default,){
final _that = this;
switch (_that) {
case _MatchedVocabularyCue() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String canonicalTerm,  String matchedSpokenSpan,  VocabCategory category,  double score,  bool isExactCueMatch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchedVocabularyCue() when $default != null:
return $default(_that.id,_that.canonicalTerm,_that.matchedSpokenSpan,_that.category,_that.score,_that.isExactCueMatch);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String canonicalTerm,  String matchedSpokenSpan,  VocabCategory category,  double score,  bool isExactCueMatch)  $default,) {final _that = this;
switch (_that) {
case _MatchedVocabularyCue():
return $default(_that.id,_that.canonicalTerm,_that.matchedSpokenSpan,_that.category,_that.score,_that.isExactCueMatch);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String canonicalTerm,  String matchedSpokenSpan,  VocabCategory category,  double score,  bool isExactCueMatch)?  $default,) {final _that = this;
switch (_that) {
case _MatchedVocabularyCue() when $default != null:
return $default(_that.id,_that.canonicalTerm,_that.matchedSpokenSpan,_that.category,_that.score,_that.isExactCueMatch);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MatchedVocabularyCue implements MatchedVocabularyCue {
  const _MatchedVocabularyCue({required this.id, required this.canonicalTerm, required this.matchedSpokenSpan, required this.category, required this.score, this.isExactCueMatch = false});
  factory _MatchedVocabularyCue.fromJson(Map<String, dynamic> json) => _$MatchedVocabularyCueFromJson(json);

@override final  String id;
@override final  String canonicalTerm;
@override final  String matchedSpokenSpan;
@override final  VocabCategory category;
@override final  double score;
@override@JsonKey() final  bool isExactCueMatch;

/// Create a copy of MatchedVocabularyCue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchedVocabularyCueCopyWith<_MatchedVocabularyCue> get copyWith => __$MatchedVocabularyCueCopyWithImpl<_MatchedVocabularyCue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchedVocabularyCueToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchedVocabularyCue&&(identical(other.id, id) || other.id == id)&&(identical(other.canonicalTerm, canonicalTerm) || other.canonicalTerm == canonicalTerm)&&(identical(other.matchedSpokenSpan, matchedSpokenSpan) || other.matchedSpokenSpan == matchedSpokenSpan)&&(identical(other.category, category) || other.category == category)&&(identical(other.score, score) || other.score == score)&&(identical(other.isExactCueMatch, isExactCueMatch) || other.isExactCueMatch == isExactCueMatch));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,canonicalTerm,matchedSpokenSpan,category,score,isExactCueMatch);
}

@override
String toString() {
    return 'MatchedVocabularyCue(id: $id, canonicalTerm: $canonicalTerm, matchedSpokenSpan: $matchedSpokenSpan, category: $category, score: $score, isExactCueMatch: $isExactCueMatch)';
}


}

/// @nodoc
abstract mixin class _$MatchedVocabularyCueCopyWith<$Res> implements $MatchedVocabularyCueCopyWith<$Res> {
  factory _$MatchedVocabularyCueCopyWith(_MatchedVocabularyCue value, $Res Function(_MatchedVocabularyCue) _then) = __$MatchedVocabularyCueCopyWithImpl;
@override @useResult
$Res call({
 String id, String canonicalTerm, String matchedSpokenSpan, VocabCategory category, double score, bool isExactCueMatch
});




}
/// @nodoc
class __$MatchedVocabularyCueCopyWithImpl<$Res>
    implements _$MatchedVocabularyCueCopyWith<$Res> {
  __$MatchedVocabularyCueCopyWithImpl(this._self, this._then);

  final _MatchedVocabularyCue _self;
  final $Res Function(_MatchedVocabularyCue) _then;

/// Create a copy of MatchedVocabularyCue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? canonicalTerm = null,Object? matchedSpokenSpan = null,Object? category = null,Object? score = null,Object? isExactCueMatch = null,}) {
  return _then(_MatchedVocabularyCue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,canonicalTerm: null == canonicalTerm ? _self.canonicalTerm : canonicalTerm // ignore: cast_nullable_to_non_nullable
as String,matchedSpokenSpan: null == matchedSpokenSpan ? _self.matchedSpokenSpan : matchedSpokenSpan // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as VocabCategory,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,isExactCueMatch: null == isExactCueMatch ? _self.isExactCueMatch : isExactCueMatch // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TriggeredSnippet {

 String get id; String get triggerPhrase; String get matchedSpokenSpan; String get expansionText;
/// Create a copy of TriggeredSnippet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TriggeredSnippetCopyWith<TriggeredSnippet> get copyWith => _$TriggeredSnippetCopyWithImpl<TriggeredSnippet>(this as TriggeredSnippet, _$identity);

  /// Serializes this TriggeredSnippet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TriggeredSnippet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TriggeredSnippet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.triggerPhrase, _this.triggerPhrase) || other.triggerPhrase == _this.triggerPhrase)&&(identical(other.matchedSpokenSpan, _this.matchedSpokenSpan) || other.matchedSpokenSpan == _this.matchedSpokenSpan)&&(identical(other.expansionText, _this.expansionText) || other.expansionText == _this.expansionText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TriggeredSnippet;
  return Object.hash(runtimeType,_this.id,_this.triggerPhrase,_this.matchedSpokenSpan,_this.expansionText);
}

@override
String toString() {
  final _this = this as TriggeredSnippet;
  return 'TriggeredSnippet(id: ${_this.id}, triggerPhrase: ${_this.triggerPhrase}, matchedSpokenSpan: ${_this.matchedSpokenSpan}, expansionText: ${_this.expansionText})';
}


}

/// @nodoc
abstract mixin class $TriggeredSnippetCopyWith<$Res>  {
  factory $TriggeredSnippetCopyWith(TriggeredSnippet value, $Res Function(TriggeredSnippet) _then) = _$TriggeredSnippetCopyWithImpl;
@useResult
$Res call({
 String id, String triggerPhrase, String matchedSpokenSpan, String expansionText
});




}
/// @nodoc
class _$TriggeredSnippetCopyWithImpl<$Res>
    implements $TriggeredSnippetCopyWith<$Res> {
  _$TriggeredSnippetCopyWithImpl(this._self, this._then);

  final TriggeredSnippet _self;
  final $Res Function(TriggeredSnippet) _then;

/// Create a copy of TriggeredSnippet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? triggerPhrase = null,Object? matchedSpokenSpan = null,Object? expansionText = null,}) {
  return _then(TriggeredSnippet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,triggerPhrase: null == triggerPhrase ? _self.triggerPhrase : triggerPhrase // ignore: cast_nullable_to_non_nullable
as String,matchedSpokenSpan: null == matchedSpokenSpan ? _self.matchedSpokenSpan : matchedSpokenSpan // ignore: cast_nullable_to_non_nullable
as String,expansionText: null == expansionText ? _self.expansionText : expansionText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TriggeredSnippet].
extension TriggeredSnippetPatterns on TriggeredSnippet {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TriggeredSnippet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TriggeredSnippet() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TriggeredSnippet value)  $default,){
final _that = this;
switch (_that) {
case _TriggeredSnippet():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TriggeredSnippet value)?  $default,){
final _that = this;
switch (_that) {
case _TriggeredSnippet() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String triggerPhrase,  String matchedSpokenSpan,  String expansionText)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TriggeredSnippet() when $default != null:
return $default(_that.id,_that.triggerPhrase,_that.matchedSpokenSpan,_that.expansionText);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String triggerPhrase,  String matchedSpokenSpan,  String expansionText)  $default,) {final _that = this;
switch (_that) {
case _TriggeredSnippet():
return $default(_that.id,_that.triggerPhrase,_that.matchedSpokenSpan,_that.expansionText);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String triggerPhrase,  String matchedSpokenSpan,  String expansionText)?  $default,) {final _that = this;
switch (_that) {
case _TriggeredSnippet() when $default != null:
return $default(_that.id,_that.triggerPhrase,_that.matchedSpokenSpan,_that.expansionText);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TriggeredSnippet implements TriggeredSnippet {
  const _TriggeredSnippet({required this.id, required this.triggerPhrase, required this.matchedSpokenSpan, required this.expansionText});
  factory _TriggeredSnippet.fromJson(Map<String, dynamic> json) => _$TriggeredSnippetFromJson(json);

@override final  String id;
@override final  String triggerPhrase;
@override final  String matchedSpokenSpan;
@override final  String expansionText;

/// Create a copy of TriggeredSnippet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TriggeredSnippetCopyWith<_TriggeredSnippet> get copyWith => __$TriggeredSnippetCopyWithImpl<_TriggeredSnippet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TriggeredSnippetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TriggeredSnippet&&(identical(other.id, id) || other.id == id)&&(identical(other.triggerPhrase, triggerPhrase) || other.triggerPhrase == triggerPhrase)&&(identical(other.matchedSpokenSpan, matchedSpokenSpan) || other.matchedSpokenSpan == matchedSpokenSpan)&&(identical(other.expansionText, expansionText) || other.expansionText == expansionText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,triggerPhrase,matchedSpokenSpan,expansionText);
}

@override
String toString() {
    return 'TriggeredSnippet(id: $id, triggerPhrase: $triggerPhrase, matchedSpokenSpan: $matchedSpokenSpan, expansionText: $expansionText)';
}


}

/// @nodoc
abstract mixin class _$TriggeredSnippetCopyWith<$Res> implements $TriggeredSnippetCopyWith<$Res> {
  factory _$TriggeredSnippetCopyWith(_TriggeredSnippet value, $Res Function(_TriggeredSnippet) _then) = __$TriggeredSnippetCopyWithImpl;
@override @useResult
$Res call({
 String id, String triggerPhrase, String matchedSpokenSpan, String expansionText
});




}
/// @nodoc
class __$TriggeredSnippetCopyWithImpl<$Res>
    implements _$TriggeredSnippetCopyWith<$Res> {
  __$TriggeredSnippetCopyWithImpl(this._self, this._then);

  final _TriggeredSnippet _self;
  final $Res Function(_TriggeredSnippet) _then;

/// Create a copy of TriggeredSnippet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? triggerPhrase = null,Object? matchedSpokenSpan = null,Object? expansionText = null,}) {
  return _then(_TriggeredSnippet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,triggerPhrase: null == triggerPhrase ? _self.triggerPhrase : triggerPhrase // ignore: cast_nullable_to_non_nullable
as String,matchedSpokenSpan: null == matchedSpokenSpan ? _self.matchedSpokenSpan : matchedSpokenSpan // ignore: cast_nullable_to_non_nullable
as String,expansionText: null == expansionText ? _self.expansionText : expansionText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$LearnedPatternRule {

 String get spokenPattern; String get preferredReplacement; double get confidence;
/// Create a copy of LearnedPatternRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LearnedPatternRuleCopyWith<LearnedPatternRule> get copyWith => _$LearnedPatternRuleCopyWithImpl<LearnedPatternRule>(this as LearnedPatternRule, _$identity);

  /// Serializes this LearnedPatternRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LearnedPatternRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LearnedPatternRule&&(identical(other.spokenPattern, _this.spokenPattern) || other.spokenPattern == _this.spokenPattern)&&(identical(other.preferredReplacement, _this.preferredReplacement) || other.preferredReplacement == _this.preferredReplacement)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LearnedPatternRule;
  return Object.hash(runtimeType,_this.spokenPattern,_this.preferredReplacement,_this.confidence);
}

@override
String toString() {
  final _this = this as LearnedPatternRule;
  return 'LearnedPatternRule(spokenPattern: ${_this.spokenPattern}, preferredReplacement: ${_this.preferredReplacement}, confidence: ${_this.confidence})';
}


}

/// @nodoc
abstract mixin class $LearnedPatternRuleCopyWith<$Res>  {
  factory $LearnedPatternRuleCopyWith(LearnedPatternRule value, $Res Function(LearnedPatternRule) _then) = _$LearnedPatternRuleCopyWithImpl;
@useResult
$Res call({
 String spokenPattern, String preferredReplacement, double confidence
});




}
/// @nodoc
class _$LearnedPatternRuleCopyWithImpl<$Res>
    implements $LearnedPatternRuleCopyWith<$Res> {
  _$LearnedPatternRuleCopyWithImpl(this._self, this._then);

  final LearnedPatternRule _self;
  final $Res Function(LearnedPatternRule) _then;

/// Create a copy of LearnedPatternRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spokenPattern = null,Object? preferredReplacement = null,Object? confidence = null,}) {
  return _then(LearnedPatternRule(
spokenPattern: null == spokenPattern ? _self.spokenPattern : spokenPattern // ignore: cast_nullable_to_non_nullable
as String,preferredReplacement: null == preferredReplacement ? _self.preferredReplacement : preferredReplacement // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [LearnedPatternRule].
extension LearnedPatternRulePatterns on LearnedPatternRule {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LearnedPatternRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LearnedPatternRule() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LearnedPatternRule value)  $default,){
final _that = this;
switch (_that) {
case _LearnedPatternRule():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LearnedPatternRule value)?  $default,){
final _that = this;
switch (_that) {
case _LearnedPatternRule() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String spokenPattern,  String preferredReplacement,  double confidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LearnedPatternRule() when $default != null:
return $default(_that.spokenPattern,_that.preferredReplacement,_that.confidence);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String spokenPattern,  String preferredReplacement,  double confidence)  $default,) {final _that = this;
switch (_that) {
case _LearnedPatternRule():
return $default(_that.spokenPattern,_that.preferredReplacement,_that.confidence);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String spokenPattern,  String preferredReplacement,  double confidence)?  $default,) {final _that = this;
switch (_that) {
case _LearnedPatternRule() when $default != null:
return $default(_that.spokenPattern,_that.preferredReplacement,_that.confidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LearnedPatternRule implements LearnedPatternRule {
  const _LearnedPatternRule({required this.spokenPattern, required this.preferredReplacement, required this.confidence});
  factory _LearnedPatternRule.fromJson(Map<String, dynamic> json) => _$LearnedPatternRuleFromJson(json);

@override final  String spokenPattern;
@override final  String preferredReplacement;
@override final  double confidence;

/// Create a copy of LearnedPatternRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LearnedPatternRuleCopyWith<_LearnedPatternRule> get copyWith => __$LearnedPatternRuleCopyWithImpl<_LearnedPatternRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LearnedPatternRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LearnedPatternRule&&(identical(other.spokenPattern, spokenPattern) || other.spokenPattern == spokenPattern)&&(identical(other.preferredReplacement, preferredReplacement) || other.preferredReplacement == preferredReplacement)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,spokenPattern,preferredReplacement,confidence);
}

@override
String toString() {
    return 'LearnedPatternRule(spokenPattern: $spokenPattern, preferredReplacement: $preferredReplacement, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class _$LearnedPatternRuleCopyWith<$Res> implements $LearnedPatternRuleCopyWith<$Res> {
  factory _$LearnedPatternRuleCopyWith(_LearnedPatternRule value, $Res Function(_LearnedPatternRule) _then) = __$LearnedPatternRuleCopyWithImpl;
@override @useResult
$Res call({
 String spokenPattern, String preferredReplacement, double confidence
});




}
/// @nodoc
class __$LearnedPatternRuleCopyWithImpl<$Res>
    implements _$LearnedPatternRuleCopyWith<$Res> {
  __$LearnedPatternRuleCopyWithImpl(this._self, this._then);

  final _LearnedPatternRule _self;
  final $Res Function(_LearnedPatternRule) _then;

/// Create a copy of LearnedPatternRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spokenPattern = null,Object? preferredReplacement = null,Object? confidence = null,}) {
  return _then(_LearnedPatternRule(
spokenPattern: null == spokenPattern ? _self.spokenPattern : spokenPattern // ignore: cast_nullable_to_non_nullable
as String,preferredReplacement: null == preferredReplacement ? _self.preferredReplacement : preferredReplacement // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$AppStyleProfile {

 String get hostPackageId; String get displayAppName; RocTone get preferredTone; EnglishVariant get englishVariant; String? get customStyleNote;
/// Create a copy of AppStyleProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppStyleProfileCopyWith<AppStyleProfile> get copyWith => _$AppStyleProfileCopyWithImpl<AppStyleProfile>(this as AppStyleProfile, _$identity);

  /// Serializes this AppStyleProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppStyleProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppStyleProfile&&(identical(other.hostPackageId, _this.hostPackageId) || other.hostPackageId == _this.hostPackageId)&&(identical(other.displayAppName, _this.displayAppName) || other.displayAppName == _this.displayAppName)&&(identical(other.preferredTone, _this.preferredTone) || other.preferredTone == _this.preferredTone)&&(identical(other.englishVariant, _this.englishVariant) || other.englishVariant == _this.englishVariant)&&(identical(other.customStyleNote, _this.customStyleNote) || other.customStyleNote == _this.customStyleNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppStyleProfile;
  return Object.hash(runtimeType,_this.hostPackageId,_this.displayAppName,_this.preferredTone,_this.englishVariant,_this.customStyleNote);
}

@override
String toString() {
  final _this = this as AppStyleProfile;
  return 'AppStyleProfile(hostPackageId: ${_this.hostPackageId}, displayAppName: ${_this.displayAppName}, preferredTone: ${_this.preferredTone}, englishVariant: ${_this.englishVariant}, customStyleNote: ${_this.customStyleNote})';
}


}

/// @nodoc
abstract mixin class $AppStyleProfileCopyWith<$Res>  {
  factory $AppStyleProfileCopyWith(AppStyleProfile value, $Res Function(AppStyleProfile) _then) = _$AppStyleProfileCopyWithImpl;
@useResult
$Res call({
 String hostPackageId, String displayAppName, RocTone preferredTone, EnglishVariant englishVariant, String? customStyleNote
});




}
/// @nodoc
class _$AppStyleProfileCopyWithImpl<$Res>
    implements $AppStyleProfileCopyWith<$Res> {
  _$AppStyleProfileCopyWithImpl(this._self, this._then);

  final AppStyleProfile _self;
  final $Res Function(AppStyleProfile) _then;

/// Create a copy of AppStyleProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hostPackageId = null,Object? displayAppName = null,Object? preferredTone = null,Object? englishVariant = null,Object? customStyleNote = freezed,}) {
  return _then(AppStyleProfile(
hostPackageId: null == hostPackageId ? _self.hostPackageId : hostPackageId // ignore: cast_nullable_to_non_nullable
as String,displayAppName: null == displayAppName ? _self.displayAppName : displayAppName // ignore: cast_nullable_to_non_nullable
as String,preferredTone: null == preferredTone ? _self.preferredTone : preferredTone // ignore: cast_nullable_to_non_nullable
as RocTone,englishVariant: null == englishVariant ? _self.englishVariant : englishVariant // ignore: cast_nullable_to_non_nullable
as EnglishVariant,customStyleNote: freezed == customStyleNote ? _self.customStyleNote : customStyleNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppStyleProfile].
extension AppStyleProfilePatterns on AppStyleProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppStyleProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppStyleProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppStyleProfile value)  $default,){
final _that = this;
switch (_that) {
case _AppStyleProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppStyleProfile value)?  $default,){
final _that = this;
switch (_that) {
case _AppStyleProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String hostPackageId,  String displayAppName,  RocTone preferredTone,  EnglishVariant englishVariant,  String? customStyleNote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppStyleProfile() when $default != null:
return $default(_that.hostPackageId,_that.displayAppName,_that.preferredTone,_that.englishVariant,_that.customStyleNote);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String hostPackageId,  String displayAppName,  RocTone preferredTone,  EnglishVariant englishVariant,  String? customStyleNote)  $default,) {final _that = this;
switch (_that) {
case _AppStyleProfile():
return $default(_that.hostPackageId,_that.displayAppName,_that.preferredTone,_that.englishVariant,_that.customStyleNote);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String hostPackageId,  String displayAppName,  RocTone preferredTone,  EnglishVariant englishVariant,  String? customStyleNote)?  $default,) {final _that = this;
switch (_that) {
case _AppStyleProfile() when $default != null:
return $default(_that.hostPackageId,_that.displayAppName,_that.preferredTone,_that.englishVariant,_that.customStyleNote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppStyleProfile implements AppStyleProfile {
  const _AppStyleProfile({required this.hostPackageId, required this.displayAppName, required this.preferredTone, required this.englishVariant, this.customStyleNote});
  factory _AppStyleProfile.fromJson(Map<String, dynamic> json) => _$AppStyleProfileFromJson(json);

@override final  String hostPackageId;
@override final  String displayAppName;
@override final  RocTone preferredTone;
@override final  EnglishVariant englishVariant;
@override final  String? customStyleNote;

/// Create a copy of AppStyleProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppStyleProfileCopyWith<_AppStyleProfile> get copyWith => __$AppStyleProfileCopyWithImpl<_AppStyleProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppStyleProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppStyleProfile&&(identical(other.hostPackageId, hostPackageId) || other.hostPackageId == hostPackageId)&&(identical(other.displayAppName, displayAppName) || other.displayAppName == displayAppName)&&(identical(other.preferredTone, preferredTone) || other.preferredTone == preferredTone)&&(identical(other.englishVariant, englishVariant) || other.englishVariant == englishVariant)&&(identical(other.customStyleNote, customStyleNote) || other.customStyleNote == customStyleNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hostPackageId,displayAppName,preferredTone,englishVariant,customStyleNote);
}

@override
String toString() {
    return 'AppStyleProfile(hostPackageId: $hostPackageId, displayAppName: $displayAppName, preferredTone: $preferredTone, englishVariant: $englishVariant, customStyleNote: $customStyleNote)';
}


}

/// @nodoc
abstract mixin class _$AppStyleProfileCopyWith<$Res> implements $AppStyleProfileCopyWith<$Res> {
  factory _$AppStyleProfileCopyWith(_AppStyleProfile value, $Res Function(_AppStyleProfile) _then) = __$AppStyleProfileCopyWithImpl;
@override @useResult
$Res call({
 String hostPackageId, String displayAppName, RocTone preferredTone, EnglishVariant englishVariant, String? customStyleNote
});




}
/// @nodoc
class __$AppStyleProfileCopyWithImpl<$Res>
    implements _$AppStyleProfileCopyWith<$Res> {
  __$AppStyleProfileCopyWithImpl(this._self, this._then);

  final _AppStyleProfile _self;
  final $Res Function(_AppStyleProfile) _then;

/// Create a copy of AppStyleProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hostPackageId = null,Object? displayAppName = null,Object? preferredTone = null,Object? englishVariant = null,Object? customStyleNote = freezed,}) {
  return _then(_AppStyleProfile(
hostPackageId: null == hostPackageId ? _self.hostPackageId : hostPackageId // ignore: cast_nullable_to_non_nullable
as String,displayAppName: null == displayAppName ? _self.displayAppName : displayAppName // ignore: cast_nullable_to_non_nullable
as String,preferredTone: null == preferredTone ? _self.preferredTone : preferredTone // ignore: cast_nullable_to_non_nullable
as RocTone,englishVariant: null == englishVariant ? _self.englishVariant : englishVariant // ignore: cast_nullable_to_non_nullable
as EnglishVariant,customStyleNote: freezed == customStyleNote ? _self.customStyleNote : customStyleNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MemoryContext {

 List<MatchedVocabularyCue> get vocabularyMatches; List<TriggeredSnippet> get triggeredSnippets; List<LearnedPatternRule> get patternRules; AppStyleProfile? get appStyle; int get estimatedTokens; int get retrievalLatencyMicros;
/// Create a copy of MemoryContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryContextCopyWith<MemoryContext> get copyWith => _$MemoryContextCopyWithImpl<MemoryContext>(this as MemoryContext, _$identity);

  /// Serializes this MemoryContext to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MemoryContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoryContext&&const DeepCollectionEquality().equals(other.vocabularyMatches, _this.vocabularyMatches)&&const DeepCollectionEquality().equals(other.triggeredSnippets, _this.triggeredSnippets)&&const DeepCollectionEquality().equals(other.patternRules, _this.patternRules)&&(identical(other.appStyle, _this.appStyle) || other.appStyle == _this.appStyle)&&(identical(other.estimatedTokens, _this.estimatedTokens) || other.estimatedTokens == _this.estimatedTokens)&&(identical(other.retrievalLatencyMicros, _this.retrievalLatencyMicros) || other.retrievalLatencyMicros == _this.retrievalLatencyMicros));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MemoryContext;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.vocabularyMatches),const DeepCollectionEquality().hash(_this.triggeredSnippets),const DeepCollectionEquality().hash(_this.patternRules),_this.appStyle,_this.estimatedTokens,_this.retrievalLatencyMicros);
}

@override
String toString() {
  final _this = this as MemoryContext;
  return 'MemoryContext(vocabularyMatches: ${_this.vocabularyMatches}, triggeredSnippets: ${_this.triggeredSnippets}, patternRules: ${_this.patternRules}, appStyle: ${_this.appStyle}, estimatedTokens: ${_this.estimatedTokens}, retrievalLatencyMicros: ${_this.retrievalLatencyMicros})';
}


}

/// @nodoc
abstract mixin class $MemoryContextCopyWith<$Res>  {
  factory $MemoryContextCopyWith(MemoryContext value, $Res Function(MemoryContext) _then) = _$MemoryContextCopyWithImpl;
@useResult
$Res call({
 List<MatchedVocabularyCue> vocabularyMatches, List<TriggeredSnippet> triggeredSnippets, List<LearnedPatternRule> patternRules, AppStyleProfile? appStyle, int estimatedTokens, int retrievalLatencyMicros
});


$AppStyleProfileCopyWith<$Res>? get appStyle;

}
/// @nodoc
class _$MemoryContextCopyWithImpl<$Res>
    implements $MemoryContextCopyWith<$Res> {
  _$MemoryContextCopyWithImpl(this._self, this._then);

  final MemoryContext _self;
  final $Res Function(MemoryContext) _then;

/// Create a copy of MemoryContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vocabularyMatches = null,Object? triggeredSnippets = null,Object? patternRules = null,Object? appStyle = freezed,Object? estimatedTokens = null,Object? retrievalLatencyMicros = null,}) {
  return _then(MemoryContext(
vocabularyMatches: null == vocabularyMatches ? _self.vocabularyMatches : vocabularyMatches // ignore: cast_nullable_to_non_nullable
as List<MatchedVocabularyCue>,triggeredSnippets: null == triggeredSnippets ? _self.triggeredSnippets : triggeredSnippets // ignore: cast_nullable_to_non_nullable
as List<TriggeredSnippet>,patternRules: null == patternRules ? _self.patternRules : patternRules // ignore: cast_nullable_to_non_nullable
as List<LearnedPatternRule>,appStyle: freezed == appStyle ? _self.appStyle : appStyle // ignore: cast_nullable_to_non_nullable
as AppStyleProfile?,estimatedTokens: null == estimatedTokens ? _self.estimatedTokens : estimatedTokens // ignore: cast_nullable_to_non_nullable
as int,retrievalLatencyMicros: null == retrievalLatencyMicros ? _self.retrievalLatencyMicros : retrievalLatencyMicros // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of MemoryContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppStyleProfileCopyWith<$Res>? get appStyle {
    if (_self.appStyle == null) {
    return null;
  }

  return $AppStyleProfileCopyWith<$Res>(_self.appStyle!, (value) {
    return _then(_self.copyWith(appStyle: value));
  });
}
}


/// Adds pattern-matching-related methods to [MemoryContext].
extension MemoryContextPatterns on MemoryContext {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemoryContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemoryContext() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemoryContext value)  $default,){
final _that = this;
switch (_that) {
case _MemoryContext():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemoryContext value)?  $default,){
final _that = this;
switch (_that) {
case _MemoryContext() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MatchedVocabularyCue> vocabularyMatches,  List<TriggeredSnippet> triggeredSnippets,  List<LearnedPatternRule> patternRules,  AppStyleProfile? appStyle,  int estimatedTokens,  int retrievalLatencyMicros)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemoryContext() when $default != null:
return $default(_that.vocabularyMatches,_that.triggeredSnippets,_that.patternRules,_that.appStyle,_that.estimatedTokens,_that.retrievalLatencyMicros);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MatchedVocabularyCue> vocabularyMatches,  List<TriggeredSnippet> triggeredSnippets,  List<LearnedPatternRule> patternRules,  AppStyleProfile? appStyle,  int estimatedTokens,  int retrievalLatencyMicros)  $default,) {final _that = this;
switch (_that) {
case _MemoryContext():
return $default(_that.vocabularyMatches,_that.triggeredSnippets,_that.patternRules,_that.appStyle,_that.estimatedTokens,_that.retrievalLatencyMicros);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MatchedVocabularyCue> vocabularyMatches,  List<TriggeredSnippet> triggeredSnippets,  List<LearnedPatternRule> patternRules,  AppStyleProfile? appStyle,  int estimatedTokens,  int retrievalLatencyMicros)?  $default,) {final _that = this;
switch (_that) {
case _MemoryContext() when $default != null:
return $default(_that.vocabularyMatches,_that.triggeredSnippets,_that.patternRules,_that.appStyle,_that.estimatedTokens,_that.retrievalLatencyMicros);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MemoryContext extends MemoryContext {
  const _MemoryContext({ List<MatchedVocabularyCue> vocabularyMatches = const <MatchedVocabularyCue>[],  List<TriggeredSnippet> triggeredSnippets = const <TriggeredSnippet>[],  List<LearnedPatternRule> patternRules = const <LearnedPatternRule>[], this.appStyle, this.estimatedTokens = 0, this.retrievalLatencyMicros = 0}): _vocabularyMatches = vocabularyMatches,_triggeredSnippets = triggeredSnippets,_patternRules = patternRules,super._();
  factory _MemoryContext.fromJson(Map<String, dynamic> json) => _$MemoryContextFromJson(json);

 final  List<MatchedVocabularyCue> _vocabularyMatches;
@override@JsonKey() List<MatchedVocabularyCue> get vocabularyMatches {
  if (_vocabularyMatches is EqualUnmodifiableListView) return _vocabularyMatches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_vocabularyMatches);
}

 final  List<TriggeredSnippet> _triggeredSnippets;
@override@JsonKey() List<TriggeredSnippet> get triggeredSnippets {
  if (_triggeredSnippets is EqualUnmodifiableListView) return _triggeredSnippets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_triggeredSnippets);
}

 final  List<LearnedPatternRule> _patternRules;
@override@JsonKey() List<LearnedPatternRule> get patternRules {
  if (_patternRules is EqualUnmodifiableListView) return _patternRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_patternRules);
}

@override final  AppStyleProfile? appStyle;
@override@JsonKey() final  int estimatedTokens;
@override@JsonKey() final  int retrievalLatencyMicros;

/// Create a copy of MemoryContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemoryContextCopyWith<_MemoryContext> get copyWith => __$MemoryContextCopyWithImpl<_MemoryContext>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemoryContextToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemoryContext&&const DeepCollectionEquality().equals(other.vocabularyMatches, _vocabularyMatches)&&const DeepCollectionEquality().equals(other.triggeredSnippets, _triggeredSnippets)&&const DeepCollectionEquality().equals(other.patternRules, _patternRules)&&(identical(other.appStyle, appStyle) || other.appStyle == appStyle)&&(identical(other.estimatedTokens, estimatedTokens) || other.estimatedTokens == estimatedTokens)&&(identical(other.retrievalLatencyMicros, retrievalLatencyMicros) || other.retrievalLatencyMicros == retrievalLatencyMicros));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_vocabularyMatches),const DeepCollectionEquality().hash(_triggeredSnippets),const DeepCollectionEquality().hash(_patternRules),appStyle,estimatedTokens,retrievalLatencyMicros);
}

@override
String toString() {
    return 'MemoryContext(vocabularyMatches: $vocabularyMatches, triggeredSnippets: $triggeredSnippets, patternRules: $patternRules, appStyle: $appStyle, estimatedTokens: $estimatedTokens, retrievalLatencyMicros: $retrievalLatencyMicros)';
}


}

/// @nodoc
abstract mixin class _$MemoryContextCopyWith<$Res> implements $MemoryContextCopyWith<$Res> {
  factory _$MemoryContextCopyWith(_MemoryContext value, $Res Function(_MemoryContext) _then) = __$MemoryContextCopyWithImpl;
@override @useResult
$Res call({
 List<MatchedVocabularyCue> vocabularyMatches, List<TriggeredSnippet> triggeredSnippets, List<LearnedPatternRule> patternRules, AppStyleProfile? appStyle, int estimatedTokens, int retrievalLatencyMicros
});


@override $AppStyleProfileCopyWith<$Res>? get appStyle;

}
/// @nodoc
class __$MemoryContextCopyWithImpl<$Res>
    implements _$MemoryContextCopyWith<$Res> {
  __$MemoryContextCopyWithImpl(this._self, this._then);

  final _MemoryContext _self;
  final $Res Function(_MemoryContext) _then;

/// Create a copy of MemoryContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vocabularyMatches = null,Object? triggeredSnippets = null,Object? patternRules = null,Object? appStyle = freezed,Object? estimatedTokens = null,Object? retrievalLatencyMicros = null,}) {
  return _then(_MemoryContext(
vocabularyMatches: null == vocabularyMatches ? _self._vocabularyMatches : vocabularyMatches // ignore: cast_nullable_to_non_nullable
as List<MatchedVocabularyCue>,triggeredSnippets: null == triggeredSnippets ? _self._triggeredSnippets : triggeredSnippets // ignore: cast_nullable_to_non_nullable
as List<TriggeredSnippet>,patternRules: null == patternRules ? _self._patternRules : patternRules // ignore: cast_nullable_to_non_nullable
as List<LearnedPatternRule>,appStyle: freezed == appStyle ? _self.appStyle : appStyle // ignore: cast_nullable_to_non_nullable
as AppStyleProfile?,estimatedTokens: null == estimatedTokens ? _self.estimatedTokens : estimatedTokens // ignore: cast_nullable_to_non_nullable
as int,retrievalLatencyMicros: null == retrievalLatencyMicros ? _self.retrievalLatencyMicros : retrievalLatencyMicros // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of MemoryContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppStyleProfileCopyWith<$Res>? get appStyle {
    if (_self.appStyle == null) {
    return null;
  }

  return $AppStyleProfileCopyWith<$Res>(_self.appStyle!, (value) {
    return _then(_self.copyWith(appStyle: value));
  });
}
}

// dart format on
