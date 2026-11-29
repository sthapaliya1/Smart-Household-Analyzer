import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../controller/session_controller.dart';
import 'app_theme.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _WelcomeScreenstate();
}

/// Data for one "Explore Features" entry.
class _Feature {
  final String label;
  final IconData icon;
  final Color color;
  final String route;

  const _Feature(this.label, this.icon, this.color, this.route);
}

const List<_Feature> _features = [
  _Feature('Dashboard', Icons.dashboard_outlined, Colors.blue, '/dashboard'),
  _Feature(
    'Energy Breakdown',
    Icons.pie_chart_outline,
    Colors.green,
    '/energy-breakdown',
  ),
  _Feature('Usage History', Icons.history, Colors.purple, '/usage-history'),
  _Feature('Predictions', Icons.auto_graph, Colors.orange, '/predictions'),
];

/// Below this width the features show as a ListTile list instead of a grid.
const double _narrowBreakpoint = 600;

/// Content never stretches wider than this on large displays.
const double _maxContentWidth = 1100;

class _WelcomeScreenstate extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: context.backgroundColor,

      appBar: AppBar(
        centerTitle: false,
        backgroundColor: context.themed(
          Colors.white70,
          const Color(0xFF121212),
        ),

        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.energy_savings_leaf, //icon for app
              color: context.ecoGreenColor,
              size: 40,
            ),

            const SizedBox(width: 10),

            Flexible(
              child: Text(
                'EcoPulse',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 30,
                  color: context.ecoGreenColor,
                ),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            icon: Icon(
              context.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: context.ecoGreenColor,
            ),
            tooltip: context.isDarkMode ? 'Light Mode' : 'Dark Mode',
            onPressed: sessionController.toggleDarkMode,
          ),

          IconButton(
            icon: Icon(Icons.logout, color: context.ecoGreenColor),
            tooltip: 'Sign Out',

            onPressed: () async {
              await sessionController.signOut();

              if (!context.mounted) return;

              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/', (route) => false);
            },
          ),
        ],
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < _narrowBreakpoint;
            final horizontalPadding = isNarrow ? 16.0 : 32.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildIntroText(
                        context,
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                      ),

                      const SizedBox(height: 16),

                      // Image scales with the screen rather than a fixed 500px.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: math.min(screenHeight * 0.45, 500),
                        ),
                        child: Image.asset(
                          'images/house.png',
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // explore features heading
                      Text(
                        'Explore Features',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: context.navyColor,
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (isNarrow)
                        _buildFeatureList(context)
                      else
                        _buildFeatureGrid(context, constraints.maxWidth),

                      const SizedBox(height: 24),

                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 500),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/dashboard');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF416DBA),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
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
                        ),
                      ),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Headline and subtitle. Sizes are picked from both width and height so
  /// a phone in landscape (wide but short) is treated as a small screen too.
  Widget _buildIntroText(
    BuildContext context, {
    required double width,
    required double height,
  }) {
    final isVerySmall = width < 360;
    final isCompact = width < _narrowBreakpoint || height < 500;

    final double headlineSize = isVerySmall ? 22 : (isCompact ? 24 : 30);
    final double subtitleSize = isCompact ? 14 : 16;

    return Center(
      // Keeps lines a readable length instead of one long line across a
      // landscape phone or a desktop window.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              Text(
                'Welcome to a Smarter Living',
                textAlign: TextAlign.center,
                softWrap: true,
                style: TextStyle(
                  fontSize: headlineSize,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  color: context.textColor,
                ),
              ),

              SizedBox(height: isCompact ? 6 : 10),

              Text(
                'Monitor the energy consumption, explore household trends, '
                'and discover intelligent predictions to plan for tomorrow.',
                textAlign: TextAlign.center,
                softWrap: true,
                style: TextStyle(
                  fontSize: subtitleSize,
                  height: 1.4,
                  color: context.softTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  RoundedRectangleBorder _cardShape() => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: const BorderSide(color: Colors.blueGrey, width: 2),
  );

  /// Small screens: one ListTile per row. ListTile sizes itself to its
  /// content, so it can't overflow and long labels wrap.
  Widget _buildFeatureList(BuildContext context) {
    return Column(
      children: [
        for (final feature in _features)
          Card(
            color: context.cardColor,
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: _cardShape(),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: Icon(feature.icon, color: feature.color, size: 36),
              title: Text(
                feature.label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: context.navyColor,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.blueGrey,
                size: 16,
              ),
              onTap: () => Navigator.pushNamed(context, feature.route),
            ),
          ),
      ],
    );
  }

  /// Wider screens: grid with a fixed tile height (mainAxisExtent) instead of
  /// an aspect ratio, so tiles never get too short to fit their content.
  Widget _buildFeatureGrid(BuildContext context, double width) {
    final crossAxisCount = width >= 900 ? 4 : 2;

    return GridView.builder(
      itemCount: _features.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 150,
      ),
      itemBuilder: (context, index) {
        final feature = _features[index];
        return Card(
          color: context.cardColor,
          elevation: 2,
          margin: EdgeInsets.zero,
          shape: _cardShape(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.pushNamed(context, feature.route),
            child: Padding(
              padding: const EdgeInsets.all(12),
              // scaleDown keeps the content inside the tile even with
              // large system font sizes.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(feature.icon, color: feature.color, size: 48),
                    const SizedBox(height: 8),
                    Text(
                      feature.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: context.navyColor,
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
      },
    );
  }
}
