// screens/update_screen.dart
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateScreen extends StatefulWidget {
  const UpdateScreen({super.key});

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  PackageInfo? packageInfo;
  bool isChecking = true;
  bool updateAvailable = false;
  String latestVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _checkVersion();
  }

  Future<void> _checkVersion() async {
    packageInfo = await PackageInfo.fromPlatform();

    // Simulate checking for updates
    await Future.delayed(const Duration(seconds: 1));

    // In a real app, you'd check against a server
    // For now, we'll just show current version
    setState(() {
      isChecking = false;
      // Simulate update available for demo
      updateAvailable = false;
    });
  }

  Future<void> _launchStore() async {
    // In a real app, you'd launch Play Store/App Store
    final url = Uri.parse('https://play.google.com/store/apps/details?id=com.example.cost_craft');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Updates'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.update, size: 64, color: Colors.blue),
                    const SizedBox(height: 16),
                    if (isChecking)
                      const Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Checking for updates...'),
                        ],
                      )
                    else if (updateAvailable)
                      Column(
                        children: [
                          const Text(
                            'Update Available!',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                          const SizedBox(height: 8),
                          Text('New version: $latestVersion'),
                          const SizedBox(height: 16),
                          const Text(
                            '• Performance improvements\n• Bug fixes\n• New features',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _launchStore,
                            icon: const Icon(Icons.system_update),
                            label: const Text('Update Now'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              minimumSize: const Size(double.infinity, 45),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            'App is up to date',
                            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Version: ${packageInfo?.version ?? '1.0.0'}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (packageInfo != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Build: ${packageInfo?.buildNumber ?? '1'}',
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'What\'s New in 1.0.0',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('• Production cost tracking with FIFO'),
                    const Text('• Recipe management with wastage'),
                    const Text('• Profit analysis per recipe'),
                    const Text('• Export to CSV and JSON'),
                    const Text('• Dark mode support'),
                    const Text('• Low stock alerts'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}