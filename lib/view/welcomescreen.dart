import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _WelcomeScreenstate();
}

class _WelcomeScreenstate extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.white70,

        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.energy_savings_leaf, color: Color(0xFF09510A), size: 35),

            SizedBox(width: 10),

            Text(
              'EcoPulse',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 30,
                color: Color(0xFF09510A),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Color(0xFF09510A)),
            onPressed: () {
              // Settings will be implemented later.
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF09510A)),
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

      body: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to a Smarter Living',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),

                SizedBox(width: 5),
                Icon(Icons.auto_awesome, color: Color.fromARGB(255, 9, 81, 10)),
              ],
            ),
            Text(
              'Monitor the energy consumption, explore household trends, and discover intelligent predictions to plan for tomorrow.',
            ),

            Container(
              padding: const EdgeInsets.all(10.0),
              margin: const EdgeInsets.all(10.0),
              height: 500.0,
              child: Image.asset('images/house.png'),
            ),

            const SizedBox(height: 28),

            // explore features heading
            const Text(
              'Explore Features',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: Color(0xFF203D70),
              ),
            ),

            const SizedBox(height: 10),

            // dashboard
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),

              padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 5),

              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 4.0,

              children: [
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.blueGrey, width: 2),
                  ),

                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),

                    onTap: () {
                      Navigator.pushNamed(context, '/dashboard');
                    },

                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.dashboard_outlined,
                          color: Colors.blue,
                          size: 40,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Dashboard',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF203D70),
                          ),
                        ),
                        SizedBox(height: 6),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blueGrey,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),

                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.blueGrey, width: 3),
                  ),

                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),

                    onTap: () {
                      Navigator.pushNamed(context, '/energy-breakdown');
                    },

                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.pie_chart_outline,
                          color: Colors.green,
                          size: 48,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Energy Breakdown',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF203D70),
                          ),
                        ),
                        SizedBox(height: 6),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blueGrey,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),

                // usage History
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.blueGrey, width: 3),
                  ),

                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),

                    onTap: () {
                      Navigator.pushNamed(context, '/usage-history');
                    },
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, color: Colors.purple, size: 48),
                        SizedBox(height: 8),
                        Text(
                          'Usage History',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF203D70),
                          ),
                        ),
                        SizedBox(height: 6),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blueGrey,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),

                // predictions
                Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.blueGrey, width: 3),
                  ),

                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),

                    onTap: () {
                      Navigator.pushNamed(context, '/predictions');
                    },
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_graph, color: Colors.orange, size: 48),
                        SizedBox(height: 8),
                        Text(
                          'Predictions',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF203D70),
                          ),
                        ),
                        SizedBox(height: 6),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.blueGrey,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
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
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
