// screens/business_selector_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business.dart';
import '../providers/business_provider.dart';
import 'add_business_screen.dart';
import 'dashboard_screen.dart';
import 'tutorial_screen.dart';
import 'profile_screen.dart';
import '../services/auth_service.dart';

class BusinessSelectorScreen extends ConsumerStatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;
  final VoidCallback onLogout;

  const BusinessSelectorScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
    required this.onLogout,
  });

  @override
  ConsumerState<BusinessSelectorScreen> createState() => _BusinessSelectorScreenState();
}

class _BusinessSelectorScreenState extends ConsumerState<BusinessSelectorScreen> {
  bool _isLoading = false;
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(businessListProvider.notifier).refresh();
    });
  }

  void _checkFirstLaunch() {
    Future.delayed(Duration.zero, () {
      if (mounted) {
        setState(() {
        });
      }
    });
  }

  void _onBusinessTap(Business business) {
    if (kDebugMode) {
      print("Business tapped: ${business.name}");
    }

    setState(() {
      _isLoading = true;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(
          businessId: business.id,
        ),
      ),
    ).then((result) {
      setState(() {
        _isLoading = false;
      });
    });
  }

  Future<void> _navigateToProfile() async {
    final user = await _authService.getCurrentUser();
    if (user != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileScreen(
            user: user,
            onLogout: widget.onLogout,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final businesses = ref.watch(businessListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Business"),
        centerTitle: true,
        actions: [
          // Profile button
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: _navigateToProfile,
            tooltip: 'Profile',
          ),
          // Theme toggle button
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
            tooltip: widget.isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          ),
          // Tutorial button
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TutorialScreen(),
                ),
              );
            },
            tooltip: 'Show Tutorial',
          ),
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(businessListProvider.notifier).refresh();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Refreshing...'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          setState(() {
            _isLoading = true;
          });

          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddBusinessScreen(),
            ),
          );

          setState(() {
            _isLoading = false;
          });

          if (result == true) {
            ref.read(businessListProvider.notifier).refresh();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Business added! You can now select it.'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        tooltip: 'Add Business',
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading...'),
          ],
        ),
      )
          : businesses.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.business_center,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No businesses yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to add your first business',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TutorialScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.school),
              label: const Text('View Tutorial'),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: businesses.length,
        itemBuilder: (context, index) {
          final business = businesses[index];
          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue,
                child: Text(
                  business.name.isNotEmpty ? business.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                business.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(business.type),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => _onBusinessTap(business),
            ),
          );
        },
      ),
    );
  }
}