import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<StatefulWidget> createState() => _DashboardScreenstate();
}

class _DashboardScreenstate extends State<DashboardScreen> {
  DateTime selectedDate = DateTime(2006, 12, 17);

  Future<void> chooseDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2006, 12, 16),
      lastDate: DateTime(2010, 11, 26),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Widget buildEnergyCategory(
    String categoryName,
    double energyUsage,
    double totalUsage,
    Color barColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  categoryName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              Text(
                '${energyUsage.toStringAsFixed(2)} kWh',
                style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
              ),
            ],
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: totalUsage > 0
                ? (energyUsage / totalUsage).clamp(0.0, 1.0)
                : 0.0,
            minHeight: 10,
            backgroundColor: Colors.grey.shade200,
            color: barColor,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Dashboard',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 24,
            color: Colors.black,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Your household energy at a glance.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black),
              ),

              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Selected Period',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Flexible(
                    child: InkWell(
                      onTap: chooseDate,
                      borderRadius: BorderRadius.circular(8),

                      child: Padding(
                        padding: const EdgeInsets.all(6),

                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: Colors.blue,
                            ),

                            const SizedBox(width: 6),

                            Flexible(
                              child: Text(
                                '${selectedDate.month}/${selectedDate.day}/${selectedDate.year}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.blue),
                              ),
                            ),

                            const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.blue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),

              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black, width: 1),
                      ),

                      child: const Column(
                        children: [
                          Icon(Icons.bolt, color: Colors.blue, size: 30),

                          SizedBox(height: 10),

                          Text('Total Usage', textAlign: TextAlign.center),

                          SizedBox(height: 8),

                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '24.5 kWh',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // highest category
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black, width: 1),
                      ),

                      child: const Column(
                        children: [
                          Icon(
                            Icons.category_outlined,
                            color: Colors.green,
                            size: 30,
                          ),

                          SizedBox(height: 10),

                          Text('Highest Category', textAlign: TextAlign.center),

                          SizedBox(height: 8),

                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Cooling',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),

              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Energy Overview',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Electricity consumption by category',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 20),

                  buildEnergyCategory('Kitchen', 2.03, 56.51, Colors.orange),

                  buildEnergyCategory(
                    'Laundry & Utility',
                    4.19,
                    56.51,
                    Colors.green,
                  ),

                  buildEnergyCategory(
                    'Water Heating & AC',
                    13.34,
                    56.51,
                    Colors.blue,
                  ),

                  buildEnergyCategory(
                    'Other / Unmetered',
                    36.95,
                    56.51,
                    Colors.purple,
                  ),

                  const SizedBox(height: 12),

                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, '/energy-breakdown');
                    },

                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),

                      child: Row(
                        mainAxisSize: MainAxisSize.min,

                        children: const [
                          Flexible(
                            child: Text(
                              'View Energy Breakdown',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF416DBA),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward,
                            color: Color(0xFF416DBA),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // usage history
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // title and icon
                  const Row(
                    children: [
                      Icon(Icons.bar_chart, color: Colors.blueGrey),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Usage History',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Explore how household electricity consumption changes over time.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),

                  // clickable navigation row
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, '/usage-history');
                    },

                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'View Usage History',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ),

                          SizedBox(width: 8),

                          Icon(
                            Icons.arrow_forward,
                            color: Colors.blueGrey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // energy prediction container
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.green),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Energy Prediction',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Explore estimated future electricity consumption using an LSTM model.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),

                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, '/predictions');
                    },

                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'View Predictions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ),

                          SizedBox(width: 8),

                          Icon(
                            Icons.arrow_forward,
                            color: Colors.blueGrey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
