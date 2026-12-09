import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_tile.dart';
import '../../logic/company/company_cubit.dart';
import '../../logic/company/company_state.dart';
import '../../logic/load_status.dart';
import 'company_form_screen.dart';

/// Перегляд профілю компанії роботодавця.
class CompanyScreen extends StatelessWidget {
  const CompanyScreen({super.key});

  void _openForm(BuildContext context, {bool edit = false}) {
    final company = context.read<CompanyCubit>().state.company;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CompanyFormScreen(existing: edit ? company : null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompanyCubit, CompanyState>(
      builder: (context, state) {
        final company = state.company;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Моя компанія'),
            actions: [
              if (company != null)
                IconButton(
                  tooltip: 'Редагувати',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openForm(context, edit: true),
                ),
            ],
          ),
          body: switch (state.status) {
            LoadStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            LoadStatus.failure => ErrorState(
                message: state.message ?? '',
                onRetry: context.read<CompanyCubit>().load,
              ),
            LoadStatus.loaded => company == null
                ? EmptyState(
                    icon: Icons.apartment_outlined,
                    title: 'Компанію ще не створено',
                    message: 'Профіль компанії бачать кандидати у ваших '
                        'вакансіях.',
                    actionLabel: 'Створити компанію',
                    onAction: () => _openForm(context),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: AppTheme.blueSoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      company.initials,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      company.name,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 28),
                              InfoTile(
                                icon: Icons.location_on_outlined,
                                label: 'Місто',
                                value: company.city,
                              ),
                              InfoTile(
                                icon: Icons.language,
                                label: 'Вебсайт',
                                value: company.website,
                              ),
                              InfoTile(
                                icon: Icons.mail_outline,
                                label: 'Email для кандидатів',
                                value: company.email,
                              ),
                              InfoTile(
                                icon: Icons.info_outline,
                                label: 'Про компанію',
                                value: company.description,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          },
        );
      },
    );
  }
}
