class MutationState {
  const MutationState({this.loading = false, this.error, this.message});

  final bool loading;
  final String? error;
  final String? message;

  static const initial = MutationState();
}
