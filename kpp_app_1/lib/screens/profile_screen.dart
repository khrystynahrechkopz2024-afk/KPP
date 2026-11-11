import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../data/auth_repository.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Function(String)? onNavigate;
  final AuthRepository? authRepository;

  const ProfileScreen({
    super.key,
    this.onNavigate,
    this.authRepository,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AuthRepository? _authRepository;

  final List<String> _presetPhotos = [
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1517841905240-472988babdf9?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=200&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?q=80&w=200&auto=format&fit=crop',
  ];

  @override
  void initState() {
    super.initState();
    _authRepository = widget.authRepository;
  }

  AuthRepository get _repo => _authRepository ??= AuthRepository();

  Future<void> _handleSignOut() async {
    try {
      await _repo.signOut();
      if (mounted) {
        if (widget.onNavigate != null) {
          widget.onNavigate!('login');
        } else {
          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Помилка під час виходу: $e')),
        );
      }
    }
  }

  void _openEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(authRepository: _repo),
      ),
    ).then((_) {
      setState(() {});
    });
  }

  void _showPhotoSelectionSheet(BuildContext context) {
    String selectedUrl = _repo.currentUser?.photoURL ?? _presetPhotos.first;
    final urlController = TextEditingController(text: selectedUrl);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Зміна фото профілю',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Виберіть з готових HTTPS аватарів:',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 10),

                  // Preset photos row
                  SizedBox(
                    height: 64,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _presetPhotos.length,
                      itemBuilder: (context, index) {
                        final photo = _presetPhotos[index];
                        final isSelected = selectedUrl == photo;
                        return GestureDetector(
                          onTap: () {
                            setSheetState(() {
                              selectedUrl = photo;
                              urlController.text = photo;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 28,
                              backgroundImage: NetworkImage(photo),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Або введіть власне HTTPS посилання:',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: urlController,
                    onChanged: (val) {
                      setSheetState(() {
                        selectedUrl = val.trim();
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'https://images.unsplash.com/...',
                      prefixIcon: Icon(Icons.link, color: AppTheme.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Image Preview
                  if (selectedUrl.isNotEmpty) ...[
                    const Text(
                      'Попередній перегляд:',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.primaryBlue, width: 2),
                        ),
                        child: ClipOval(
                          child: Image.network(
                            selectedUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Center(
                              child: Icon(Icons.error_outline, color: AppTheme.errorRed),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  ElevatedButton(
                    onPressed: () async {
                      if (selectedUrl.isNotEmpty) {
                        final messenger = ScaffoldMessenger.of(context);
                        final nav = Navigator.of(ctx);
                        try {
                          await _repo.updatePhotoUrl(selectedUrl);
                          if (!mounted) return;
                          nav.pop();
                          setState(() {});
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Фото профілю успішно оновлено!')),
                          );
                        } catch (e) {
                          messenger.showSnackBar(
                            SnackBar(content: Text('Помилка: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('Зберегти фото'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String userEmail = 'khrystyna.hrechko@gmail.com';
    String userDisplayName = 'Христина Гречко';
    String? userPhotoUrl;

    try {
      final user = _repo.currentUser;
      if (user?.email != null && user!.email!.isNotEmpty) {
        userEmail = user.email!;
      }
      if (user?.displayName != null && user!.displayName!.isNotEmpty) {
        userDisplayName = user.displayName!;
      }
      if (user?.photoURL != null && user!.photoURL!.isNotEmpty) {
        userPhotoUrl = user.photoURL!;
      }
    } catch (_) {}

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Navigation Header Row with Edit Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Мій профіль',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Особисті дані й безпека',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: _openEditProfile,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.cardBorder),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Profile Overview Card with Avatar + Pencil Icon Badge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Row(
                  children: [
                    // Avatar Stack with Pencil Badge
                    Stack(
                      children: [
                        GestureDetector(
                          onTap: () => _showPhotoSelectionSheet(context),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFE0F2FE),
                              border: Border.all(color: AppTheme.cardBorder, width: 2),
                            ),
                            child: ClipOval(
                              child: (userPhotoUrl != null && userPhotoUrl.isNotEmpty)
                                  ? Image.network(
                                      userPhotoUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Center(
                                        child: Text(
                                          'ХГ',
                                          style: TextStyle(
                                            color: AppTheme.primaryBlue,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const Center(
                                      child: Text(
                                        'ХГ',
                                        style: TextStyle(
                                          color: AppTheme.primaryBlue,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => _showPhotoSelectionSheet(context),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryBlue,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userDisplayName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Product Designer · Київ',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppTheme.successGreen,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Профіль заповнено на 100%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.successGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Personal Data Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Персональні дані',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        GestureDetector(
                          onTap: _openEditProfile,
                          child: const Text(
                            'Редагувати',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInfoItem(
                      icon: Icons.mail_outline,
                      label: 'Email',
                      value: userEmail,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoItem(
                      icon: Icons.smartphone,
                      label: 'Телефон',
                      value: '+380 67 123 45 67',
                    ),
                    const SizedBox(height: 12),
                    _buildInfoItem(
                      icon: Icons.location_on_outlined,
                      label: 'Місто',
                      value: 'Київ, Україна',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Work Experience Card (Досвід роботи)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Досвід роботи',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildExperienceItem(
                      role: 'Senior Product Designer',
                      company: 'BrightTech · 2 роки',
                      period: '2024 - Дотепер',
                    ),
                    const Divider(height: 24, color: AppTheme.cardBorder),
                    _buildExperienceItem(
                      role: 'UI/UX Designer',
                      company: 'Lumen Labs · 1.5 роки',
                      period: '2022 - 2024',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Uploaded Resumes Card (Завантажені резюме)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Завантажені резюме',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildResumeItem(
                      fileName: 'Khrystyna_Hrechko_CV_2026.pdf',
                      fileSize: '2.4 MB · Головне резюме',
                    ),
                    const SizedBox(height: 10),
                    _buildResumeItem(
                      fileName: 'UX_Designer_Resume.pdf',
                      fileSize: '1.8 MB',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Edit Profile Button
              ElevatedButton.icon(
                onPressed: _openEditProfile,
                icon: const Icon(Icons.edit, size: 20),
                label: const Text('Редагувати профіль та пароль'),
              ),
              const SizedBox(height: 16),

              // Logout Row Button (Вийти з акаунту)
              Center(
                child: InkWell(
                  onTap: _handleSignOut,
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          color: AppTheme.errorRed,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Вийти з акаунту',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.errorRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        selectedIndex: 4,
        onNavigate: widget.onNavigate,
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2FE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExperienceItem({
    required String role,
    required String company,
    required String period,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.orangeBadgeBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.work_outline, color: AppTheme.orangeBadgeText, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                company,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Text(
          period,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildResumeItem({
    required String fileName,
    required String fileSize,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf, color: AppTheme.errorRed, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  fileSize,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.download_outlined, color: AppTheme.primaryBlue, size: 20),
        ],
      ),
    );
  }
}
