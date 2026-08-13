/// Matches backend error response:
/// {
///   "status"  : "ERROR",
///   "message" : "No account found with that username or email.",
///   "data"    : null           (or validation errors map)
/// }
class AuthErrorModel {
  AuthErrorModel({this.status, this.message, this.errors});

  factory AuthErrorModel.fromJson(Map<String, dynamic> json) {
    // Backend validation errors arrive under "data" as a map
    Map<String, dynamic>? errorsMap;
    if (json['data'] is Map) {
      errorsMap = json['data'] as Map<String, dynamic>;
    }

    return AuthErrorModel(
      status:  json['status']  as String?,
      message: json['message'] as String?,
      errors:  errorsMap,
    );
  }

  String? status;   // "ERROR"
  String? message;  // human-readable error
  Map<String, dynamic>? errors; // validation field errors, e.g. { "login": "..." }

  /// Returns the first validation error string, or falls back to [message].
  String get displayMessage {
    if (errors != null && errors!.isNotEmpty) {
      return errors!.values.first.toString();
    }
    return message ?? 'Something went wrong. Please try again.';
  }

  Map<String, dynamic> toJson() => {
    'status':  status,
    'message': message,
    'data':    errors,
  };
}