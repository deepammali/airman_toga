class FTOInfo {
  final String id;
  final String name;
  final String location;
  final String? logoUrl;

  const FTOInfo({
    required this.id,
    required this.name,
    required this.location,
    this.logoUrl,
  });

  factory FTOInfo.fromJson(Map<String, dynamic> json) => FTOInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        location: json['location'] as String,
        logoUrl: json['logo_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'logo_url': logoUrl,
      };
}

class InstructorInfo {
  final String id;
  final String name;
  final String rank;
  final String license;
  final String? avatarUrl;

  const InstructorInfo({
    required this.id,
    required this.name,
    required this.rank,
    required this.license,
    this.avatarUrl,
  });

  factory InstructorInfo.fromJson(Map<String, dynamic> json) => InstructorInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        rank: json['rank'] as String,
        license: json['license'] as String,
        avatarUrl: json['avatar_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rank': rank,
        'license': license,
        'avatar_url': avatarUrl,
      };
}

class CadetProfile {
  final String id;
  final String name;
  final String role;
  final String course;
  final String trainingStage;
  final String? licenseNumber;
  final String? avatarUrl;
  final FTOInfo fto;
  final InstructorInfo instructor;
  final String base;
  final String enrollmentDate;

  const CadetProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.course,
    required this.trainingStage,
    this.licenseNumber,
    this.avatarUrl,
    required this.fto,
    required this.instructor,
    required this.base,
    required this.enrollmentDate,
  });

  factory CadetProfile.fromJson(Map<String, dynamic> json) => CadetProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        course: json['course'] as String,
        trainingStage: json['training_stage'] as String,
        licenseNumber: json['license_number'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        fto: FTOInfo.fromJson(json['fto'] as Map<String, dynamic>),
        instructor: InstructorInfo.fromJson(json['instructor'] as Map<String, dynamic>),
        base: json['base'] as String,
        enrollmentDate: json['enrollment_date'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'course': course,
        'training_stage': trainingStage,
        'license_number': licenseNumber,
        'avatar_url': avatarUrl,
        'fto': fto.toJson(),
        'instructor': instructor.toJson(),
        'base': base,
        'enrollment_date': enrollmentDate,
      };
}

/// Mock cadet used for default login
final mockCadetProfile = CadetProfile(
  id: 'arjun_menon_001',
  name: 'Arjun Menon',
  role: 'Cadet',
  course: 'PPL',
  trainingStage: 'Navigation Phase',
  fto: const FTOInfo(
    id: 'fto_001',
    name: 'AIRMAN Flight Academy',
    location: 'Chennai, TN',
  ),
  instructor: const InstructorInfo(
    id: 'ins_001',
    name: 'Capt. R. Sharma',
    rank: 'Captain',
    license: 'ATPL-IND-001234',
  ),
  base: 'Chennai',
  enrollmentDate: '2025-08-01',
);
