import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';
import 'ManagerStatsPage.dart'; // 🔹 page dashboard
import 'ProfilePage.dart'; // 🔹 page profil

class TopupPage extends StatefulWidget {
  const TopupPage({super.key});

  @override
  State<TopupPage> createState() => _TopupPageState();
}

class _TopupPageState extends State<TopupPage> {
  Map<String, dynamic> topupsByAgency = {};
  bool isLoading = false;
  DateTime selectedDate = DateTime.now();
  int _selectedIndex = 1; // 🔹 par défaut Topup est actif

  @override
  void initState() {
    super.initState();
    _loadTopups();
  }

  Future<void> _loadTopups() async {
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

      final data = await ApiService().getTopupsByAgency(token, date: dateStr);

      setState(() {
        topupsByAgency = data["agencies"] ?? {};
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _toast("Erreur topups: $e");
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      _loadTopups();
    }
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
        title: const Text("Topups par Agence"),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : topupsByAgency.isEmpty
          ? const Center(child: Text("Aucun topup trouvé"))
          : ListView(
        children: topupsByAgency.entries.map((entry) {
          final agencyName = entry.key;
          final topups = entry.value as List<dynamic>;

          return Card(
            margin: const EdgeInsets.all(8),
            child: ExpansionTile(
              title: Text(agencyName),
              children: topups.map<Widget>((t) {
                return ListTile(
                  title: Text("Montant: ${t["amount"]} F"),
                  subtitle: Text("Date: ${t["date"]}"),
                  trailing: Text("Code: ${t["secretCode"] ?? "-"}"),
                );
              }).toList(),
            ),
          );
        }).toList(),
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
}
