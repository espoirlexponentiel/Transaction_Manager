import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';
import 'CreatePersonalPage.dart'; // 🔹 page de création d’agent

class AgenciesPage extends StatefulWidget {
  const AgenciesPage({super.key});

  @override
  State<AgenciesPage> createState() => _AgenciesPageState();
}

class _AgenciesPageState extends State<AgenciesPage> {
  List<dynamic> agencies = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAgencies();
  }

  Future<void> _loadAgencies() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null) return;

    try {
      final data = await ApiService().getAgencies(token);
      setState(() {
        agencies = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _toast("Erreur chargement: $e");
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agences")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : agencies.isEmpty
          ? const Center(child: Text("Aucune agence trouvée"))
          : ListView.builder(
        itemCount: agencies.length,
        itemBuilder: (context, i) {
          final a = agencies[i];
          return Card(
            child: ListTile(
              title: Text(a["name"] ?? "Sans nom"),
              subtitle: Text("Business: ${a["business"]["name"]}"),
              trailing: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreatePersonalPage(agencyId: a["agency_id"]),
                    ),
                  );
                },
                child: const Text("Créer agent"),
              ),
            ),
          );
        },
      ),
    );
  }
}
