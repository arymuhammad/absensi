
class UserDocCheckModel {
  final bool success;
  final String message;

  UserDocCheckModel({
    required this.success,
    required this.message,
  });

  factory UserDocCheckModel.fromJson(Map<String, dynamic> json) {
    return UserDocCheckModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
    };
  }
}
