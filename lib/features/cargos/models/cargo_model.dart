class CargoModel {
  final String id;
  final String name;
  final String category;
  final String destination;
  final String riskLevel;
  final String fragilityLevel;
  final String packageType;
  final double weightKg;
  final String? handlingInstructions;
  final String qrCode;
  final String status;
  final int movementCount;
  final int impactCount;
  final double maxImpactG;

  const CargoModel({
    required this.id,
    required this.name,
    required this.category,
    required this.destination,
    required this.riskLevel,
    required this.fragilityLevel,
    required this.packageType,
    required this.weightKg,
    required this.handlingInstructions,
    required this.qrCode,
    required this.status,
    required this.movementCount,
    required this.impactCount,
    required this.maxImpactG,
  });

  factory CargoModel.fromJson(Map<String, dynamic> json) => CargoModel(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String? ?? 'Geral',
        destination: json['destination'] as String? ?? '',
        riskLevel: json['risk_level'] as String? ?? 'Médio',
        fragilityLevel: json['fragility_level'] as String? ?? 'Média',
        packageType: json['package_type'] as String? ?? 'Caixa',
        weightKg: (json['weight_kg'] as num? ?? 0).toDouble(),
        handlingInstructions: json['handling_instructions'] as String?,
        qrCode: json['qr_code'] as String,
        status: json['status'] as String? ?? 'Em trânsito',
        movementCount: json['movement_count'] as int? ?? 0,
        impactCount: json['impact_count'] as int? ?? 0,
        maxImpactG: (json['max_impact_g'] as num? ?? 0).toDouble(),
      );
}
