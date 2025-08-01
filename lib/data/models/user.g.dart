// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  id: (json['id'] as num).toInt(),
  email: json['email'] as String,
  name: json['name'] as String,
  avatar: json['avatar'] as String,
  role: json['role'] as String?,
  creationAt: json['creationAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  address: json['address'] as String?,
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'name': instance.name,
  'avatar': instance.avatar,
  'role': instance.role,
  'creationAt': instance.creationAt,
  'updatedAt': instance.updatedAt,
  'phoneNumber': instance.phoneNumber,
  'address': instance.address,
};
