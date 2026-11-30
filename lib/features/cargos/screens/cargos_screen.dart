import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_drawer.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/data/provided_cargo_data.dart';
import '../models/cargo_model.dart';
import '../services/cargo_service.dart';

class CargosScreen extends StatefulWidget {
  final CargoService? service;

  const CargosScreen({super.key, this.service});

  @override
  State<CargosScreen> createState() => _CargosScreenState();
}

class _CargosScreenState extends State<CargosScreen> {
  late final CargoService _service;
  late Future<List<CargoModel>> _cargosFuture;
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  bool _importingProvidedCargos = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? CargoService();
    _cargosFuture = _service.fetchCargos();
    _searchController.addListener(() {
      setState(() => _search = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _cargosFuture = _service.fetchCargos());
  }

  void _navigate(int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.dashboard);
        break;
      case 1:
        break;
      case 2:
        context.go(AppRoutes.routes);
        break;
      case 3:
        context.go(AppRoutes.profile);
        break;
    }
  }

  Future<void> _openForm([CargoModel? cargo]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => CargoFormDialog(service: _service, cargo: cargo),
    );
    if (!mounted) return;
    if (saved == true) _reload();
  }

  Future<void> _importProvidedCargos() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Importar 51 cargas?'),
        content: const Text(
          'As cargas fornecidas serão adicionadas à conta atualmente autenticada. '
          'Se algum código CARGA-xxx já existir, os dados correspondentes serão atualizados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Importar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _importingProvidedCargos = true);
    try {
      final importedCount =
          await _service.importCargos(parseProvidedCargoCsv());
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$importedCount cargas importadas/atualizadas.'),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao importar cargas: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _importingProvidedCargos = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        title: const _BrandTitle(),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Importar 51 cargas fornecidas',
            onPressed:
                _importingProvidedCargos ? null : _importProvidedCargos,
            icon: _importingProvidedCargos
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined),
          ),
          IconButton(
            tooltip: 'Cadastrar carga',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _openForm(),
          ),
          IconButton(
            tooltip: 'Notificações',
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final future = _service.fetchCargos();
          setState(() => _cargosFuture = future);
          try {
            await future;
          } catch (error) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Falha ao atualizar cargas: $error')),
              );
            }
          }
        },
        color: AppColors.red,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: [
            Text(
              'Cargas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Acompanhe todas as cargas em trânsito e seu status atual.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar cargas, ID ou destino...',
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<CargoModel>>(
              future: _cargosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 72),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.red),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return _MessageState(
                    icon: Icons.cloud_off_outlined,
                    message: 'Não foi possível carregar as cargas.',
                    detail: snapshot.error.toString(),
                    action: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: _reload,
                          child: const Text('Tentar novamente'),
                        ),
                        TextButton(
                          onPressed: () => context.push(AppRoutes.sqlSetup),
                          child: const Text('Configurar banco'),
                        ),
                      ],
                    ),
                  );
                }

                final cargos = (snapshot.data ?? const <CargoModel>[])
                    .where((cargo) =>
                        cargo.name.toLowerCase().contains(_search) ||
                        cargo.qrCode.toLowerCase().contains(_search) ||
                        cargo.category.toLowerCase().contains(_search) ||
                        cargo.id.toLowerCase().contains(_search) ||
                        cargo.destination.toLowerCase().contains(_search))
                    .toList();
                if (cargos.isEmpty) {
                  return _MessageState(
                    icon: Icons.inventory_2_outlined,
                    message: _search.isEmpty
                        ? 'Nenhuma carga cadastrada.'
                        : 'Nenhuma carga encontrada.',
                    detail: _search.isEmpty
                        ? 'Cadastre uma carga para acompanhar suas movimentações.'
                        : 'Tente buscar pelo nome ou pelo código QR.',
                  );
                }
                return Column(
                  children: cargos
                      .map((cargo) => _CargoCard(
                            cargo: cargo,
                            onEdit: () => _openForm(cargo),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'cargos_scan',
        backgroundColor: AppColors.red,
        foregroundColor: Colors.white,
        onPressed: () => context.go(AppRoutes.scan),
        child: const Icon(Icons.qr_code_scanner_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: _navigate,
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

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

class _CargoCard extends StatelessWidget {
  final CargoModel cargo;
  final VoidCallback onEdit;

  const _CargoCard({required this.cargo, required this.onEdit});

  Color get _riskColor {
    switch (cargo.riskLevel) {
      case 'Crítico':
      case 'Alto':
        return AppColors.red;
      case 'Médio':
        return AppColors.warning;
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.red.withAlpha(28),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.inventory_2_outlined,
                    color: AppColors.red, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cargo.name,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(
                        cargo.destination.isEmpty
                            ? cargo.category
                            : '${cargo.category} • ${cargo.destination}',
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Editar carga',
                visualDensity: VisualDensity.compact,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined,
                    size: 17, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 5,
            runSpacing: 4,
            children: [
              _Tag(text: 'Risco ${cargo.riskLevel}', color: _riskColor),
              _Tag(text: cargo.status, color: AppColors.info),
              _Tag(
                  text: 'Fragilidade ${cargo.fragilityLevel.toLowerCase()}',
                  color: AppColors.red),
              _Tag(text: cargo.packageType, color: AppColors.textSecondary),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 9),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              _Metric(
                  value: '${cargo.movementCount}',
                  label: 'Movimentações'),
              _Metric(value: '${cargo.impactCount}', label: 'Impactos'),
              _Metric(
                value: '${cargo.maxImpactG.toStringAsFixed(cargo.maxImpactG % 1 == 0 ? 0 : 1)} g',
                label: 'Impacto máx.',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.scale_outlined,
                  size: 13, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${cargo.weightKg.toStringAsFixed(cargo.weightKg % 1 == 0 ? 0 : 1)} kg',
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textSecondary),
              ),
            ],
          ),
          if ((cargo.handlingInstructions ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              cargo.handlingInstructions!,
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(Icons.qr_code_2,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  cargo.qrCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 9, color: AppColors.textSecondary),
                ),
              ),
              IconButton(
                tooltip: 'Copiar código QR',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: cargo.qrCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Código copiado.')),
                  );
                },
                icon: const Icon(Icons.copy, size: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;

  const _Tag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: color.withAlpha(24),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Text(
          text,
          style: TextStyle(
              color: color, fontSize: 9, fontWeight: FontWeight.w600),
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
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 9, color: AppColors.textSecondary)),
          ],
        ),
      );
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String detail;
  final Widget? action;

  const _MessageState({
    required this.icon,
    required this.message,
    required this.detail,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 18),
        child: Column(
          children: [
            Icon(icon, size: 36, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(detail,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
            if (action != null) action!,
          ],
        ),
      );
}

class CargoFormDialog extends StatefulWidget {
  final CargoService service;
  final CargoModel? cargo;

  const CargoFormDialog({super.key, required this.service, this.cargo});

  @override
  State<CargoFormDialog> createState() => _CargoFormDialogState();
}

class _CargoFormDialogState extends State<CargoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _destination;
  late final TextEditingController _package;
  late final TextEditingController _weight;
  late final TextEditingController _instructions;
  late String _risk;
  late String _fragility;
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final cargo = widget.cargo;
    _name = TextEditingController(text: cargo?.name ?? '');
    _category = TextEditingController(text: cargo?.category ?? '');
    _destination = TextEditingController(text: cargo?.destination ?? '');
    _package = TextEditingController(text: cargo?.packageType ?? 'Caixa');
    _weight = TextEditingController(
        text: cargo == null ? '' : cargo.weightKg.toString());
    _instructions =
        TextEditingController(text: cargo?.handlingInstructions ?? '');
    _risk = cargo?.riskLevel ?? 'Médio';
    _fragility = cargo?.fragilityLevel ?? 'Média';
    _status = cargo?.status ?? 'Em trânsito';
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _destination.dispose();
    _package.dispose();
    _weight.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.service.saveCargo(
        id: widget.cargo?.id,
        name: _name.text,
        category: _category.text,
        destination: _destination.text,
        riskLevel: _risk,
        fragilityLevel: _fragility,
        packageType: _package.text,
        weightKg: double.parse(_weight.text.replaceAll(',', '.')),
        handlingInstructions: _instructions.text,
        status: _status,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível salvar a carga: $error')),
        );
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(widget.cargo == null ? 'Nova carga' : 'Editar carga'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _input(_name, 'Nome da carga', required: true),
                _input(_category, 'Categoria', required: true),
                _input(_destination, 'Destino'),
                DropdownButtonFormField<String>(
                  value: _risk,
                  decoration: const InputDecoration(labelText: 'Risco'),
                  items: const ['Baixo', 'Médio', 'Alto', 'Crítico']
                      .map((value) => DropdownMenuItem(
                          value: value, child: Text(value)))
                      .toList(),
                  onChanged: (value) => setState(() => _risk = value!),
                ),
                DropdownButtonFormField<String>(
                  value: _fragility,
                  decoration: const InputDecoration(labelText: 'Fragilidade'),
                  items: const ['Baixa', 'Média', 'Alta']
                      .map((value) => DropdownMenuItem(
                          value: value, child: Text(value)))
                      .toList(),
                  onChanged: (value) => setState(() => _fragility = value!),
                ),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    'Em trânsito',
                    'Aguardando coleta',
                    'Entregue',
                    'Atenção',
                  ]
                      .map((value) => DropdownMenuItem(
                          value: value, child: Text(value)))
                      .toList(),
                  onChanged: (value) => setState(() => _status = value!),
                ),
                _input(_package, 'Embalagem', required: true),
                _input(_weight, 'Peso (kg)', required: true, number: true),
                _input(_instructions, 'Instruções de manuseio', maxLines: 2),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Salvar'),
          ),
        ],
      );

  Widget _input(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool number = false,
    int maxLines = 1,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType:
              number ? const TextInputType.numberWithOptions(decimal: true) : null,
          decoration: InputDecoration(labelText: label),
          validator: (value) {
            if (required && (value == null || value.trim().isEmpty)) {
              return 'Campo obrigatório';
            }
            if (number &&
                value != null &&
                (double.tryParse(value.replaceAll(',', '.')) == null ||
                    !double.parse(value.replaceAll(',', '.')).isFinite ||
                    double.parse(value.replaceAll(',', '.')) < 0)) {
              return 'Informe um peso válido (zero ou maior)';
            }
            return null;
          },
        ),
      );
}
