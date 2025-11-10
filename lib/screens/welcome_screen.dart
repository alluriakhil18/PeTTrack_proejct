// this screen is used to display the welcome screen of the app which is the first screen that the user sees

import 'package:flutter/material.dart';
import 'auth_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Hero Image Section with M3 styling
                    Container(
                      margin: const EdgeInsets.all(16.0),
                      height: 320,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        image: const DecorationImage(
                          image: NetworkImage(
                            "https://lh3.googleusercontent.com/aida-public/AB6AXuCJNnau4aCwzu3DqHCnWuADL9F2ogtW-mebvn47Es7P5LF3K_noYwiMLGLqmVn7Zz_L0UoSR4U-J4g3Q8BJdgPkiA4yvfBDu4_p_8N5TtCIp00MwznmMXiNvJiUysPMktgciQxeQDIBRjXPOhqlz_g4-I7IZRT51BgjnbnbbjYqB5-W0cu1TwtSffaAtZJyYyAf5EryiZ-7pkK1zsJMo4phKmjYtTtACRckfknAKRbgRBwi7qufchf4DHrxbZ3ZTYrCxwxdvrxc-g",
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    // Title Section with M3 typography
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 20.0),
                      child: Text(
                        'Find Your Lost Pet Quickly and Safely',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Features List with M3 styling
                    _buildFeatureItem(
                      context: context,
                      icon: Icons.location_on_outlined,
                      title: 'Real-Time Tracking',
                      description:
                          'Track your pet\'s location in real-time with our advanced GPS technology.',
                    ),

                    _buildFeatureItem(
                      context: context,
                      icon: Icons.devices_outlined,
                      title: 'Live Map Network',
                      description:
                          'Join our network of users to expand your search area and increase your chances of finding your pet.',
                    ),

                    _buildFeatureItem(
                      context: context,
                      icon: Icons.qr_code_2_outlined,
                      title: 'QR Code Integration',
                      description:
                          'Use our QR code tags to easily identify your pet and provide contact information to finders.',
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Bottom Section with M3 Button
            Container(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AuthScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text(
                    'Get Started',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Container with M3 styling
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: colorScheme.onPrimaryContainer,
              size: 28,
            ),
          ),

          const SizedBox(width: 16),

          // Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Example usage in main.dart or app.dart
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Tracking App',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily:
            'Plus Jakarta Sans', // You can add this font to pubspec.yaml
      ),
      home: const WelcomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
