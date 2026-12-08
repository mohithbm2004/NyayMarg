enum SectionState { idle, loading, success, error }

class SectionData<T> {
  final SectionState state;
  final T? data;
  final String? errorMessage;

  const SectionData({
    this.state = SectionState.idle,
    this.data,
    this.errorMessage,
  });

  SectionData<T> copyWith({
    SectionState? state,
    T? data,
    String? errorMessage,
  }) =>
      SectionData<T>(
        state: state ?? this.state,
        data: data ?? this.data,
        errorMessage: errorMessage,
      );
}
