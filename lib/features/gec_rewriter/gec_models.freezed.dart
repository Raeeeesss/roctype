// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gec_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PolishRequest {

 String get rawSpokenText; RocTone get requestedTone; String? get hostAppPackage; EnglishVariant get englishVariant; bool get allowSlm; bool get useAppMemoryToneIfUnset; PrivacyDecision get privacy;
/// Create a copy of PolishRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PolishRequestCopyWith<PolishRequest> get copyWith => _$PolishRequestCopyWithImpl<PolishRequest>(this as PolishRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PolishRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PolishRequest&&(identical(other.rawSpokenText, _this.rawSpokenText) || other.rawSpokenText == _this.rawSpokenText)&&(identical(other.requestedTone, _this.requestedTone) || other.requestedTone == _this.requestedTone)&&(identical(other.hostAppPackage, _this.hostAppPackage) || other.hostAppPackage == _this.hostAppPackage)&&(identical(other.englishVariant, _this.englishVariant) || other.englishVariant == _this.englishVariant)&&(identical(other.allowSlm, _this.allowSlm) || other.allowSlm == _this.allowSlm)&&(identical(other.useAppMemoryToneIfUnset, _this.useAppMemoryToneIfUnset) || other.useAppMemoryToneIfUnset == _this.useAppMemoryToneIfUnset)&&(identical(other.privacy, _this.privacy) || other.privacy == _this.privacy));
}


@override
int get hashCode {
  final _this = this as PolishRequest;
  return Object.hash(runtimeType,_this.rawSpokenText,_this.requestedTone,_this.hostAppPackage,_this.englishVariant,_this.allowSlm,_this.useAppMemoryToneIfUnset,_this.privacy);
}

@override
String toString() {
  final _this = this as PolishRequest;
  return 'PolishRequest(rawSpokenText: ${_this.rawSpokenText}, requestedTone: ${_this.requestedTone}, hostAppPackage: ${_this.hostAppPackage}, englishVariant: ${_this.englishVariant}, allowSlm: ${_this.allowSlm}, useAppMemoryToneIfUnset: ${_this.useAppMemoryToneIfUnset}, privacy: ${_this.privacy})';
}


}

/// @nodoc
abstract mixin class $PolishRequestCopyWith<$Res>  {
  factory $PolishRequestCopyWith(PolishRequest value, $Res Function(PolishRequest) _then) = _$PolishRequestCopyWithImpl;
@useResult
$Res call({
 String rawSpokenText, RocTone requestedTone, String? hostAppPackage, EnglishVariant englishVariant, bool allowSlm, bool useAppMemoryToneIfUnset, PrivacyDecision privacy
});




}
/// @nodoc
class _$PolishRequestCopyWithImpl<$Res>
    implements $PolishRequestCopyWith<$Res> {
  _$PolishRequestCopyWithImpl(this._self, this._then);

  final PolishRequest _self;
  final $Res Function(PolishRequest) _then;

/// Create a copy of PolishRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rawSpokenText = null,Object? requestedTone = null,Object? hostAppPackage = freezed,Object? englishVariant = null,Object? allowSlm = null,Object? useAppMemoryToneIfUnset = null,Object? privacy = null,}) {
  return _then(PolishRequest(
rawSpokenText: null == rawSpokenText ? _self.rawSpokenText : rawSpokenText // ignore: cast_nullable_to_non_nullable
as String,requestedTone: null == requestedTone ? _self.requestedTone : requestedTone // ignore: cast_nullable_to_non_nullable
as RocTone,hostAppPackage: freezed == hostAppPackage ? _self.hostAppPackage : hostAppPackage // ignore: cast_nullable_to_non_nullable
as String?,englishVariant: null == englishVariant ? _self.englishVariant : englishVariant // ignore: cast_nullable_to_non_nullable
as EnglishVariant,allowSlm: null == allowSlm ? _self.allowSlm : allowSlm // ignore: cast_nullable_to_non_nullable
as bool,useAppMemoryToneIfUnset: null == useAppMemoryToneIfUnset ? _self.useAppMemoryToneIfUnset : useAppMemoryToneIfUnset // ignore: cast_nullable_to_non_nullable
as bool,privacy: null == privacy ? _self.privacy : privacy // ignore: cast_nullable_to_non_nullable
as PrivacyDecision,
  ));
}

}


