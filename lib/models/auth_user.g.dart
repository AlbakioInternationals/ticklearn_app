// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthUser _$AuthUserFromJson(Map<String, dynamic> json) => AuthUser(
  email: json['email'] as String,
  username: json['username'] as String,
  roles: (json['roles'] as List<dynamic>).map((e) => e as String).toList(),
  sessionToken: json['sessionToken'] as String,
);

Map<String, dynamic> _$AuthUserToJson(AuthUser instance) => <String, dynamic>{
  'email': instance.email,
  'username': instance.username,
  'roles': instance.roles,
  'sessionToken': instance.sessionToken,
};
