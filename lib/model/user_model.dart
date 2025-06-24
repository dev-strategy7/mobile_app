import 'package:hive/hive.dart';

part 'user_model.g.dart'; // Ensure this is the correct path to the generated file

@HiveType(typeId: 10)
class UserData {
  @HiveField(0)
  Data? data;

  UserData({this.data});

  UserData.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

@HiveType(typeId: 11)
class Data {
  @HiveField(0)
  String? name;

  @HiveField(1)
  String? email;

  @HiveField(2)
  String? fullName;

  @HiveField(3)
  List<Role>? roles;

  Data({this.name, this.email, this.fullName, this.roles});

  Data.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    fullName = json['full_name'];
    email = json['email'];
    if (json['roles'] != null) {
      roles = (json['roles'] as List)
          .map((roleJson) => Role.fromJson(roleJson))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['email'] = email;
    data['full_name'] = fullName;
    if (roles != null) {
      data['roles'] = roles!.map((role) => role.toJson()).toList();
    }
    return data;
  } // Add fullName if needed
}

@HiveType(typeId: 12)
class Role {
  @HiveField(0)
  String? name;

  @HiveField(1)
  String? role;

  Role({this.name, this.role});

  Role.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    role = json['role'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['role'] = role;
    return data;
  }
}
