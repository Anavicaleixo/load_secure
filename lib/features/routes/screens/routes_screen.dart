import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../cargos/models/cargo_model.dart';
import '../../cargos/services/cargo_service.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  final CargoService _service = CargoService();
  late Future<_RoutesData> _dataFuture;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<_RoutesData> _loadData() async {
    final cargos = await _service.fetchCargos();
    final impacts = await _service.fetchRecentImpacts();
    final pointsByLocation = <String, _CriticalPoint>{};

    for (final impact in impacts) {
      final location = (impact['location'] as String? ?? '').trim();
      if (location.isEmpty) continue;

      final impactG = (impact['impact_g'] as num? ?? 0).toDouble();
      final current = pointsByLocation[location];
      if (current == null) {
        pointsByLocation[location] = _CriticalPoint(
          location: location,
          impactCount: 1,
          maxImpactG: impactG,
        );
      } else {
        pointsByLocation[location] = _CriticalPoint(
          location: location,
          impactCount: current.impactCount + 1,
          maxImpactG:
              impactG > current.maxImpactG ? impactG : current.maxImpactG,
        );
      }
    }

    final points = pointsByLocation.values.toList()
      ..sort((a, b) {
        final countOrder = b.impactCount.compareTo(a.impactCount);
        return countOrder != 0
            ? countOrder
            : b.maxImpactG.compareTo(a.maxImpactG);
      });

    return _RoutesData(cargos: cargos, criticalPoints: points);
  }

  void _navigate(int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.dashboard);
        break;
      case 1:
        context.go(AppRoutes.cargos);
        break;
      case 2:
        break;
      case 3:
        context.go(AppRoutes.profile);
        break;
    }
  }

  void _openNewRoute() {
    context.go(AppRoutes.cargos);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content:
            Text('Cadastre uma carga e informe o destino para criar uma rota.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          tooltip: 'Abrir menu',
          icon: const Icon(Icons.menu),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content:
                    Text('Use a navegação inferior para acessar as telas.')),
          ),
        ),
        title: const _BrandTitle(),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Notificações',
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<_RoutesData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _LoadError(
              message: 'Não foi possível carregar rotas e pontos críticos.',
              onRetry: () => setState(() => _dataFuture = _loadData()),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.red),
            );
          }
          final data = snapshot.data!;
          return RefreshIndicator(
            color: AppColors.red,
            onRefresh: () async {
              final future = _loadData();
              setState(() => _dataFuture = future);
              await future;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                const Text(
                  'Rotas',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Acompanhe trajetos e identifique os pontos críticos',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                        child: _Tabs(
                            selected: _selectedTab,
                            onSelect: (value) {
                              setState(() => _selectedTab = value);
                            })),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: _openNewRoute,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          textStyle: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        icon: const Icon(Icons.add, size: 17),
                        label: const Text('Nova rota'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_selectedTab == 0) ...[
                  _RouteChart(cargos: data.cargos),
                  const SizedBox(height: 14),
                  _SectionTitle(
                    title: 'Rotas cadastradas',
                    count: data.cargos.length,
                  ),
                  const SizedBox(height: 8),
                  if (data.cargos.isEmpty)
                    _EmptyCard(
                      icon: Icons.alt_route_rounded,
                      message:
                          'Nenhuma rota cadastrada. Adicione uma carga com destino para começar.',
                      action: 'Ir para cargas',
                      onTap: () => context.go(AppRoutes.cargos),
                    )
                  else
                    ...data.cargos.map((cargo) => _RouteCard(cargo: cargo)),
                ] else ...[
                  _SectionTitle(
                    title: 'Ranking de pontos críticos',
                    count: data.criticalPoints.length,
                  ),
                  const SizedBox(height: 8),
                  if (data.criticalPoints.isEmpty)
                    const _EmptyCard(
                      icon: Icons.shield_outlined,
                      message:
                          'Ainda não há impactos registrados para montar o ranking.',
                    )
                  else
                    ...data.criticalPoints.asMap().entries.map(
                          (entry) => _CriticalPointCard(
                            rank: entry.key + 1,
                            point: entry.value,
                          ),
                        ),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'routes_scan',
        backgroundColor: AppColors.red,
        foregroundColor: Colors.white,
        onPressed: () => context.go(AppRoutes.scan),
        child: const Icon(Icons.qr_code_scanner_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavBar(currentIndex: 2, onTap: _navigate),
    );
  }
}

class _RoutesData {
  final List<CargoModel> cargos;
  final List<_CriticalPoint> criticalPoints;

  const _RoutesData({required this.cargos, required this.criticalPoints});
}

class _CriticalPoint {
  final String location;
  final int impactCount;
  final double maxImpactG;

  const _CriticalPoint({
    required this.location,
    required this.impactCount,
    required this.maxImpactG,
  });
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) => const Text.rich(
        TextSpan(
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          children: [
            TextSpan(text: 'LOAD', style: TextStyle(color: Colors.white)),
            TextSpan(text: 'SECURE', style: TextStyle(color: AppColors.red)),
          ],
        ),
      );
}