/// Adds pattern-matching-related methods to [PolishRequest].
extension PolishRequestPatterns on PolishRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PolishRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PolishRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PolishRequest value)  $default,){
final _that = this;
switch (_that) {
case _PolishRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PolishRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PolishRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String rawSpokenText,  RocTone requestedTone,  String? hostAppPackage,  EnglishVariant englishVariant,  bool allowSlm,  bool useAppMemoryToneIfUnset,  PrivacyDecision privacy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PolishRequest() when $default != null:
return $default(_that.rawSpokenText,_that.requestedTone,_that.hostAppPackage,_that.englishVariant,_that.allowSlm,_that.useAppMemoryToneIfUnset,_that.privacy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String rawSpokenText,  RocTone requestedTone,  String? hostAppPackage,  EnglishVariant englishVariant,  bool allowSlm,  bool useAppMemoryToneIfUnset,  PrivacyDecision privacy)  $default,) {final _that = this;
switch (_that) {
case _PolishRequest():
return $default(_that.rawSpokenText,_that.requestedTone,_that.hostAppPackage,_that.englishVariant,_that.allowSlm,_that.useAppMemoryToneIfUnset,_that.privacy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String rawSpokenText,  RocTone requestedTone,  String? hostAppPackage,  EnglishVariant englishVariant,  bool allowSlm,  bool useAppMemoryToneIfUnset,  PrivacyDecision privacy)?  $default,) {final _that = this;
switch (_that) {
case _PolishRequest() when $default != null:
return $default(_that.rawSpokenText,_that.requestedTone,_that.hostAppPackage,_that.englishVariant,_that.allowSlm,_that.useAppMemoryToneIfUnset,_that.privacy);case _:
  return null;

}
}

}

/// @nodoc


class _PolishRequest implements PolishRequest {
  const _PolishRequest({required this.rawSpokenText, this.requestedTone = RocTone.executive, this.hostAppPackage, this.englishVariant = EnglishVariant.enIn, this.allowSlm = true, this.useAppMemoryToneIfUnset = false, this.privacy = PrivacyDecision.standardAllowed});
  

@override final  String rawSpokenText;
@override@JsonKey() final  RocTone requestedTone;
@override final  String? hostAppPackage;
@override@JsonKey() final  EnglishVariant englishVariant;
@override@JsonKey() final  bool allowSlm;
@override@JsonKey() final  bool useAppMemoryToneIfUnset;
@override@JsonKey() final  PrivacyDecision privacy;

/// Create a copy of PolishRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PolishRequestCopyWith<_PolishRequest> get copyWith => __$PolishRequestCopyWithImpl<_PolishRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PolishRequest&&(identical(other.rawSpokenText, rawSpokenText) || other.rawSpokenText == rawSpokenText)&&(identical(other.requestedTone, requestedTone) || other.requestedTone == requestedTone)&&(identical(other.hostAppPackage, hostAppPackage) || other.hostAppPackage == hostAppPackage)&&(identical(other.englishVariant, englishVariant) || other.englishVariant == englishVariant)&&(identical(other.allowSlm, allowSlm) || other.allowSlm == allowSlm)&&(identical(other.useAppMemoryToneIfUnset, useAppMemoryToneIfUnset) || other.useAppMemoryToneIfUnset == useAppMemoryToneIfUnset)&&(identical(other.privacy, privacy) || other.privacy == privacy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,rawSpokenText,requestedTone,hostAppPackage,englishVariant,allowSlm,useAppMemoryToneIfUnset,privacy);
}

@override
String toString() {
    return 'PolishRequest(rawSpokenText: $rawSpokenText, requestedTone: $requestedTone, hostAppPackage: $hostAppPackage, englishVariant: $englishVariant, allowSlm: $allowSlm, useAppMemoryToneIfUnset: $useAppMemoryToneIfUnset, privacy: $privacy)';
}


}

