class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final String? code;

  const ApiResponse({
    required this.success,
    this.data,
    this.error,
    this.code,
  });

  factory ApiResponse.ok(T data) => ApiResponse(success: true, data: data);

  factory ApiResponse.err(String error, {String? code}) =>
      ApiResponse(success: false, error: error, code: code);

  bool get hasData => success && data != null;
}
