// lib/screens/menu/menu_management_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cafe_provider.dart';
import '../../theme/app_colors.dart';
import '../dashboard/dashboard_controller.dart';
import 'widgets/menu_app_bar.dart';
import 'widgets/menu_fab.dart';
import 'widgets/menu_items_tab.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen>
    with TickerProviderStateMixin {
  late AnimationController _fabController;
  String _searchQuery = '';
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeData();
  }

  void _initializeData() {
    if (!_hasInitialized) {
      final provider = Provider.of<CafeProvider>(context, listen: false);
      provider.loadItems();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          provider.loadOffers();
        }
      });
      _hasInitialized = true;
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _initializeControllers() {
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  void _disposeControllers() {
    _fabController.dispose();
  }

  void _updateSearchQuery(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          final controller = context.read<DashboardController>();
          if (controller.canGoBack) {
            controller.goBack();
          } else {
            controller.changeTab(0); // Fallback to home
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Column(
            children: [
              MenuAppBar(
                searchQuery: _searchQuery,
                onSearchChanged: _updateSearchQuery,
              ),
              Expanded(
                child: MenuItemsList(
                  searchQuery: _searchQuery,
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: MenuFab(fabController: _fabController),
      ),
    );
  }
}
