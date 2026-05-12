import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/api_service.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await ApiService.getUser();
    setState(() { _user = user; _loading = false; });
  }

  Future<void> _logout() async {
    await ApiService.clearSession();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Supprimer le compte', style: TextStyle(color: AppTheme.textWhite)),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible.',
          style: TextStyle(color: AppTheme.textGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler', style: TextStyle(color: AppTheme.textGrey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.deleteAccount();
      } catch (_) {}
      await ApiService.clearSession();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _editName() {
    final controller = TextEditingController(text: _user?['name'] ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Modifier le nom', style: TextStyle(color: AppTheme.textWhite)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: AppTheme.textWhite),
          decoration: const InputDecoration(hintText: 'Votre nom'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: AppTheme.textGrey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ApiService.updateProfile({'name': controller.text});
              final user = _user ?? {};
              user['name'] = controller.text;
              await ApiService.saveUser(user);
              _loadUser();
            },
            child: const Text('Enregistrer', style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _changePassword() {
    final controller = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Changer le mot de passe', style: TextStyle(color: AppTheme.textWhite)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              obscureText: true,
              style: const TextStyle(color: AppTheme.textWhite),
              decoration: const InputDecoration(hintText: 'Nouveau mot de passe'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              obscureText: true,
              style: const TextStyle(color: AppTheme.textWhite),
              decoration: const InputDecoration(hintText: 'Confirmer'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: AppTheme.textGrey)),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isEmpty || controller.text.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Le mot de passe doit avoir au moins 4 caractères'), backgroundColor: AppTheme.errorColor),
                );
                return;
              }
              if (controller.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Les mots de passe ne correspondent pas'), backgroundColor: AppTheme.errorColor),
                );
                return;
              }
              Navigator.pop(ctx);
              try {
                await ApiService.updateProfile({'password': controller.text});
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mot de passe modifié'), backgroundColor: AppTheme.successColor),
                );
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Erreur lors du changement'), backgroundColor: AppTheme.errorColor),
                );
              }
            },
            child: const Text('Enregistrer', style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _addNumber() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Ajouter un numéro', style: TextStyle(color: AppTheme.textWhite)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: AppTheme.textWhite),
          decoration: const InputDecoration(hintText: '6XXXXXXXX'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: AppTheme.textGrey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ApiService.addNumber(controller.text);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Numéro ajouté'), backgroundColor: AppTheme.primaryColor),
              );
            },
            child: const Text('Ajouter', style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: AppTheme.primaryColor, size: 40),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _user?['name'] ?? 'Utilisateur',
                    style: const TextStyle(color: AppTheme.textWhite, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '+237 ${_user?['numeros'] ?? ''}',
                    style: const TextStyle(color: AppTheme.textGrey, fontSize: 15),
                  ),

                  const SizedBox(height: 32),

                  // Settings list
                  _SettingsTile(
                    icon: Icons.person_outline,
                    title: 'Modifier le nom',
                    onTap: _editName,
                  ),
                  _SettingsTile(
                    icon: Icons.phone_android,
                    title: 'Ajouter un numéro',
                    onTap: _addNumber,
                  ),
                  _SettingsTile(
                    icon: Icons.lock_outline,
                    title: 'Changer le mot de passe',
                    onTap: _changePassword,
                  ),
                  _SettingsTile(
                    icon: Icons.info_outline,
                    title: 'À propos',
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'MunaPay',
                        applicationVersion: '1.0.0',
                        children: [
                          const Text('Application de recharge Blue pour le Cameroun.'),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Logout
                  _SettingsTile(
                    icon: Icons.logout,
                    title: 'Se déconnecter',
                    titleColor: AppTheme.orangeMoney,
                    onTap: _logout,
                  ),

                  const SizedBox(height: 8),

                  // Delete account (Apple requirement)
                  _SettingsTile(
                    icon: Icons.delete_forever,
                    title: 'Supprimer le compte',
                    titleColor: AppTheme.errorColor,
                    onTap: _deleteAccount,
                  ),
                ],
              ),
            ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? titleColor;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: titleColor ?? AppTheme.textGrey, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: titleColor ?? AppTheme.textWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textGrey, size: 20),
          ],
        ),
      ),
    );
  }
}
