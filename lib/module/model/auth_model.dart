class AuthModel {
  AuthModel({
    this.status,
    this.message,
    this.token,
    this.expiresAt,
    this.user,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] != null && json['data'] is Map
        ? json['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    return AuthModel(
      status:    json['status']  as String?,
      message:   json['message'] as String?,
      token:     data['token']      as String?,
      expiresAt: data['expires_at'] as String?,
      user: data['user'] != null && data['user'] is Map
          ? User.fromJson(data['user'] as Map<String, dynamic>)
          : null,
    );
  }

  String? status;
  String? message;
  String? token;
  String? expiresAt;
  User?   user;

  bool get isSuccess => status == 'SUCCESS';  // ← getter must be here

  Map<String, dynamic> toJson() => {
    'status':     status,
    'message':    message,
    'token':      token,
    'expires_at': expiresAt,
    if (user != null) 'user': user!.toJson(),
  };
}

class User {
  User({
    this.id,
    this.name,
    this.username,
    this.email,
    this.phone,
    this.role,
    this.userCode,
    this.imgType,
    this.avatarUrl,
    this.status,
    this.lastLogin,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id:        json['id']         != null ? int.tryParse(json['id'].toString()) : null,
    name:      json['name']       as String?,
    username:  json['username']   as String?,
    email:     json['email']      as String?,
    phone:     json['phone']      as String?,
    role:      json['role']       != null ? int.tryParse(json['role'].toString()) : null,
    userCode:  json['user_code']  as String?,
    imgType:   json['img_type']   as String?,
    avatarUrl: json['avatar_url'] as String?,
    status:    json['status']     != null ? int.tryParse(json['status'].toString()) : null,
    lastLogin: json['last_login'] as String?,
  );

  int?    id;
  String? name;
  String? username;
  String? email;
  String? phone;
  int?    role;
  String? userCode;
  String? imgType;
  String? avatarUrl;
  int?    status;
  String? lastLogin;

  Map<String, dynamic> toJson() => {
    'id':         id,
    'name':       name,
    'username':   username,
    'email':      email,
    'phone':      phone,
    'role':       role,
    'user_code':  userCode,
    'img_type':   imgType,
    'avatar_url': avatarUrl,
    'status':     status,
    'last_login': lastLogin,
  };
}