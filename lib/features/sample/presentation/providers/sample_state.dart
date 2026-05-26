import 'package:freezed_annotation/freezed_annotation.dart';

part 'sample_state.freezed.dart';

@freezed
class SampleState with _$SampleState {
  const factory SampleState({
    @Default(false) bool isLoading,
    @Default(<String>[]) List<String> items,
    String? error,
  }) = _SampleState;
}
