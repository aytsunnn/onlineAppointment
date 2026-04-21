import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/service_service.dart';
import '../../models/service_model.dart';
import '../../core/theme/glass_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../../widgets/common_widgets.dart';
import 'service_detail_screen.dart';
import 'my_appointments_screen.dart';
import 'profile_screen.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({super.key});

  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  final _serviceService = ServiceService();
  final _searchController = TextEditingController();
  List<ServiceModel>? _services;
  List<ServiceModel>? _filteredServices;
  bool _isLoading = true;
  int _currentIndex = 0;
  String _selectedCategory = 'Все';

  final List<String> _categories = [
    'Все',
    'Стрижка',
    'Маникюр',
    'Педикюр',
    'Массаж',
    'Косметология',
  ];

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    try {
      final services = await _serviceService.getServices();
      setState(() {
        _services = services;
        _filteredServices = services;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  void _filterServices() {
    if (_services == null) return;

    setState(() {
      _filteredServices = _services!.where((service) {
        final matchesSearch = _searchController.text.isEmpty ||
            service.name
                .toLowerCase()
                .contains(_searchController.text.toLowerCase()) ||
            (service.description?.toLowerCase() ?? '')
                .contains(_searchController.text.toLowerCase());

        final matchesCategory = _selectedCategory == 'Все' ||
            service.name
                .toLowerCase()
                .contains(_selectedCategory.toLowerCase());

        return matchesSearch && matchesCategory && service.isActive;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(_currentIndex == 0
            ? 'Услуги'
            : _currentIndex == 1
                ? 'Мои записи'
                : 'Профиль'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => context.read<AuthProvider>().signOut(),
            tooltip: 'Выйти',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.brightness == Brightness.light
                  ? AppColors.lightBackground
                  : AppColors.darkBackground,
              theme.brightness == Brightness.light
                  ? AppColors.primary.withOpacity(0.05)
                  : AppColors.primary.withOpacity(0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: _buildBody(),
        ),
      ),
      bottomNavigationBar: GlassBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.spa_outlined),
            activeIcon: Icon(Icons.spa),
            label: 'Услуги',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Записи',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildServicesTab();
      case 1:
        return const MyAppointmentsScreen();
      case 2:
        return const ProfileScreen();
      default:
        return _buildServicesTab();
    }
  }

  Widget _buildServicesTab() {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;

    return RefreshIndicator(
      onRefresh: _loadServices,
      child: CustomScrollView(
        slivers: [
          // Приветствие
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: GlassContainer(
                blur: 10,
                opacity: 0.15,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.spa_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Привет, ${user?.name ?? ""}!',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Выберите услугу для записи',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Поиск
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: GlassContainer(
                blur: 10,
                opacity: 0.15,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) {
                    setState(() {});
                    _filterServices();
                  },
                  decoration: InputDecoration(
                    hintText: 'Поиск услуг...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              _filterServices();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

          // Категории
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = category == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: GlassContainer(
                      blur: 10,
                      opacity: isSelected ? 0.2 : 0.1,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCategory = category;
                              _filterServices();
                            });
                          },
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              gradient:
                                  isSelected ? AppColors.primaryGradient : null,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Center(
                              child: Text(
                                category,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : theme.textTheme.bodyLarge?.color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

          // Список услуг
          _isLoading
              ? const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              : _filteredServices == null || _filteredServices!.isEmpty
                  ? SliverFillRemaining(
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Услуги не найдены',
                        subtitle:
                            'Попробуйте изменить фильтры или поисковый запрос',
                        actionText: 'Сбросить фильтры',
                        onAction: () {
                          setState(() {
                            _selectedCategory = 'Все';
                            _searchController.clear();
                            _filterServices();
                          });
                        },
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final service = _filteredServices![index];
                            return ServiceCard(
                              title: service.name,
                              description: service.description,
                              price: service.price,
                              durationMinutes: service.durationMinutes,
                              imageUrl: service.imageUrl,
                              isActive: service.isActive,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ServiceDetailScreen(
                                      service: service,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          childCount: _filteredServices!.length,
                        ),
                      ),
                    ),
        ],
      ),
    );
  }
}
