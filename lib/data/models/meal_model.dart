import 'package:cloud_firestore/cloud_firestore.dart';

class MealModel {
  final String id;
  final String name;
  final String? description;
  final String category; // e.g. Segundo, Sopa, Postre, Refresco
  /// Precio base del plato (Ej: precio de "Solo Segundo", o precio a la carta para Sopa/Postre).
  final double basePrice;
  
  /// Costo adicional al combinar este plato con una Sopa. 
  /// (Aplica principalmente cuando category == 'Segundo').
  final double sopaExtraPrice;
  
  /// Costo adicional al combinar este plato con un Refresco.
  /// (Aplica principalmente cuando category == 'Segundo').
  final double refrescoExtraPrice;
  
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  MealModel({
    required this.id,
    required this.name,
    this.description,
    required this.category,
    required this.basePrice,
    this.sopaExtraPrice = 0.0,
    this.refrescoExtraPrice = 0.0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'base_price': basePrice,
      'sopa_extra_price': sopaExtraPrice,
      'refresco_extra_price': refrescoExtraPrice,
      'isActive': isActive,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  factory MealModel.fromMap(Map<String, dynamic> map, String id) {
    return MealModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'],
      category: map['category'] ?? '',
      basePrice: (map['base_price'] ?? 0.0).toDouble(),
      sopaExtraPrice: (map['sopa_extra_price'] ?? 0.0).toDouble(),
      refrescoExtraPrice: (map['refresco_extra_price'] ?? 0.0).toDouble(),
      isActive: map['isActive'] ?? true,
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  MealModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? basePrice,
    double? sopaExtraPrice,
    double? refrescoExtraPrice,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MealModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      basePrice: basePrice ?? this.basePrice,
      sopaExtraPrice: sopaExtraPrice ?? this.sopaExtraPrice,
      refrescoExtraPrice: refrescoExtraPrice ?? this.refrescoExtraPrice,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