/// @nodoc
abstract mixin class _$PolishRequestCopyWith<$Res> implements $PolishRequestCopyWith<$Res> {
  factory _$PolishRequestCopyWith(_PolishRequest value, $Res Function(_PolishRequest) _then) = __$PolishRequestCopyWithImpl;
@override @useResult
$Res call({
 String rawSpokenText, RocTone requestedTone, String? hostAppPackage, EnglishVariant englishVariant, bool allowSlm, bool useAppMemoryToneIfUnset, PrivacyDecision privacy
});




}
/// @nodoc
class __$PolishRequestCopyWithImpl<$Res>
    implements _$PolishRequestCopyWith<$Res> {
  __$PolishRequestCopyWithImpl(this._self, this._then);

  final _PolishRequest _self;
  final $Res Function(_PolishRequest) _then;

/// Create a copy of PolishRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rawSpokenText = null,Object? requestedTone = null,Object? hostAppPackage = freezed,Object? englishVariant = null,Object? allowSlm = null,Object? useAppMemoryToneIfUnset = null,Object? privacy = null,}) {
  return _then(_PolishRequest(
rawSpokenText: null == rawSpokenText ? _self.rawSpokenText : rawSpokenText // ignore: cast_nullable_to_non_nullable
as String,requestedTone: null == requestedTone ? _self.requestedTone : requestedTone // ignore: cast_nullable_to_non_nullable
as RocTone,hostAppPackage: freezed == hostAppPackage ? _self.hostAppPackage : hostAppPackage // ignore: cast_nullable_to_non_nullable
as String?,englishVariant: null == englishVariant ? _self.englishVariant : englishVariant // ignore: cast_nullable_to_non_nullable
as EnglishVariant,allowSlm: null == allowSlm ? _self.allowSlm : allowSlm // ignore: cast_nullable_to_non_nullable
as bool,useAppMemoryToneIfUnset: null == useAppMemoryToneIfUnset ? _self.useAppMemoryToneIfUnset : useAppMemoryToneIfUnset // ignore: cast_nullable_to_non_nullable
as bool,privacy: null == privacy ? _self.privacy : privacy // ignore: cast_nullable_to_non_nullable
as PrivacyDecision,
  ));
}


}

/// @nodoc
mixin _$PolishResult {

 String get rawSpokenText; String get preCleanedText; String get polishedText; RocTone get appliedTone; MemoryContext get memoryContext; SlmBackendUsed get backendUsed; int get latencyMs; bool get wasChatbotGuardTriggered; String? get historyRecordId;
/// Create a copy of PolishResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PolishResultCopyWith<PolishResult> get copyWith => _$PolishResultCopyWithImpl<PolishResult>(this as PolishResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PolishResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PolishResult&&(identical(other.rawSpokenText, _this.rawSpokenText) || other.rawSpokenText == _this.rawSpokenText)&&(identical(other.preCleanedText, _this.preCleanedText) || other.preCleanedText == _this.preCleanedText)&&(identical(other.polishedText, _this.polishedText) || other.polishedText == _this.polishedText)&&(identical(other.appliedTone, _this.appliedTone) || other.appliedTone == _this.appliedTone)&&(identical(other.memoryContext, _this.memoryContext) || other.memoryContext == _this.memoryContext)&&(identical(other.backendUsed, _this.backendUsed) || other.backendUsed == _this.backendUsed)&&(identical(other.latencyMs, _this.latencyMs) || other.latencyMs == _this.latencyMs)&&(identical(other.wasChatbotGuardTriggered, _this.wasChatbotGuardTriggered) || other.wasChatbotGuardTriggered == _this.wasChatbotGuardTriggered)&&(identical(other.historyRecordId, _this.historyRecordId) || other.historyRecordId == _this.historyRecordId));
}


@override
int get hashCode {
  final _this = this as PolishResult;
  return Object.hash(runtimeType,_this.rawSpokenText,_this.preCleanedText,_this.polishedText,_this.appliedTone,_this.memoryContext,_this.backendUsed,_this.latencyMs,_this.wasChatbotGuardTriggered,_this.historyRecordId);
}

@override
String toString() {
  final _this = this as PolishResult;
  return 'PolishResult(rawSpokenText: ${_this.rawSpokenText}, preCleanedText: ${_this.preCleanedText}, polishedText: ${_this.polishedText}, appliedTone: ${_this.appliedTone}, memoryContext: ${_this.memoryContext}, backendUsed: ${_this.backendUsed}, latencyMs: ${_this.latencyMs}, wasChatbotGuardTriggered: ${_this.wasChatbotGuardTriggered}, historyRecordId: ${_this.historyRecordId})';
}


}

