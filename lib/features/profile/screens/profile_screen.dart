import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/supabase/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AuthService get _authService => context.read<AuthService>();

  Future<Map<String, dynamic>?>? _profileLoad;
  bool _notificationsEnabled = true;

  Future<Map<String, dynamic>?> get _profileFuture =>
      _profileLoad ??= _authService.fetchProfile();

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
        break;
    }
  }

  Future<void> _editProfile(Map<String, dynamic>? profile) async {
    final user = _authService.currentUser;
    if (user == null) return;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _EditProfileDialog(
        name: profile?['name'] as String? ??
            user.userMetadata?['name'] as String? ??
            '',
        company: profile?['company'] as String? ??
            user.userMetadata?['company'] as String? ??
            '',
        phone: profile?['phone'] as String? ??
            user.userMetadata?['phone'] as String? ??
            '',
        onSave: _authService.updateCurrentProfile,
      ),
    );
    if (saved == true && mounted) {
      setState(() => _profileLoad = _authService.fetchProfile());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil atualizado com sucesso.')),
      );
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text(
            'Você precisará entrar novamente para acessar seus dados.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _authService.signOut();
      if (mounted) context.go(AppRoutes.onboarding);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível sair: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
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
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ProfileLoadError(
              onRetry: () =>
                  setState(() => _profileLoad = _authService.fetchProfile()),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.red),
            );
          }

          final profile = snapshot.data;
          final name = profile?['name'] as String? ??
              user?.userMetadata?['name'] as String? ??
              'Usuário';
          final email = user?.email ?? 'E-mail não informado';
          final company = profile?['company'] as String? ??
              user?.userMetadata?['company'] as String? ??
              '';
          final phone = profile?['phone'] as String? ??
              user?.userMetadata?['phone'] as String? ??
              '';
          const role = 'Administrador';
          final avatarUrl = profile?['avatar_url'] as String? ??
              user?.userMetadata?['avatar_url'] as String?;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              const Text(
                'Perfil',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Gerencie sua conta e preferências',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),
              _IdentityCard(
                name: name,
                email: email,
                role: role,
                avatarUrl: avatarUrl,
                onTap: () => _editProfile(profile),
              ),
              const SizedBox(height: 22),
              const _SectionLabel('Minha conta'),
              const SizedBox(height: 8),
              _SettingsCard(
                children: [
                  _SettingsRow(
                    icon: Icons.person_outline_rounded,
                    title: 'Dados pessoais',
                    subtitle: 'Nome, empresa e telefone',
                    onTap: () => _editProfile(profile),
                  ),
                  _SettingsRow(
                    icon: Icons.lock_outline_rounded,
                    title: 'Segurança',
                    subtitle: 'Senha e autenticação',
                    onTap: () => context.go(AppRoutes.updatePassword),
                  ),
                  _SettingsRow(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notificações',
                    subtitle: _notificationsEnabled
                        ? 'Preferências de alertas • Ativas'
                        : 'Preferências de alertas • Pausadas',
                    onTap: _showNotificationSettings,
                  ),
                  _SettingsRow(
                    icon: Icons.palette_outlined,
                    title: 'Aparência',
                    subtitle: 'Tema escuro',
                    onTap: _showAppearance,
                  ),
                  _SettingsRow(
                    icon: Icons.language_rounded,
                    title: 'Idioma',
                    subtitle: 'Português (Brasil)',
                    onTap: _showLanguage,
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _SectionLabel('Empresa'),
              const SizedBox(height: 8),
              _SettingsCard(
                children: [
                  _SettingsRow(
                    icon: Icons.business_outlined,
                    title: 'Dados da empresa',
                    subtitle:
                        company.isEmpty ? 'Informações cadastrais' : company,
                    onTap: () => _editProfile(profile),
                    accent: true,
                    showDivider: false,
                  ),
                ],
              ),
              if (phone.isNotEmpty) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Telefone cadastrado: $phone',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              OutlinedButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sair da conta'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.redLight,
                  side: BorderSide(color: AppColors.red.withAlpha(100)),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'profile_scan',
        backgroundColor: AppColors.red,
        foregroundColor: Colors.white,
        onPressed: () => context.go(AppRoutes.scan),
        child: const Icon(Icons.qr_code_scanner_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavBar(currentIndex: 3, onTap: _navigate),
    );
  }

  Future<void> _showNotificationSettings() async {
    final enabled = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Notificações'),
          content: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.red,
            title: const Text('Alertas de impacto'),
            subtitle: const Text('Receber avisos de eventos nas cargas'),
            value: _notificationsEnabled,
            onChanged: (value) =>
                setDialogState(() => _notificationsEnabled = value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, _notificationsEnabled),
              child: const Text('Concluir'),
            ),
          ],
        ),
      ),
    );
    if (enabled != null && mounted) {
      setState(() => _notificationsEnabled = enabled);
    }
  }

  void _showAppearance() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aparência'),
        content: const Text('O tema escuro está ativo neste aplicativo.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendi')),
        ],
      ),
    );
  }

  void _showLanguage() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Idioma'),
        content: const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.check_circle, color: AppColors.red),
          title: Text('Português (Brasil)'),
          subtitle: Text('Idioma selecionado'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar')),
        ],
      ),
    );
  }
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

class _IdentityCard extends StatelessWidget {
  final String name;
  final String email;
  final String role;
  final String? avatarUrl;
  final VoidCallback onTap;

  const _IdentityCard({
    required this.name,
    required this.email,
    required this.role,
    required this.avatarUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = avatarUrl;
    final hasAvatar = imageUrl != null && imageUrl.isNotEmpty;
    return Material(
      color: AppColors.backgroundMedium,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: AppColors.red.withAlpha(25),
                backgroundImage: imageUrl != null && imageUrl.isNotEmpty
                    ? NetworkImage(imageUrl)
                    : null,
                child: hasAvatar
                    ? null
                    : const Icon(Icons.camera_alt_outlined,
                        color: AppColors.red, size: 20),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.red.withAlpha(25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(role,
                          style: const TextStyle(
                              color: AppColors.redLight, fontSize: 9)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.red),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.backgroundMedium,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(children: children),
      );
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool accent;
  final bool showDivider;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) => Column(
        children: [
          InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 54,
              child: Row(
                children: [
                  Icon(icon,
                      size: 19,
                      color: accent ? AppColors.red : AppColors.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 2),
                        Text(subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      size: 19, color: AppColors.textDisabled),
                ],
              ),
            ),
          ),
          if (showDivider) const Divider(height: 1, indent: 30),
        ],
      );
}

class _ProfileLoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _ProfileLoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppColors.red, size: 32),
              const SizedBox(height: 10),
              const Text('Não foi possível carregar os dados do perfil.',
                  textAlign: TextAlign.center),
              TextButton(
                  onPressed: onRetry, child: const Text('Tentar novamente')),
            ],
          ),
        ),
      );
}

class _EditProfileDialog extends StatefulWidget {
  final String name;
  final String company;
  final String phone;
  final Future<void> Function({
    required String name,
    required String company,
    required String phone,
  }) onSave;

  const _EditProfileDialog({
    required this.name,
    required this.company,
    required this.phone,
    required this.onSave,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.name);
  late final TextEditingController _companyController =
      TextEditingController(text: widget.company);
  late final TextEditingController _phoneController =
      TextEditingController(text: widget.phone);
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe seu nome.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.onSave(
        name: name,
        company: _companyController.text,
        phone: _phoneController.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Não foi possível atualizar o perfil: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Dados pessoais'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _companyController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Empresa'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Telefone'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Salvar'),
          ),
        ],
      );
}