class _Tabs extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;

  const _Tabs({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) => Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            _tab('Rotas', 0),
            _tab('Pontos críticos', 1),
          ],
        ),
      );

  Widget _tab(String label, int index) {
    final isSelected = selected == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: () => onSelect(index),
        child: Container(
          alignment: Alignment.center,
          decoration: isSelected
              ? BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.red, width: 2),
                  ),
                  borderRadius: BorderRadius.circular(9),
                )
              : null,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              color: isSelected ? AppColors.red : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteChart extends StatelessWidget {
  final List<CargoModel> cargos;

  const _RouteChart({required this.cargos});

  @override
  Widget build(BuildContext context) {
    final active = cargos.toList()
      ..sort((a, b) => (b.movementCount + b.impactCount)
          .compareTo(a.movementCount + a.impactCount));
    final shown = active.take(4).toList();
    final maxValue = shown.fold<int>(
      1,
      (max, cargo) => [
        max,
        cargo.movementCount,
        cargo.impactCount,
      ].reduce((a, b) => a > b ? a : b),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundMedium,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Atividade das rotas',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _Legend(color: Colors.white, label: 'Movimentações'),
              SizedBox(width: 12),
              _Legend(color: AppColors.red, label: 'Impactos'),
            ],
          ),
          const SizedBox(height: 10),
          if (shown.isEmpty)
            const SizedBox(
              height: 94,
              child: Center(
                child: Text(
                  'Cadastre cargas para visualizar a atividade das rotas.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ),
            )
          else
            SizedBox(
              height: 142,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: shown.map((cargo) {
                  final movementHeight = 82 * cargo.movementCount / maxValue;
                  final impactHeight = 82 * cargo.impactCount / maxValue;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 96,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _Bar(
                                    height: movementHeight,
                                    color: Colors.white),
                                const SizedBox(width: 4),
                                _Bar(
                                    height: impactHeight, color: AppColors.red),
                              ],
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            cargo.destination.isEmpty
                                ? cargo.name
                                : cargo.destination,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double height;
  final Color color;

  const _Bar({required this.height, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 24,
        height: height.clamp(2, 82).toDouble(),
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
        ),
      );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(width: 10, height: 10, color: color),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 9)),
        ],
      );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final int count;

  const _SectionTitle({required this.title, required this.count});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(title,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
          Text('$count',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
        ],
      );
}

class _RouteCard extends StatelessWidget {
  final CargoModel cargo;

  const _RouteCard({required this.cargo});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.backgroundMedium,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.alt_route_rounded,
                    color: AppColors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(cargo.name,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                ),
                _StatusPill(status: cargo.status),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              cargo.destination.isEmpty
                  ? 'Destino não informado'
                  : 'Destino: ${cargo.destination}',
              style:
                  const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            const Divider(height: 20),
            Row(
              children: [
                _Metric(
                    value: '${cargo.movementCount}', label: 'Movimentações'),
                _Metric(value: '${cargo.impactCount}', label: 'Impactos'),
                _Metric(
                    value: '${cargo.maxImpactG.toStringAsFixed(1)} g',
                    label: 'Vibração máx.'),
              ],
            ),
            if (cargo.impactCount > 0) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.red.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Atenção: ${cargo.impactCount} impacto(s) registrado(s) nesta carga.',
                  style:
                      const TextStyle(color: AppColors.redLight, fontSize: 10),
                ),
              ),
            ],
          ],
        ),
      );
}

class _Metric extends StatelessWidget {
  final String value;
  final String label;

  const _Metric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 9, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
}

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status == 'Atenção' || status == 'Aguardando coleta'
        ? AppColors.warning
        : AppColors.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: TextStyle(
              color: color, fontSize: 9, fontWeight: FontWeight.w600)),
    );
  }
}

class _CriticalPointCard extends StatelessWidget {
  final int rank;
  final _CriticalPoint point;

  const _CriticalPointCard({required this.rank, required this.point});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.backgroundMedium,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.red.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('#$rank',
                  style: const TextStyle(
                      color: AppColors.red,
                      fontWeight: FontWeight.w700,
                      fontSize: 11)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(point.location,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    '${point.impactCount} impacto(s) • máximo ${point.maxImpactG.toStringAsFixed(1)} g',
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.red, size: 19),
          ],
        ),
      );
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? action;
  final VoidCallback? onTap;

  const _EmptyCard({
    required this.icon,
    required this.message,
    this.action,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.backgroundMedium,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: AppColors.textSecondary),
            const SizedBox(height: 9),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onTap, child: Text(action!)),
            ],
          ],
        ),
      );
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppColors.red, size: 32),
              const SizedBox(height: 10),
              Text(message, textAlign: TextAlign.center),
              TextButton(
                  onPressed: onRetry, child: const Text('Tentar novamente')),
            ],
          ),
        ),
      );
}
