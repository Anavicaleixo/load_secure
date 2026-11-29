import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cargo_model.dart';

class CargoService {
  CargoService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _userId {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw StateError('Faça login para acessar as cargas.');
    }
    return id;
  }

  Future<List<CargoModel>> fetchCargos() async {
    final rows = await _client
        .from('cargos')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);
    return rows.map((row) => CargoModel.fromJson(row)).toList();
  }

  Future<int> importCargos(List<Map<String, dynamic>> cargoData) async {
    if (cargoData.isEmpty) {
      throw ArgumentError.value(
          cargoData, 'cargoData', 'Não pode estar vazio.');
    }

    final userId = _userId;
    final updatedAt = DateTime.now().toUtc().toIso8601String();
    final rows = cargoData
        .map((cargo) => {
              ...cargo,
              'user_id': userId,
              'updated_at': updatedAt,
            })
        .toList(growable: false);

    final savedRows = await _client
        .from('cargos')
        .upsert(rows, onConflict: 'user_id,qr_code')
        .select('id');
    if (savedRows.length != rows.length) {
      throw StateError(
        'Foram recebidas ${savedRows.length} confirmações para ${rows.length} cargas.',
      );
    }
    return savedRows.length;
  }

  Future<CargoModel?> findByQrCode(String code) async {
    final row = await _client
        .from('cargos')
        .select()
        .eq('user_id', _userId)
        .eq('qr_code', code.trim())
        .maybeSingle();
    return row == null ? null : CargoModel.fromJson(row);
  }

  Future<void> saveCargo({
    String? id,
    required String name,
    required String category,
    required String destination,
    required String riskLevel,
    required String fragilityLevel,
    required String packageType,
    required double weightKg,
    required String handlingInstructions,
    required String status,
  }) async {
    final values = <String, dynamic>{
      'name': name.trim(),
      'category': category.trim(),
      'destination': destination.trim(),
      'risk_level': riskLevel,
      'fragility_level': fragilityLevel,
      'package_type': packageType.trim(),
      'weight_kg': weightKg,
      'handling_instructions': handlingInstructions.trim(),
      'status': status,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    if (id == null) {
      final suffix = Random.secure().nextInt(0x7fffffff).toRadixString(16);
      values
        ..['user_id'] = _userId
        ..['qr_code'] = 'LS-${DateTime.now().microsecondsSinceEpoch}-$suffix';
      await _client.from('cargos').insert(values);
    } else {
      await _client
          .from('cargos')
          .update(values)
          .eq('id', id)
          .eq('user_id', _userId);
    }
  }

  Future<void> recordMovement({
    required String cargoId,
    required String location,
  }) async {
    await _client.from('cargo_movements').insert({
      'user_id': _userId,
      'cargo_id': cargoId,
      'location': location.trim(),
    });
  }

  Future<void> recordImpact({
    required String cargoId,
    required String location,
    required double impactG,
    required String severity,
  }) async {
    await _client.from('cargo_impacts').insert({
      'user_id': _userId,
      'cargo_id': cargoId,
      'location': location.trim(),
      'impact_g': impactG,
      'severity': severity,
    });
  }

  Future<List<Map<String, dynamic>>> fetchRecentMovements() async {
    final rows = await _client
        .from('cargo_movements')
        .select('location, recorded_at')
        .eq('user_id', _userId)
        .order('recorded_at', ascending: false)
        .limit(100);
    return rows;
  }

  Future<List<Map<String, dynamic>>> fetchRecentImpacts() async {
    final rows = await _client
        .from('cargo_impacts')
        .select('location, impact_g, severity, recorded_at')
        .eq('user_id', _userId)
        .order('recorded_at', ascending: false)
        .limit(50);
    return rows;
  }
}
