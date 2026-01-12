import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/dialogs/message_limit_dialog.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(dashboardProvider.notifier).loadDashboard(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
        child: _buildBody(dashboardState),
      ),
    );
  }

  Widget _buildBody(DashboardState state) {
    if (state.isLoading && state.dashboard == null) {
      return const LoadingWidget();
    }

    if (state.error != null && state.dashboard == null) {
      return ErrorDisplayWidget(
        message: state.error!,
        onRetry: () => ref.read(dashboardProvider.notifier).loadDashboard(),
      );
    }

    final dashboard = state.dashboard;
    if (dashboard == null) {
      return const EmptyStateWidget(
        message: 'Unable to load dashboard',
        icon: Icons.dashboard_outlined,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome card
          _buildWelcomeCard(dashboard.user.name),
          const SizedBox(height: 24),

          // Message limit warning
          if (dashboard.limitReached)
            _buildLimitWarningCard()
          else if (!dashboard.user.hasActiveSubscription)
            _buildMessagesRemainingCard(dashboard.user.messagesCount),

          const SizedBox(height: 24),

          // Subscription status
          if (dashboard.user.hasActiveSubscription)
            _buildSubscriptionCard(
              dashboard.user.subscriptionEndDate,
              dashboard.user.subscriptionDaysRemaining,
            ),

          // Quick actions
          _buildQuickActions(),
          const SizedBox(height: 24),

          // Top therapists
          if (dashboard.therapists.isNotEmpty) ...[
            Text(
              'Your Therapists',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...dashboard.therapists.map((therapist) => _buildTherapistCard(
                  therapist.id,
                  therapist.name,
                  therapist.fieldOfWork,
                  therapist.photoUrl,
                  therapist.rating,
                )),
          ],
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(String name) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$greeting,',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'How are you feeling today?',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitWarningCard() {
    return Card(
      color: AppColors.error.withOpacity(0.1),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.error,
          child: Icon(Icons.warning, color: Colors.white),
        ),
        title: const Text('Message Limit Reached'),
        subtitle: const Text('Subscribe to continue chatting'),
        trailing: ElevatedButton(
          onPressed: () => context.push(AppRoutes.payment),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
          ),
          child: const Text('Subscribe'),
        ),
      ),
    );
  }

  Widget _buildMessagesRemainingCard(int remaining) {
    return Card(
      color: remaining <= 3
          ? AppColors.warning.withOpacity(0.1)
          : AppColors.info.withOpacity(0.1),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: remaining <= 3 ? AppColors.warning : AppColors.info,
          child: Text(
            '$remaining',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: const Text('Free Messages Remaining'),
        subtitle: Text('$remaining message${remaining == 1 ? '' : 's'} left'),
        trailing: TextButton(
          onPressed: () => context.push(AppRoutes.payment),
          child: const Text('Get Unlimited'),
        ),
      ),
    );
  }

  Widget _buildSubscriptionCard(DateTime? endDate, int? daysRemaining) {
    return Card(
      color: AppColors.success.withOpacity(0.1),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.success,
          child: Icon(Icons.check, color: Colors.white),
        ),
        title: const Text('Active Subscription'),
        subtitle: Text(
          daysRemaining != null
              ? '$daysRemaining days remaining'
              : 'Unlimited access',
        ),
        trailing: const Icon(Icons.verified, color: AppColors.success),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.chat_bubble_outline,
                label: 'Start Chat',
                onTap: () => context.go(AppRoutes.chat),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                icon: Icons.history,
                label: 'Chat History',
                onTap: () => context.push(AppRoutes.chatSessions),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                icon: Icons.people_outline,
                label: 'Therapists',
                onTap: () => context.go(AppRoutes.therapistList),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, size: 32, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTherapistCard(
    int id,
    String name,
    String specialty,
    String? photoUrl,
    double rating,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: AvatarWidget(
          imageUrl: photoUrl,
          name: name,
          size: 48,
        ),
        title: Text(name),
        subtitle: Text(specialty),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: AppColors.starFilled, size: 16),
            const SizedBox(width: 4),
            Text(rating.toStringAsFixed(1)),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () => context.push('/therapists/$id'),
      ),
    );
  }
}
