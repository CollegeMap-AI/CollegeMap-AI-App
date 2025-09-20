// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'college_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CollegeModel _$CollegeModelFromJson(Map<String, dynamic> json) => CollegeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      shortName: json['shortName'] as String?,
      stateCode: json['stateCode'] as String?,
      city: json['city'] as String?,
      type: json['type'] as String,
      competitivenessTier: json['competitivenessTier'] as String,
      acceptanceRate: (json['acceptanceRate'] as num?)?.toDouble(),
      averageGpa: (json['averageGpa'] as num?)?.toDouble(),
      satRangeLow: (json['satRangeLow'] as num?)?.toInt(),
      satRangeHigh: (json['satRangeHigh'] as num?)?.toInt(),
      actRangeLow: (json['actRangeLow'] as num?)?.toInt(),
      actRangeHigh: (json['actRangeHigh'] as num?)?.toInt(),
      tuitionInState: (json['tuitionInState'] as num?)?.toInt(),
      tuitionOutState: (json['tuitionOutState'] as num?)?.toInt(),
      requirementsJson: json['requirementsJson'] as Map<String, dynamic>?,
      preferredEcsJson: json['preferredEcsJson'] as Map<String, dynamic>?,
      websiteUrl: json['websiteUrl'] as String?,
      admissionsUrl: json['admissionsUrl'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$CollegeModelToJson(CollegeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'shortName': instance.shortName,
      'stateCode': instance.stateCode,
      'city': instance.city,
      'type': instance.type,
      'competitivenessTier': instance.competitivenessTier,
      'acceptanceRate': instance.acceptanceRate,
      'averageGpa': instance.averageGpa,
      'satRangeLow': instance.satRangeLow,
      'satRangeHigh': instance.satRangeHigh,
      'actRangeLow': instance.actRangeLow,
      'actRangeHigh': instance.actRangeHigh,
      'tuitionInState': instance.tuitionInState,
      'tuitionOutState': instance.tuitionOutState,
      'requirementsJson': instance.requirementsJson,
      'preferredEcsJson': instance.preferredEcsJson,
      'websiteUrl': instance.websiteUrl,
      'admissionsUrl': instance.admissionsUrl,
      'isVerified': instance.isVerified,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
