import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'sample_state.dart';

part 'sample_provider.g.dart';

@riverpod
class Sample extends _$Sample {
  @override
  SampleState build() => const SampleState();

  Future<void> loadSamples() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      state = state.copyWith(
        isLoading: false,
        items: const ['Sample 1', 'Sample 2', 'Sample 3'],
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
