// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      grade: (json['grade'] as num).toInt(),
      majorTag: json['majorTag'] as String?,
      competitivenessScore: (json['competitivenessScore'] as num?)?.toInt(),
      homeZip: json['homeZip'] as String?,
      travelRadiusKm: (json['travelRadiusKm'] as num?)?.toInt() ?? 25,
      schoolType: json['schoolType'] as String,
      currentGpa: (json['currentGpa'] as num?)?.toDouble(),
      targetColleges: (json['targetColleges'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'name': instance.name,
      'grade': instance.grade,
      'majorTag': instance.majorTag,
      'competitivenessScore': instance.competitivenessScore,
      'homeZip': instance.homeZip,
      'travelRadiusKm': instance.travelRadiusKm,
      'schoolType': instance.schoolType,
      'currentGpa': instance.currentGpa,
      'targetColleges': instance.targetColleges,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