/// @nodoc
abstract mixin class $PolishResultCopyWith<$Res>  {
  factory $PolishResultCopyWith(PolishResult value, $Res Function(PolishResult) _then) = _$PolishResultCopyWithImpl;
@useResult
$Res call({
 String rawSpokenText, String preCleanedText, String polishedText, RocTone appliedTone, MemoryContext memoryContext, SlmBackendUsed backendUsed, int latencyMs, bool wasChatbotGuardTriggered, String? historyRecordId
});


$MemoryContextCopyWith<$Res> get memoryContext;

}
/// @nodoc
class _$PolishResultCopyWithImpl<$Res>
    implements $PolishResultCopyWith<$Res> {
  _$PolishResultCopyWithImpl(this._self, this._then);

  final PolishResult _self;
  final $Res Function(PolishResult) _then;

/// Create a copy of PolishResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rawSpokenText = null,Object? preCleanedText = null,Object? polishedText = null,Object? appliedTone = null,Object? memoryContext = null,Object? backendUsed = null,Object? latencyMs = null,Object? wasChatbotGuardTriggered = null,Object? historyRecordId = freezed,}) {
  return _then(PolishResult(
rawSpokenText: null == rawSpokenText ? _self.rawSpokenText : rawSpokenText // ignore: cast_nullable_to_non_nullable
as String,preCleanedText: null == preCleanedText ? _self.preCleanedText : preCleanedText // ignore: cast_nullable_to_non_nullable
as String,polishedText: null == polishedText ? _self.polishedText : polishedText // ignore: cast_nullable_to_non_nullable
as String,appliedTone: null == appliedTone ? _self.appliedTone : appliedTone // ignore: cast_nullable_to_non_nullable
as RocTone,memoryContext: null == memoryContext ? _self.memoryContext : memoryContext // ignore: cast_nullable_to_non_nullable
as MemoryContext,backendUsed: null == backendUsed ? _self.backendUsed : backendUsed // ignore: cast_nullable_to_non_nullable
as SlmBackendUsed,latencyMs: null == latencyMs ? _self.latencyMs : latencyMs // ignore: cast_nullable_to_non_nullable
as int,wasChatbotGuardTriggered: null == wasChatbotGuardTriggered ? _self.wasChatbotGuardTriggered : wasChatbotGuardTriggered // ignore: cast_nullable_to_non_nullable
as bool,historyRecordId: freezed == historyRecordId ? _self.historyRecordId : historyRecordId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PolishResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemoryContextCopyWith<$Res> get memoryContext {
  
  return $MemoryContextCopyWith<$Res>(_self.memoryContext, (value) {
    return _then(_self.copyWith(memoryContext: value));
  });
}
}


/// Adds pattern-matching-related methods to [PolishResult].
extension PolishResultPatterns on PolishResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PolishResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PolishResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PolishResult value)  $default,){
final _that = this;
switch (_that) {
case _PolishResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PolishResult value)?  $default,){
final _that = this;
switch (_that) {
case _PolishResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String rawSpokenText,  String preCleanedText,  String polishedText,  RocTone appliedTone,  MemoryContext memoryContext,  SlmBackendUsed backendUsed,  int latencyMs,  bool wasChatbotGuardTriggered,  String? historyRecordId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PolishResult() when $default != null:
return $default(_that.rawSpokenText,_that.preCleanedText,_that.polishedText,_that.appliedTone,_that.memoryContext,_that.backendUsed,_that.latencyMs,_that.wasChatbotGuardTriggered,_that.historyRecordId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String rawSpokenText,  String preCleanedText,  String polishedText,  RocTone appliedTone,  MemoryContext memoryContext,  SlmBackendUsed backendUsed,  int latencyMs,  bool wasChatbotGuardTriggered,  String? historyRecordId)  $default,) {final _that = this;
switch (_that) {
case _PolishResult():
return $default(_that.rawSpokenText,_that.preCleanedText,_that.polishedText,_that.appliedTone,_that.memoryContext,_that.backendUsed,_that.latencyMs,_that.wasChatbotGuardTriggered,_that.historyRecordId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String rawSpokenText,  String preCleanedText,  String polishedText,  RocTone appliedTone,  MemoryContext memoryContext,  SlmBackendUsed backendUsed,  int latencyMs,  bool wasChatbotGuardTriggered,  String? historyRecordId)?  $default,) {final _that = this;
switch (_that) {
case _PolishResult() when $default != null:
return $default(_that.rawSpokenText,_that.preCleanedText,_that.polishedText,_that.appliedTone,_that.memoryContext,_that.backendUsed,_that.latencyMs,_that.wasChatbotGuardTriggered,_that.historyRecordId);case _:
  return null;

}
}

}

/// @nodoc


class _PolishResult implements PolishResult {
  const _PolishResult({required this.rawSpokenText, required this.preCleanedText, required this.polishedText, required this.appliedTone, required this.memoryContext, required this.backendUsed, required this.latencyMs, this.wasChatbotGuardTriggered = false, this.historyRecordId});
  

@override final  String rawSpokenText;
@override final  String preCleanedText;
@override final  String polishedText;
@override final  RocTone appliedTone;
@override final  MemoryContext memoryContext;
@override final  SlmBackendUsed backendUsed;
@override final  int latencyMs;
@override@JsonKey() final  bool wasChatbotGuardTriggered;
@override final  String? historyRecordId;

/// Create a copy of PolishResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PolishResultCopyWith<_PolishResult> get copyWith => __$PolishResultCopyWithImpl<_PolishResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PolishResult&&(identical(other.rawSpokenText, rawSpokenText) || other.rawSpokenText == rawSpokenText)&&(identical(other.preCleanedText, preCleanedText) || other.preCleanedText == preCleanedText)&&(identical(other.polishedText, polishedText) || other.polishedText == polishedText)&&(identical(other.appliedTone, appliedTone) || other.appliedTone == appliedTone)&&(identical(other.memoryContext, memoryContext) || other.memoryContext == memoryContext)&&(identical(other.backendUsed, backendUsed) || other.backendUsed == backendUsed)&&(identical(other.latencyMs, latencyMs) || other.latencyMs == latencyMs)&&(identical(other.wasChatbotGuardTriggered, wasChatbotGuardTriggered) || other.wasChatbotGuardTriggered == wasChatbotGuardTriggered)&&(identical(other.historyRecordId, historyRecordId) || other.historyRecordId == historyRecordId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,rawSpokenText,preCleanedText,polishedText,appliedTone,memoryContext,backendUsed,latencyMs,wasChatbotGuardTriggered,historyRecordId);
}

@override
String toString() {
    return 'PolishResult(rawSpokenText: $rawSpokenText, preCleanedText: $preCleanedText, polishedText: $polishedText, appliedTone: $appliedTone, memoryContext: $memoryContext, backendUsed: $backendUsed, latencyMs: $latencyMs, wasChatbotGuardTriggered: $wasChatbotGuardTriggered, historyRecordId: $historyRecordId)';
}


}

