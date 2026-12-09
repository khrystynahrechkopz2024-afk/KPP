import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widgets/application_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/stage_filter_bar.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/applications/applications_state.dart';
import '../../logic/load_status.dart';
import '../common/shell_scaffold.dart';
import 'application_details_screen.dart';
import 'seeker_shell.dart';

/// Заявки пошукача з фільтром за етапом розгляду.
class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мої заявки')),
      body: BlocBuilder<ApplicationsCubit, ApplicationsState>(
        builder: (context, state) {
          final cubit = context.read<ApplicationsCubit>();
          if (state.status == LoadStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == LoadStatus.failure) {
            return ErrorState(message: state.message ?? '', onRetry: cubit.load);
          }
          if (state.applications.isEmpty) {
            return EmptyState(
              icon: Icons.description_outlined,
              title: 'Заявок поки немає',
              message: 'Знайдіть вакансію та натисніть «Подати заявку».',
              actionLabel: 'До вакансій',
              onAction: () =>
                  ShellScaffold.openTab(context, SeekerShell.vacanciesTab),
            );
          }
          final visible = state.visible;
          return Column(
            children: [
              StageFilterBar(
                selected: state.stageFilter,
                onSelected: cubit.filterByStage,
              ),
              Expanded(
                child: visible.isEmpty
                    ? const EmptyState(
                        icon: Icons.filter_alt_off_outlined,
                        title: 'Немає заявок на цьому етапі',
                        message: 'Оберіть інший етап.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final application = visible[index];
                          return ApplicationCard(
                            application: application,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ApplicationDetailsScreen(
                                  applicationId: application.id,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
