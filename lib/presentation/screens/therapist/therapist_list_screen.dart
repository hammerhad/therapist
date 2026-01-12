import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/therapist_entity.dart';
import '../../providers/therapist_provider.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';

class TherapistListScreen extends ConsumerStatefulWidget {
  const TherapistListScreen({super.key});

  @override
  ConsumerState<TherapistListScreen> createState() =>
      _TherapistListScreenState();
}

class _TherapistListScreenState extends ConsumerState<TherapistListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(therapistListProvider.notifier).loadTherapists(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(therapistListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Therapists'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(therapistListProvider.notifier).refresh(),
        child: _buildBody(state),
      ),
    );
  }

  Widget _buildBody(TherapistListState state) {
    if (state.isLoading && state.therapists.isEmpty) {
      return const LoadingWidget();
    }

    if (state.error != null && state.therapists.isEmpty) {
      return ErrorDisplayWidget(
        message: state.error!,
        onRetry: () => ref.read(therapistListProvider.notifier).loadTherapists(),
      );
    }

    if (state.therapists.isEmpty) {
      return const EmptyStateWidget(
        message: 'No therapists available',
        subtitle: 'Please check back later',
        icon: Icons.people_outline,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.therapists.length,
      itemBuilder: (context, index) {
        final therapist = state.therapists[index];
        return _TherapistCard(
          therapist: therapist,
          onTap: () => context.push('/therapists/${therapist.id}'),
        );
      },
    );
  }
}

class _TherapistCard extends StatelessWidget {
  final TherapistEntity therapist;
  final VoidCallback onTap;

  const _TherapistCard({
    required this.therapist,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AvatarWidget(
                    imageUrl: therapist.photoUrl,
                    name: therapist.name,
                    size: 64,
                    borderRadius: 16,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          therapist.name,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          therapist.fieldOfWork,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: AppColors.starFilled,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              therapist.formattedRating,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.people_outline,
                              size: 16,
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${therapist.clientsServed}+ clients',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              if (therapist.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  therapist.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildChip(
                    context,
                    therapist.styleDisplayName,
                    Icons.psychology_outlined,
                  ),
                  _buildChip(
                    context,
                    '${therapist.yearsInField} years',
                    Icons.work_outline,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }
}
