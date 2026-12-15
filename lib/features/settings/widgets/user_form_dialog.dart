import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../settings_providers.dart';

/// Create/edit a user. Password is required when creating, optional when
/// editing (leave blank to keep the current one).
class UserFormDialog extends ConsumerStatefulWidget {
  const UserFormDialog({super.key, this.user});

  final User? user;

  @override
  ConsumerState<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends ConsumerState<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _passwordController;
  late String _role;
  late bool _active;
  bool _saving = false;

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _usernameController = TextEditingController(text: u?.username ?? '');
    _fullNameController = TextEditingController(text: u?.fullName ?? '');
    _passwordController = TextEditingController();
    _role = u?.role ?? 'CAISSIER';
    _active = u?.active ?? true;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _fullNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      final service = ref.read(settingsServiceProvider);
      if (_isEditing) {
        await service.updateUser(
          actingUser: actingUser,
          id: widget.user!.id,
          fullName: _fullNameController.text,
          role: _role,
          active: _active,
          newPassword: _passwordController.text,
        );
      } else {
        await service.createUser(
          actingUser: actingUser,
          username: _usernameController.text,
          password: _passwordController.text,
          fullName: _fullNameController.text,
          role: _role,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      final message = e is StateError ? e.message : ref.read(appStringsProvider).genericError;
      if (mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(_isEditing ? strings.settingsUserDialogEdit : strings.settingsUserDialogNew),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _usernameController,
                enabled: !_isEditing,
                decoration: InputDecoration(labelText: strings.settingsColIdentifiant),
                validator: (v) => (v == null || v.trim().isEmpty) ? strings.settingsUsernameRequired : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _fullNameController,
                decoration: InputDecoration(labelText: strings.settingsColFullName),
                validator: (v) => (v == null || v.trim().isEmpty) ? strings.settingsFullNameRequired : null,
              ),
              const SizedBox(height: AppTheme.spaceMd),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: _isEditing ? strings.settingsFieldNewPassword : strings.settingsFieldPassword,
                  helperText: _isEditing ? strings.settingsPasswordHelperKeep : null,
                ),
                validator: (v) {
                  if (_isEditing) return null;
                  if (v == null || v.length < 4) return strings.settingsPasswordMinLength;
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMd),
              SearchableDropdownField<String>(
                items: const ['ADMIN', 'GERANT', 'CAISSIER'],
                itemLabel: (v) => switch (v) {
                  'ADMIN' => strings.settingsRoleAdmin,
                  'GERANT' => strings.settingsRoleGerant,
                  _ => strings.settingsRoleCaissier,
                },
                value: _role,
                decoration: InputDecoration(labelText: strings.settingsColRole),
                onChanged: (value) => setState(() => _role = value ?? _role),
              ),
              if (_isEditing) ...[
                const SizedBox(height: AppTheme.spaceSm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(strings.settingsAccountActive),
                  value: _active,
                  onChanged: (value) => setState(() => _active = value),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.cancel)),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_isEditing ? strings.save : strings.add),
        ),
      ],
    );
  }
}
