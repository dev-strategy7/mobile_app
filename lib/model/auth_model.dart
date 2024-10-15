class AuthTokenModel {
  String? accessToken;
  int? expiresIn;
  String? tokenType;
  String? scope;
  String? refreshToken;
  String? idToken;

  AuthTokenModel(
      {this.accessToken,
        this.expiresIn,
        this.tokenType,
        this.scope,
        this.refreshToken,
        this.idToken});

  AuthTokenModel.fromJson(Map<String, dynamic> json) {
    accessToken = json['access_token'];
    expiresIn = json['expires_in'];
    tokenType = json['token_type'];
    scope = json['scope'];
    refreshToken = json['refresh_token'];
    idToken = json['id_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['access_token'] = accessToken;
    data['expires_in'] = expiresIn;
    data['token_type'] = tokenType;
    data['scope'] = scope;
    data['refresh_token'] = refreshToken;
    data['id_token'] = idToken;
    return data;
  }
}
