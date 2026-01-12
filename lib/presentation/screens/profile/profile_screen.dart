import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  DateTime? _birthDate;
  String? _photoPath;
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(profileProvider.notifier).loadProfile(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _startEditing() {
    final user = ref.read(profileProvider).user;
    if (user != null) {
      _nameController.text = user.name;
      _surnameController.text = user.surname;
      _phoneController.text = user.phone;
      _emailController.text = user.mail;
      _birthDate = user.birthDate;
      _photoPath = null;
    }
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    setState(() => _isEditing = false);
  }

  Future<void> _pickImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: AppConstants.maxImageWidth.toDouble(),
      maxHeight: AppConstants.maxImageHeight.toDouble(),
      imageQuality: AppConstants.imageQuality,
    );

    if (image != null) {
      setState(() {
        _photoPath = image.path;
      });
    }
  }

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year - 13),
    );

    if (picked != null) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(profileProvider.notifier).updateProfile(
          name: _nameController.text.trim(),
          surname: _surnameController.text.trim(),
          phone: _phoneController.text.trim(),
          mail: _emailController.text.trim(),
          birthDate: _birthDate,
          photoPath: _photoPath,
        );

    if (success && mounted) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authStateProvider.notifier).logout();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: profileState.user != null ? _startEditing : null,
            )
          else ...[
            TextButton(
              onPressed: _cancelEditing,
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: profileState.isUpdating ? null : _saveProfile,
              child: profileState.isUpdating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ],
      ),
      body: _buildBody(profileState),
    );
  }

  Widget _buildBody(ProfileState state) {
    if (state.isLoading && state.user == null) {
      return const LoadingWidget();
    }

    if (state.error != null && state.user == null) {
      return ErrorDisplayWidget(
        message: state.error!,
        onRetry: () => ref.read(profileProvider.notifier).loadProfile(),
      );
    }

    final user = state.user;
    if (user == null) {
      return const EmptyStateWidget(
        message: 'Unable to load profile',
        icon: Icons.person_off_outlined,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _isEditing ? _buildEditForm(user) : _buildProfileView(user),
    );
  }

  Widget _buildProfileView(user) {
    return Column(
      children: [
        const SizedBox(height: 16),
        // Avatar
        AvatarWidget(
          imageUrl: user.photoUrl,
          name: user.fullName,
          size: 100,
          borderRadius: 50,
          showBorder: true,
        ),
        const SizedBox(height: 16),
        Text(
          user.fullName,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          user.mail,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 24),

        // Subscription status
        _buildSubscriptionCard(user),
        const SizedBox(height: 24),

        // Profile info
        _buildInfoSection('Personal Information', [
          _buildInfoItem(Icons.person_outline, 'Name', user.fullName),
          _buildInfoItem(Icons.email_outlined, 'Email', user.mail),
          _buildInfoItem(Icons.phone_outlined, 'Phone', user.phone),
          if (user.birthDate != null)
            _buildInfoItem(
              Icons.cake_outlined,
              'Birth Date',
              DateFormat('MMMM d, yyyy').format(user.birthDate!),
            ),
        ]),
        const SizedBox(height: 16),

        // Account info
        _buildInfoSection('Account', [
          _buildInfoItem(Icons.language, 'Language', user.language.toUpperCase()),
          _buildInfoItem(
            Icons.brightness_6_outlined,
            'Theme',
            user.colorMode.capitalize(),
          ),
          _buildInfoItem(
            Icons.verified_outlined,
            'Status',
            user.accountStatus.capitalize(),
          ),
        ]),
        const SizedBox(height: 24),

        // Settings button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Settings'),
          ),
        ),
        const SizedBox(height: 12),

        // Logout button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionCard(user) {
    final hasSubscription = user.hasActiveSubscription;

    return Card(
      color: hasSubscription
          ? AppColors.success.withOpacity(0.1)
          : AppColors.warning.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: hasSubscription ? AppColors.success : AppColors.warning,
              child: Icon(
                hasSubscription ? Icons.verified : Icons.star_outline,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasSubscription ? 'Premium Member' : 'Free Account',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    hasSubscription
                        ? '${user.subscriptionDaysRemaining ?? 0} days remaining'
                        : '${user.messagesCount} messages left',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (!hasSubscription)
              ElevatedButton(
                onPressed: () => context.push(AppRoutes.payment),
                child: const Text('Upgrade'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  Widget _buildEditForm(user) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Avatar with edit button
          EditableAvatarWidget(
            imageUrl: _photoPath != null ? null : user.photoUrl,
            name: user.fullName,
            size: 100,
            onEdit: _pickImage,
          ),
          if (_photoPath != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: Image.file(
                File(_photoPath!),
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Name fields
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _nameController,
                  label: 'First Name',
                  prefixIcon: const Icon(Icons.person_outline),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  controller: _surnameController,
                  label: 'Last Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Email
          CustomTextField(
            controller: _emailController,
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const Icon(Icons.email_outlined),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Phone
          CustomTextField(
            controller: _phoneController,
            label: 'Phone',
            keyboardType: TextInputType.phone,
            prefixIcon: const Icon(Icons.phone_outlined),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your phone';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Birth date
          GestureDetector(
            onTap: _selectBirthDate,
            child: AbsorbPointer(
              child: CustomTextField(
                label: 'Birth Date',
                prefixIcon: const Icon(Icons.cake_outlined),
                controller: TextEditingController(
                  text: _birthDate != null
                      ? DateFormat('MMMM d, yyyy').format(_birthDate!)
                      : '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}
