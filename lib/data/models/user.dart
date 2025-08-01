import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.avatar,
    this.role,
    this.creationAt,
    this.updatedAt,
    // Keep old fields for backward compatibility
    this.phoneNumber,
    this.address,
  });

  final int id; // Changed from String to int for Platzi API
  final String email;
  final String name;
  final String avatar; // Replaces profileImageUrl
  final String? role;
  final String? creationAt;
  final String? updatedAt;
  
  // Backward compatibility fields
  final String? phoneNumber;
  final String? address;

  // Convenience getters for backward compatibility
  String? get profileImageUrl => avatar.isNotEmpty ? avatar : null;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    int? id,
    String? email,
    String? name,
    String? avatar,
    String? role,
    String? creationAt,
    String? updatedAt,
    String? phoneNumber,
    String? address,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      creationAt: creationAt ?? this.creationAt,
      updatedAt: updatedAt ?? this.updatedAt,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        avatar,
        role,
        creationAt,
        updatedAt,
        phoneNumber,
        address,
      ];
}
