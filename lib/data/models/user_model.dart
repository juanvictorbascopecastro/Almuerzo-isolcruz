import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? phoneNumber;
  final String? photoURL;
  final double totalDebt;
  final bool isActive;
  final bool hasAppAccess;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.phoneNumber,
    this.photoURL,
    this.totalDebt = 0.0,
    this.isActive = true,
    this.hasAppAccess = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap({bool isCreate = false}) {
    final map = {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'photoURL': photoURL,
      'total_debt': totalDebt,
      'isActive': isActive,
      'hasAppAccess': hasAppAccess,
      'updated_at': FieldValue.serverTimestamp(),
    };
    if (isCreate) {
      map['created_at'] = FieldValue.serverTimestamp();
    }
    return map;
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      phoneNumber: map['phoneNumber'],
      photoURL: map['photoURL'],
      totalDebt: (map['total_debt'] ?? 0.0).toDouble(),
      isActive: map['isActive'] ?? true,
      hasAppAccess: map['hasAppAccess'] ?? false,
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? photoURL,
    double? totalDebt,
    bool? isActive,
    bool? hasAppAccess,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoURL: photoURL ?? this.photoURL,
      totalDebt: totalDebt ?? this.totalDebt,
      isActive: isActive ?? this.isActive,
      hasAppAccess: hasAppAccess ?? this.hasAppAccess,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
