import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends Equatable {
  final String id;
  final String email;
  final String name;
  final int grade;
  final String? majorTag;
  final int? competitivenessScore;
  final String? homeZip;
  final int travelRadiusKm;
  final String schoolType;
  final double? currentGpa;
  final List<String> targetColleges;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.grade,
    this.majorTag,
    this.competitivenessScore,
    this.homeZip,
    this.travelRadiusKm = 25,
    required this.schoolType,
    this.currentGpa,
    this.targetColleges = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    int? grade,
    String? majorTag,
    int? competitivenessScore,
    String? homeZip,
    int? travelRadiusKm,
    String? schoolType,
    double? currentGpa,
    List<String>? targetColleges,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      grade: grade ?? this.grade,
      majorTag: majorTag ?? this.majorTag,
      competitivenessScore: competitivenessScore ?? this.competitivenessScore,
      homeZip: homeZip ?? this.homeZip,
      travelRadiusKm: travelRadiusKm ?? this.travelRadiusKm,
      schoolType: schoolType ?? this.schoolType,
      currentGpa: currentGpa ?? this.currentGpa,
      targetColleges: targetColleges ?? this.targetColleges,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        grade,
        majorTag,
        competitivenessScore,
        homeZip,
        travelRadiusKm,
        schoolType,
        currentGpa,
        targetColleges,
        createdAt,
        updatedAt,
      ];
}
