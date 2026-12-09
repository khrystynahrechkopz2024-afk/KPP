import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widgets/application_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/stage_filter_bar.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/applications/applications_state.dart';
import '../../logic/load_status.dart';
import 'candidate_details_screen.dart';

/// Заявки кандидатів на всі вакансії роботодавця.
class CandidatesScreen extends StatelessWidget {
  const CandidatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Кандидати')),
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
            return const EmptyState(
              icon: Icons.groups_outlined,
              title: 'Кандидатів поки немає',
              message: 'Заявки з\'являться тут, коли пошукачі відгукнуться '
                  'на ваші відкриті вакансії.',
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
                        title: 'Немає кандидатів на цьому етапі',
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
                            showCandidate: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CandidateDetailsScreen(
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
