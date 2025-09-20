import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'college_model.g.dart';

@JsonSerializable()
class CollegeModel extends Equatable {
  final String id;
  final String name;
  final String? shortName;
  final String? stateCode;
  final String? city;
  final String type; // public, private, community
  final String competitivenessTier;
  final double? acceptanceRate;
  final double? averageGpa;
  final int? satRangeLow;
  final int? satRangeHigh;
  final int? actRangeLow;
  final int? actRangeHigh;
  final int? tuitionInState;
  final int? tuitionOutState;
  final Map<String, dynamic>? requirementsJson;
  final Map<String, dynamic>? preferredEcsJson;
  final String? websiteUrl;
  final String? admissionsUrl;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CollegeModel({
    required this.id,
    required this.name,
    this.shortName,
    this.stateCode,
    this.city,
    required this.type,
    required this.competitivenessTier,
    this.acceptanceRate,
    this.averageGpa,
    this.satRangeLow,
    this.satRangeHigh,
    this.actRangeLow,
    this.actRangeHigh,
    this.tuitionInState,
    this.tuitionOutState,
    this.requirementsJson,
    this.preferredEcsJson,
    this.websiteUrl,
    this.admissionsUrl,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CollegeModel.fromJson(Map<String, dynamic> json) => _$CollegeModelFromJson(json);
  Map<String, dynamic> toJson() => _$CollegeModelToJson(this);

  CollegeModel copyWith({
    String? id,
    String? name,
    String? shortName,
    String? stateCode,
    String? city,
    String? type,
    String? competitivenessTier,
    double? acceptanceRate,
    double? averageGpa,
    int? satRangeLow,
    int? satRangeHigh,
    int? actRangeLow,
    int? actRangeHigh,
    int? tuitionInState,
    int? tuitionOutState,
    Map<String, dynamic>? requirementsJson,
    Map<String, dynamic>? preferredEcsJson,
    String? websiteUrl,
    String? admissionsUrl,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CollegeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      stateCode: stateCode ?? this.stateCode,
      city: city ?? this.city,
      type: type ?? this.type,
      competitivenessTier: competitivenessTier ?? this.competitivenessTier,
      acceptanceRate: acceptanceRate ?? this.acceptanceRate,
      averageGpa: averageGpa ?? this.averageGpa,
      satRangeLow: satRangeLow ?? this.satRangeLow,
      satRangeHigh: satRangeHigh ?? this.satRangeHigh,
      actRangeLow: actRangeLow ?? this.actRangeLow,
      actRangeHigh: actRangeHigh ?? this.actRangeHigh,
      tuitionInState: tuitionInState ?? this.tuitionInState,
      tuitionOutState: tuitionOutState ?? this.tuitionOutState,
      requirementsJson: requirementsJson ?? this.requirementsJson,
      preferredEcsJson: preferredEcsJson ?? this.preferredEcsJson,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      admissionsUrl: admissionsUrl ?? this.admissionsUrl,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        shortName,
        stateCode,
        city,
        type,
        competitivenessTier,
        acceptanceRate,
        averageGpa,
        satRangeLow,
        satRangeHigh,
        actRangeLow,
        actRangeHigh,
        tuitionInState,
        tuitionOutState,
        requirementsJson,
        preferredEcsJson,
        websiteUrl,
        admissionsUrl,
        isVerified,
        createdAt,
        updatedAt,
      ];
}
