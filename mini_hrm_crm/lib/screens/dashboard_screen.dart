import 'package:flutter/material.dart';
import 'package:mini_hrm_crm/services/database_services.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int totalEmployees = 0;
  int activeEmployees = 0;
  int totalLeads = 0;
  int wonLeads = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    final db = DatabaseService.instance;

    final employees = await db.getTotalEmployees();
    final active = await db.getActiveEmployees();
    final leads = await db.getTotalLeads();
    final won = await db.getWonLeads();

    if (!mounted) return;

    setState(() {
      totalEmployees = employees;
      activeEmployees = active;
      totalLeads = leads;
      wonLeads = won;
      isLoading = false;
    });
  }

  Widget dashboardCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: color),
            const SizedBox(height: 12),
            Text(
              count.toString(),
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HRM CRM Dashboard'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loadDashboardData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadDashboardData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Welcome Back!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Here is your business overview.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0,
                    children: [
                      dashboardCard(
                        title: 'Total Employees',
                        count: totalEmployees,
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                      dashboardCard(
                        title: 'Active Employees',
                        count: activeEmployees,
                        icon: Icons.person,
                        color: Colors.green,
                      ),
                      dashboardCard(
                        title: 'Total Leads',
                        count: totalLeads,
                        icon: Icons.business,
                        color: Colors.orange,
                      ),
                      dashboardCard(
                        title: 'Won Leads',
                        count: wonLeads,
                        icon: Icons.emoji_events,
                        color: Colors.purple,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
