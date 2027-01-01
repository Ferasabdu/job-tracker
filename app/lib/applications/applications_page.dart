import 'package:app/applications/applications_bloc.dart';
import 'package:app/applications/applications_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/applications/add_application_page.dart';
import '../auth/login_page.dart';
import '../loading.dart';

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key, required this.token});

  final String token;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ApplicationsBloc(ApplicationsRepository(token))
            ..add(LoadApplications()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Applications'),
          actions: [
            Builder(
              builder: (context) {
                final bloc = context.read<ApplicationsBloc>();
                return SearchAnchor(
                  builder: (_, controller) => IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: controller.openView,
                  ),
                  suggestionsBuilder: (_, controller) {
                    final state = bloc.state;
                    if (state is! ApplicationsLoaded) return <Widget>[];
                    final q = controller.text.toLowerCase();
                    return <Widget>[
                      for (final a in state.items)
                        if ('${a['company']} ${a['position']}'
                            .toLowerCase()
                            .contains(q))
                          ListTile(
                            title: Text(a['company']),
                            subtitle: Text(a['position']),
                            onTap: () {
                              controller.closeView(null);
                              showDetails(context, bloc, a);
                            },
                          ),
                    ];
                  },
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Confirm Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  showLoading(context);
                  await Future.delayed(const Duration(milliseconds: 500));
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                }
              },
            ),
          ],

          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56.0),
            child: BlocBuilder<ApplicationsBloc, ApplicationsState>(
              builder: (context, state) {
                final bloc = context.read<ApplicationsBloc>();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      for (final status in [
                        null,
                        'applied',
                        'interview',
                        'offered',
                        'rejected',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(
                              status == 'offered' ? 'offer' : (status ?? 'all'),
                            ),
                            selected: bloc.filter == status,
                            onSelected: (_) {
                              bloc.add(ChangeFilter(status));
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),

        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () async {
              final bloc = context.read<ApplicationsBloc>();
              final data = await Navigator.of(context)
                  .push<Map<String, String>>(
                    MaterialPageRoute(
                      builder: (_) => const AddApplicationPage(),
                    ),
                  );
              if (data != null) {
                bloc.add(AddApplication(data));
              }
            },
            child: const Icon(Icons.add),
          ),
        ),
        body: BlocBuilder<ApplicationsBloc, ApplicationsState>(
          builder: (context, state) => switch (state) {
            ApplicationsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ApplicationsError() => const Center(
              child: Text('Error loading applications'),
            ),
            ApplicationsLoaded(:final items) => ListView(
              children: [
                for (final a in items)
                  Card(
                    child: ListTile(
                      onTap: () => showDetails(
                        context,
                        context.read<ApplicationsBloc>(),
                        a,
                      ),
                      title: Text(a['company']),
                      subtitle: Text('${a['position']}  . ${a['applied_on']}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PopupMenuButton<String>(
                            onSelected: (status) => context
                                .read<ApplicationsBloc>()
                                .add(UpdateApplicationStatus(a, status)),
                            itemBuilder: (_) => [
                              for (final s in [
                                'applied',
                                'interview',
                                'offered',
                                'rejected',
                              ])
                                PopupMenuItem(
                                  value: s,
                                  child: Text(
                                    s == 'offered'
                                        ? 'Offer'
                                        : s[0].toUpperCase() + s.substring(1),
                                  ),
                                ),
                            ],
                            child: Chip(
                              label: Text(
                                a['status'] == 'offered'
                                    ? 'offer'
                                    : a['status'],
                              ),
                              backgroundColor: switch (a['status']) {
                                'interview' => const Color(0xFFFEF3C7),
                                'offered' => const Color(0xFFDCFCE7),
                                'rejected' => const Color(0xFFFEE2E2),
                                _ => const Color(0xFFE0F2FE),
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              final bloc = context.read<ApplicationsBloc>();
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text('Confirm Delete'),
                                  content: const Text(
                                    'Are you sure you want to delete this application?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(
                                        dialogContext,
                                      ).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(dialogContext).pop(true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                bloc.add(DeleteApplication(a['id']));
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          },
        ),
      ),
    );
  }
}

Future<void> showDetails(
  BuildContext context,
  ApplicationsBloc bloc,
  dynamic a,
) async {
  final edit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(a['company']),
      content: Text(
        'Position: ${a['position']}\n'
        'Applied on: ${a['applied_on']}\n'
        'Status: ${a['status']}\n'
        'Link: ${a['url'] ?? '-'}\n'
        'Notes: ${a['notes'] ?? '-'}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Edit'),
        ),
      ],
    ),
  );
  if (edit != true || !context.mounted) return;
  final data = await Navigator.push<Map<String, String>>(
    context,
    MaterialPageRoute(builder: (_) => AddApplicationPage(item: a)),
  );
  if (data != null) bloc.add(EditApplication(a['id'], data));
}
