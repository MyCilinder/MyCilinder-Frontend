// modelos de auth segun openapi

// registro
class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    required this.displayName,
  });

  final String email;
  final String password;
  final String displayName;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'displayName': displayName,
      };
}

// confirmar codigo
class ConfirmRequest {
  const ConfirmRequest({required this.email, required this.code});

  final String email;
  final String code;

  Map<String, dynamic> toJson() => {'email': email, 'code': code};
}

// reenviar codigo
class ResendCodeRequest {
  const ResendCodeRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => {'email': email};
}

// login
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

// tokens del login
class TokenSet {
  const TokenSet({
    required this.accessToken,
    required this.idToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.tokenType,
  });

  final String accessToken;
  final String idToken;
  final String refreshToken;
  final int expiresIn;
  final String tokenType;

  factory TokenSet.fromJson(Map<String, dynamic> json) {
    return TokenSet(
      accessToken: json['accessToken'] as String,
      idToken: json['idToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresIn: json['expiresIn'] as int? ?? 3600,
      tokenType: json['tokenType'] as String? ?? 'Bearer',
    );
  }
}

// renovar token
class RefreshRequest {
  const RefreshRequest({required this.refreshToken});

  final String refreshToken;

  Map<String, dynamic> toJson() => {'refreshToken': refreshToken};
}

// tokens renovados sin refresh
class RefreshedTokenSet {
  const RefreshedTokenSet({
    required this.accessToken,
    required this.idToken,
    required this.expiresIn,
    required this.tokenType,
  });

  final String accessToken;
  final String idToken;
  final int expiresIn;
  final String tokenType;

  factory RefreshedTokenSet.fromJson(Map<String, dynamic> json) {
    return RefreshedTokenSet(
      accessToken: json['accessToken'] as String,
      idToken: json['idToken'] as String,
      expiresIn: json['expiresIn'] as int? ?? 3600,
      tokenType: json['tokenType'] as String? ?? 'Bearer',
    );
  }
}

// cerrar sesion
class LogoutRequest {
  const LogoutRequest({required this.refreshToken});

  final String refreshToken;

  Map<String, dynamic> toJson() => {'refreshToken': refreshToken};
}

// cambiar nombre
class UpdateProfileRequest {
  const UpdateProfileRequest({required this.displayName});

  final String displayName;

  Map<String, dynamic> toJson() => {'displayName': displayName};
}
