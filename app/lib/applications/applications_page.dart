import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/login_page.dart';
import '../loading.dart';
import '../theme.dart';
import 'application_form_page.dart';
import 'application_widgets.dart';
import 'applications_bloc.dart';
import 'applications_repository.dart';
import 'job_application.dart';

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApplicationsBloc(ApplicationsRepository(token))
        ..add(LoadApplications()),
      child: const _ApplicationsView(),
    );
  }
}

class _ApplicationsView extends StatelessWidget {
  const _ApplicationsView();

  Future<void> addApplication(BuildContext context) async {
    final bloc = context.read<ApplicationsBloc>();
    final data = await Navigator.push(
      context,
      smoothRoute<Map<String, dynamic>>(const ApplicationFormPage()),
    );
    if (data != null) bloc.add(AddApplication(data));
  }

  Future<void> openDetails(BuildContext context, JobApplication item) async {
    final bloc = context.read<ApplicationsBloc>();
    final action = await showDetails(context, item);
    if (action == null || !context.mounted) return;

    if (action == DetailsAction.edit) {
      final data = await Navigator.push(
        context,
        smoothRoute<Map<String, dynamic>>(ApplicationFormPage(item: item)),
      );
      if (data != null) bloc.add(EditApplication(item.id, data));
    } else {
      final yes = await confirm(
        context,
        title: 'Delete application?',
        text: 'Your application at ${item.company} will be removed.',
        action: 'Delete',
        danger: true,
      );
      if (yes) bloc.add(DeleteApplication(item.id));
    }
  }

  void goToLogin(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      smoothRoute<void>(const LoginPage()),
      (route) => false,
    );
  }

  Future<void> logout(BuildContext context) async {
    final yes = await confirm(
      context,
      title: 'Log out?',
      text: 'You can log in again at any time.',
      action: 'Log out',
    );
    if (!yes || !context.mounted) return;
    showLoading(context);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (context.mounted) goToLogin(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ApplicationsBloc, ApplicationsState>(
      listener: (context, state) {
        if (state.sessionExpired) {
          showMessage(context, 'Your session has expired. Please log in again.',
              error: true);
          goToLogin(context);
        } else if (state.message != null) {
          showMessage(context, state.message!, error: state.isError);
        }
      },
      builder: (context, state) {
        final width = MediaQuery.sizeOf(context).width;
        // Keeps the content centered on wide screens
        final side = width > 940 ? (width - 900) / 2 : 20.0;
        final sides = EdgeInsets.symmetric(horizontal: side);
        final bloc = context.read<ApplicationsBloc>();

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => addApplication(context),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Add application'),
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _Header(
                  state: state,
                  side: side,
                  onRefresh: () => bloc.add(LoadApplications()),
                  onLogout: () => logout(context),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 3,
                  child: state.busy && state.loaded
                      ? const LinearProgressIndicator()
                      : null,
                ),
              ),
              if (state.loaded && state.items.isNotEmpty)
                SliverToBoxAdapter(
                  child: _SearchAndFilters(state: state, side: side),
                ),
              SliverPadding(
                // Space at the bottom so the button never covers a card
                padding: sides.copyWith(top: 8, bottom: 96),
                sliver: SliverToBoxAdapter(child: _content(context, state)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, ApplicationsState state) {
    final bloc = context.read<ApplicationsBloc>();

    if (state.failed) {
      return InfoView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load your applications',
        text: 'Check your connection and try again.',
        buttonLabel: 'Try again',
        onPressed: () => bloc.add(LoadApplications()),
      );
    }
    if (!state.loaded) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 96),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.items.isEmpty) {
      return InfoView(
        icon: Icons.work_outline,
        title: 'No applications yet',
        text: 'Add the first job you applied for.',
        buttonLabel: 'Add application',
        onPressed: () => addApplication(context),
      );
    }
    if (state.visible.isEmpty) {
      return const InfoView(
        icon: Icons.search_off,
        title: 'Nothing found',
        text: 'Try another search or filter.',
      );
    }
    return Column(
      children: [
        for (final item in state.visible)
          ApplicationCard(
            key: ValueKey(item.id),
            item: item,
            onTap: () => openDetails(context, item),
            onStatus: (status) {
              if (status != item.status) bloc.add(UpdateStatus(item, status));
            },
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.state,
    required this.side,
    required this.onRefresh,
    required this.onLogout,
  });

  final ApplicationsState state;
  final double side;
  final VoidCallback onRefresh, onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(side, 20, side, 24),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'My applications',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  color: Colors.white,
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                ),
                IconButton(
                  tooltip: 'Log out',
                  color: Colors.white,
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _Stat('Total', state.count(null)),
                const SizedBox(width: 12),
                _Stat('Interviews', state.count(JobStatus.interview)),
                const SizedBox(width: 12),
                _Stat('Offers', state.count(JobStatus.offered)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0x1FFFFFFF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                '$value',
                key: ValueKey(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFCCFBF1), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  const _SearchAndFilters({required this.state, required this.side});
  final ApplicationsState state;
  final double side;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ApplicationsBloc>();
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(side, 17, side, 12),
          child: TextField(
            onChanged: (text) => bloc.add(SearchChanged(text)),
            decoration: const InputDecoration(
              hintText: 'Search company or position',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: side),
          child: Row(
            children: [
              for (final s in [null, ...JobStatus.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${s?.label ?? 'All'}  ${state.count(s)}'),
                    selected: state.filter == s,
                    showCheckmark: false,
                    selectedColor: AppColors.dark,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: state.filter == s ? Colors.white : AppColors.muted,
                    ),
                    onSelected: (_) => bloc.add(ChangeFilter(s)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
