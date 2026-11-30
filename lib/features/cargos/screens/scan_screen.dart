import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_drawer.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../models/cargo_model.dart';
import '../services/cargo_service.dart';

class ScanScreen extends StatefulWidget {
  final CargoService? service;

  const ScanScreen({super.key, this.service});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final CargoService _service;
  final TextEditingController _codeController = TextEditingController();
  int _tabIndex = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? CargoService();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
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
        context.go(AppRoutes.routes);
        break;
      case 3:
        context.go(AppRoutes.profile);
        break;
    }
  }

  Future<void> _lookupCargo() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o código da carga.')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final cargo = await _service.findByQrCode(code);
      if (!mounted) return;
      if (cargo == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Nenhuma carga encontrada para esse código.')),
        );
        return;
      }
      await _showCargo(cargo);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível consultar a carga: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showCargo(CargoModel cargo) async {
    final locationController = TextEditingController();
    final record = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(cargo.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${cargo.category} • ${cargo.status}'),
              const SizedBox(height: 8),
              Text('Código: ${cargo.qrCode}'),
              Text('Risco: ${cargo.riskLevel} • ${cargo.fragilityLevel}'),
              Text('Peso: ${cargo.weightKg.toStringAsFixed(1)} kg'),
              const SizedBox(height: 18),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Local da movimentação',
                  hintText: 'Ex.: Doca de expedição',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Fechar'),
          ),
          FilledButton(
            onPressed: () {
              if (locationController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Informe o local da movimentação.')),
                );
                return;
              }
              Navigator.pop(context, true);
            },
            child: const Text('Registrar movimentação'),
          ),
        ],
      ),
    );
    final location = locationController.text.trim();
    locationController.dispose();
    if (!mounted || record != true) return;
    try {
      await _service.recordMovement(
        cargoId: cargo.id,
        location: location,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Movimentação registrada no banco.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Não foi possível registrar a movimentação: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.backgroundDark,
        drawer: const AppDrawer(),
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: const _ScanBrandTitle(),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'Notificações',
              icon: const Icon(Icons.notifications_none_rounded),
              onPressed: () {},
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: [
            Text(
              'Escanear',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Escaneie o QR Code ou informe o código da carga para visualizar informações e status.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _tab('QR Code', Icons.qr_code_2, 0),
                _tab('Código manual', Icons.keyboard, 1),
              ],
            ),
            if (_tabIndex == 0) ...[
              const SizedBox(height: 14),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: const Color(0xFF090B0D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.qr_code_2_rounded,
                        size: 150, color: Colors.white),
                    const _ViewfinderCorners(),
                    Positioned(
                      bottom: 18,
                      child: Text(
                        'Leitura por câmera indisponível neste build',
                        style: TextStyle(
                          color: Colors.white.withAlpha(190),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() => _tabIndex = 1),
                icon: const Icon(Icons.keyboard_alt_outlined),
                label: const Text('Informar código manualmente'),
              ),
            ] else ...[
              const SizedBox(height: 20),
              TextField(
                controller: _codeController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _lookupCargo(),
                decoration: const InputDecoration(
                  labelText: 'Código QR da carga',
                  hintText: 'Ex.: LS-123456789-abc123',
                  prefixIcon: Icon(Icons.qr_code_2_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _loading ? null : _lookupCargo,
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                  label: const Text('Buscar carga'),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.help_outline, color: AppColors.red),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Use o código QR cadastrado na carga. Ao encontrá-la, você poderá registrar o local da movimentação.',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'scan_cargos',
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          onPressed: () => setState(() => _tabIndex = 1),
          child: const Icon(Icons.qr_code_scanner_rounded),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomNavBar(
          currentIndex: -1,
          onTap: _navigate,
        ),
      );

  Widget _tab(String label, IconData icon, int index) => Expanded(
        child: InkWell(
          onTap: () => setState(() => _tabIndex = index),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: _tabIndex == index ? AppColors.red : AppColors.border,
                  width: _tabIndex == index ? 2 : 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    size: 15,
                    color: _tabIndex == index
                        ? AppColors.red
                        : AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: _tabIndex == index
                        ? AppColors.red
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _ScanBrandTitle extends StatelessWidget {
  const _ScanBrandTitle();

  @override
  Widget build(BuildContext context) => RichText(
        text: const TextSpan(
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          children: [
            TextSpan(text: 'LOAD', style: TextStyle(color: Colors.white)),
            TextSpan(text: 'SECURE', style: TextStyle(color: AppColors.red)),
          ],
        ),
      );
}

class _ViewfinderCorners extends StatelessWidget {
  const _ViewfinderCorners();

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 220,
        height: 220,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.transparent),
          ),
          child: const CustomPaint(painter: _CornerPainter()),
        ),
      );
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.red
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const length = 24.0;
    final corners = [
      [Offset(0, length), Offset.zero, Offset(length, 0)],
      [
        Offset(size.width - length, 0),
        Offset(size.width, 0),
        Offset(size.width, length)
      ],
      [
        Offset(0, size.height - length),
        Offset(0, size.height),
        Offset(length, size.height)
      ],
      [
        Offset(size.width, size.height - length),
        Offset(size.width, size.height),
        Offset(size.width - length, size.height)
      ],
    ];
    for (final corner in corners) {
      canvas.drawLine(corner[0], corner[1], paint);
      canvas.drawLine(corner[1], corner[2], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
