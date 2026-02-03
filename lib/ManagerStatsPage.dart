import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';
import 'BusinessPage.dart';
import 'AgenciesPage.dart';
import 'WalletsPage.dart';
import 'PersonalsPage.dart';
import 'TopupPage.dart';
import 'ProfilePage.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardManagerPage extends StatefulWidget {
  const DashboardManagerPage({super.key});

  @override
  State<DashboardManagerPage> createState() => _DashboardManagerPageState();
}

class _DashboardManagerPageState extends State<DashboardManagerPage> {
  Map<String, dynamic>? stats;
  bool isLoading = false;
  DateTime selectedDate = DateTime.now();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");

    if (token == null) {
      setState(() => isLoading = false);
      _toast("Token introuvable");
      return;
    }

    try {
      final dateStr =
          "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";

      final data = await ApiService().getManagerStats(token, date: dateStr);
      setState(() {
        stats = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _toast("Erreur stats: $e");
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
      _loadStats();
    }
  }

  Widget _buildAgencyChart(Map<String, dynamic> byAgency) {
    final entries = byAgency.entries.toList();

    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= entries.length) {
                    return const SizedBox();
                  }
                  return Text(
                    entries[index].key,
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(entries.length, (i) {
            final agencyStats = entries[i].value as Map<String, dynamic>;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: (agencyStats["deposit"] ?? 0).toDouble(),
                  color: Colors.green,
                  width: 8,
                ),
                BarChartRodData(
                  toY: (agencyStats["withdraw"] ?? 0).toDouble(),
                  color: Colors.red,
                  width: 8,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    setState(() => _selectedIndex = index);

    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardManagerPage()),
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const TopupPage()),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Manager"),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : stats == null
          ? const Center(child: Text("Aucune donnée"))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "Stats du $dateStr",
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Card(
              child: ListTile(
                title: const Text("Stats globales"),
                subtitle: Text(
                  "Dépôt: ${stats!["totals"]["deposit"]} F\n"
                      "Retrait: ${stats!["totals"]["withdraw"]} F",
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              child: ExpansionTile(
                title: const Text("Stats par agence"),
                children: (stats!["byAgency"]
                as Map<String, dynamic>)
                    .entries
                    .map((entry) {
                  final agencyStats =
                  entry.value as Map<String, dynamic>;
                  return ListTile(
                    title: Text(entry.key),
                    subtitle: Text(
                      "Dépôt: ${agencyStats["deposit"]} F\n"
                          "Retrait: ${agencyStats["withdraw"]} F",
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      "Graphique par agence",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  _buildAgencyChart(
                      stats!["byAgency"]
                      as Map<String, dynamic>),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Card(
              child: ExpansionTile(
                title: const Text("Stats par réseau"),
                children: (stats!["byNetwork"]
                as Map<String, dynamic>)
                    .entries
                    .map((entry) {
                  final networkStats =
                  entry.value as Map<String, dynamic>;
                  return ListTile(
                    title: Text(entry.key),
                    subtitle: Text(
                      "Dépôt: ${networkStats["deposit"]} F\n"
                          "Retrait: ${networkStats["withdraw"]} F",
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Navigation",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            _navCard("🏢 Businesses", const BusinessesPage()),
            _navCard("🏬 Agencies", const AgenciesPage()),
            _navCard("💳 Wallets", const WalletsPage()),
            _navCard("👥 Personals", const PersonalsPage()),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: "Topup",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profil",
          ),
        ],
      ),
    );
  }

  Widget _navCard(String label, Widget page) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 2,
      child: ListTile(
        title: Text(label, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
      ),
    );
  }
}
