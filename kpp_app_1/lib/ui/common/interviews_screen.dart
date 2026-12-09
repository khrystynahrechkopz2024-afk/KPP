import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/interview_card.dart';
import '../../data/models/interview.dart';
import '../../data/models/user_role.dart';
import '../../logic/interviews/interviews_cubit.dart';
import '../../logic/interviews/interviews_state.dart';
import '../../logic/load_status.dart';
import '../../logic/profile/profile_cubit.dart';
import 'interview_details_screen.dart';

/// Список співбесід із вкладками «Майбутні» та «Минулі».
class InterviewsScreen extends StatelessWidget {
  const InterviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isEmployer = context.select(
        (ProfileCubit c) => c.state.profile.role == UserRole.employer);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Співбесіди'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Майбутні'), Tab(text: 'Минулі')],
          ),
        ),
        body: BlocBuilder<InterviewsCubit, InterviewsState>(
          builder: (context, state) {
            switch (state.status) {
              case LoadStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case LoadStatus.failure:
                return ErrorState(
                  message: state.message ?? '',
                  onRetry: () => context.read<InterviewsCubit>().load(),
                );
              case LoadStatus.loaded:
                return TabBarView(
                  children: [
                    _InterviewList(
                      interviews: state.upcoming,
                      showCandidate: isEmployer,
                      emptyMessage: isEmployer
                          ? 'Щоб призначити співбесіду, відкрийте кандидата '
                              'у розділі «Кандидати».'
                          : 'Коли роботодавець запросить вас на співбесіду, '
                              'вона з\'явиться тут.',
                    ),
                    _InterviewList(
                      interviews: state.past,
                      showCandidate: isEmployer,
                      emptyMessage: 'Тут з\'являться проведені співбесіди.',
                    ),
                  ],
                );
            }
          },
        ),
      ),
    );
  }
}

class _InterviewList extends StatelessWidget {
  const _InterviewList({
    required this.interviews,
    required this.showCandidate,
    required this.emptyMessage,
  });

  final List<Interview> interviews;
  final bool showCandidate;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (interviews.isEmpty) {
      return EmptyState(
        icon: Icons.event_available_outlined,
        title: 'Співбесід немає',
        message: emptyMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: interviews.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final interview = interviews[index];
        return InterviewCard(
          interview: interview,
          showCandidate: showCandidate,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InterviewDetailsScreen(interviewId: interview.id),
            ),
          ),
        );
      },
    );
  }
}