/// @nodoc
abstract mixin class _$PolishResultCopyWith<$Res> implements $PolishResultCopyWith<$Res> {
  factory _$PolishResultCopyWith(_PolishResult value, $Res Function(_PolishResult) _then) = __$PolishResultCopyWithImpl;
@override @useResult
$Res call({
 String rawSpokenText, String preCleanedText, String polishedText, RocTone appliedTone, MemoryContext memoryContext, SlmBackendUsed backendUsed, int latencyMs, bool wasChatbotGuardTriggered, String? historyRecordId
});


@override $MemoryContextCopyWith<$Res> get memoryContext;

}
/// @nodoc
class __$PolishResultCopyWithImpl<$Res>
    implements _$PolishResultCopyWith<$Res> {
  __$PolishResultCopyWithImpl(this._self, this._then);

  final _PolishResult _self;
  final $Res Function(_PolishResult) _then;

/// Create a copy of PolishResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rawSpokenText = null,Object? preCleanedText = null,Object? polishedText = null,Object? appliedTone = null,Object? memoryContext = null,Object? backendUsed = null,Object? latencyMs = null,Object? wasChatbotGuardTriggered = null,Object? historyRecordId = freezed,}) {
  return _then(_PolishResult(
rawSpokenText: null == rawSpokenText ? _self.rawSpokenText : rawSpokenText // ignore: cast_nullable_to_non_nullable
as String,preCleanedText: null == preCleanedText ? _self.preCleanedText : preCleanedText // ignore: cast_nullable_to_non_nullable
as String,polishedText: null == polishedText ? _self.polishedText : polishedText // ignore: cast_nullable_to_non_nullable
as String,appliedTone: null == appliedTone ? _self.appliedTone : appliedTone // ignore: cast_nullable_to_non_nullable
as RocTone,memoryContext: null == memoryContext ? _self.memoryContext : memoryContext // ignore: cast_nullable_to_non_nullable
as MemoryContext,backendUsed: null == backendUsed ? _self.backendUsed : backendUsed // ignore: cast_nullable_to_non_nullable
as SlmBackendUsed,latencyMs: null == latencyMs ? _self.latencyMs : latencyMs // ignore: cast_nullable_to_non_nullable
as int,wasChatbotGuardTriggered: null == wasChatbotGuardTriggered ? _self.wasChatbotGuardTriggered : wasChatbotGuardTriggered // ignore: cast_nullable_to_non_nullable
as bool,historyRecordId: freezed == historyRecordId ? _self.historyRecordId : historyRecordId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PolishResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MemoryContextCopyWith<$Res> get memoryContext {
  
  return $MemoryContextCopyWith<$Res>(_self.memoryContext, (value) {
    return _then(_self.copyWith(memoryContext: value));
  });
}
}

// dart format on
