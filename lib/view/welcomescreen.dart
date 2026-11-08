import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _WelcomeScreenstate();
}

class _WelcomeScreenstate extends State<WelcomeScreen> {
  static const Color ecoGreen = Color(0xFF09510A);
  static const Color navyText = Color(0xFF203D70);

  // Keeps content readable on tablets / desktop while filling phone screens.
  static const double maxContentWidth = 600;

  Widget featureCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String route,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.blueGrey, width: 2),
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(16),

        onTap: () {
          Navigator.pushNamed(context, route);
        },

        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),

          // Scale the content down rather than overflow if the tile is
          // squeezed (very small phones or large accessibility text).
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: iconColor, size: 40),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: navyText,
                  ),
                ),
                const SizedBox(height: 6),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.blueGrey,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.white70,

        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.energy_savings_leaf, color: ecoGreen, size: 32),

            SizedBox(width: 10),

            Flexible(
              child: Text(
                'EcoPulse',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 26,
                  color: ecoGreen,
                ),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: ecoGreen),
            onPressed: () {
              // Settings will be implemented later.
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout, color: ecoGreen),
            tooltip: 'Sign Out',

            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              if (!context.mounted) return;

              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/', (route) => false);
            },
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),

              child: Column(
                children: [
                  // The sparkle icon flows inline with the heading so the
                  // heading can wrap onto two lines on narrow phones.
                  const Text.rich(
                    TextSpan(
                      text: 'Welcome to a Smarter Living ',
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(Icons.auto_awesome, color: ecoGreen),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Monitor the energy consumption, explore household trends, and discover intelligent predictions to plan for tomorrow.',
                    textAlign: TextAlign.center,
                  ),

                  // Image scales with the screen instead of a fixed 500px.
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    margin: const EdgeInsets.all(10.0),
                    constraints: BoxConstraints(
                      maxHeight: (screenHeight * 0.4).clamp(160.0, 500.0),
                    ),
                    child: Image.asset('images/house.png', fit: BoxFit.contain),
                  ),

                  const SizedBox(height: 16),

                  // explore features heading
                  const Text(
                    'Explore Features',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: navyText,
                    ),
                  ),

                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,

                    children: [
                      featureCard(
                        icon: Icons.dashboard_outlined,
                        iconColor: Colors.blue,
                        label: 'Dashboard',
                        route: '/dashboard',
                      ),
                      featureCard(
                        icon: Icons.pie_chart_outline,
                        iconColor: Colors.green,
                        label: 'Energy Breakdown',
                        route: '/energy-breakdown',
                      ),
                      featureCard(
                        icon: Icons.history,
                        iconColor: Colors.purple,
                        label: 'Usage History',
                        route: '/usage-history',
                      ),
                      featureCard(
                        icon: Icons.auto_graph,
                        iconColor: Colors.orange,
                        label: 'Predictions',
                        route: '/predictions',
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/dashboard');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF416DBA),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
