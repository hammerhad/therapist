import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/therapist_provider.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';

class TherapistDetailsScreen extends ConsumerWidget {
  final int therapistId;

  const TherapistDetailsScreen({
    super.key,
    required this.therapistId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(therapistDetailsProvider(therapistId));

    return Scaffold(
      body: _buildBody(context, ref, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    TherapistDetailsState state,
  ) {
    if (state.isLoading && state.therapist == null) {
      return const LoadingWidget();
    }

    if (state.error != null && state.therapist == null) {
      return ErrorDisplayWidget(
        message: state.error!,
        onRetry: () =>
            ref.read(therapistDetailsProvider(therapistId).notifier).loadTherapist(therapistId),
      );
    }

    final therapist = state.therapist;
    if (therapist == null) {
      return const EmptyStateWidget(
        message: 'Therapist not found',
        icon: Icons.person_off_outlined,
      );
    }

    return CustomScrollView(
      slivers: [
        // App bar with image
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (therapist.photoUrl != null && therapist.photoUrl!.isNotEmpty)
                  Image.network(
                    therapist.photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholderImage(context, therapist.name),
                  )
                else
                  _buildPlaceholderImage(context, therapist.name),
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                ),
                // Name and specialty
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        therapist.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        therapist.fieldOfWork,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      context,
                      '${therapist.rating}',
                      'Rating',
                      Icons.star,
                      AppColors.starFilled,
                    ),
                    _buildStatItem(
                      context,
                      '${therapist.clientsServed}+',
                      'Clients',
                      Icons.people_outline,
                      AppColors.primary,
                    ),
                    _buildStatItem(
                      context,
                      '${therapist.yearsInField}',
                      'Years',
                      Icons.work_outline,
                      AppColors.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // About section
                Text(
                  'About',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  therapist.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                ),
                const SizedBox(height: 24),

                // Specialization
                Text(
                  'Specialization',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildTag(context, therapist.fieldOfWork),
                    _buildTag(context, therapist.style),
                    _buildTag(context, therapist.experienceLevel),
                  ],
                ),
                const SizedBox(height: 24),

                // Therapy style
                Text(
                  'Therapy Style',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.psychology_outlined,
                          size: 40,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                therapist.styleDisplayName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getStyleDescription(therapist.style),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 100), // Space for bottom button
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderImage(BuildContext context, String name) {
    return Container(
      color: AppColors.primaryLight.withOpacity(0.3),
      child: Center(
        child: Icon(
          Icons.person,
          size: 100,
          color: AppColors.primary.withOpacity(0.5),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildTag(BuildContext context, String label) {
    return Chip(
      label: Text(label),
      backgroundColor:
          Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
    );
  }

  String _getStyleDescription(String style) {
    switch (style.toLowerCase()) {
      case 'supportive':
        return 'Focuses on providing emotional support and encouragement';
      case 'challenging':
        return 'Helps you push boundaries and grow through challenges';
      case 'analytical':
        return 'Uses logic and analysis to help understand patterns';
      case 'empathetic':
        return 'Creates a safe space with deep emotional understanding';
      default:
        return 'Personalized approach tailored to your needs';
    }
  }
}
