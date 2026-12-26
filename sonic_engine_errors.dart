class SonicEngineException implements Exception {
  const SonicEngineException(this.message,{this.cause});
  final String message; final Object? cause;
  @override String toString() => 'SonicEngineException: $message${cause == null ? '' : ' ($cause)'}';
}
