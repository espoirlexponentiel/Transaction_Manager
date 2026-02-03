import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';

class PersonalsPage extends StatefulWidget {
  const PersonalsPage({super.key});

  @override
  State<PersonalsPage> createState() => _PersonalsPageState();
}

class _PersonalsPageState extends State<PersonalsPage> {
  List<dynamic> personals = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPersonals();
  }

  Future<void> _loadPersonals() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      // 🔹 Nouvelle méthode qui récupère tous les agents du manager connecté
      final data = await ApiService().getPersonals(token);
      setState(() {
        personals = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes Agents")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : personals.isEmpty
          ? const Center(child: Text("Aucun agent trouvé"))
          : ListView.builder(
        itemCount: personals.length,
        itemBuilder: (context, i) {
          final personal = personals[i];
          final user = personal["user"];
          final agencyPersonals = personal["agencyPersonals"];
          String agencyName = "Non assigné";
          String businessName = "";

          if (agencyPersonals != null && agencyPersonals.isNotEmpty) {
            final agency = agencyPersonals[0]["agency"];
            agencyName = agency["name"] ?? "Agence inconnue";
            businessName = agency["business"]["name"] ?? "Business inconnu";
          }

          return Card(
            child: ListTile(
              title: Text(user["firstName"] ?? "Sans nom"),
              subtitle: Text(
                "${user["phone"] ?? "Téléphone inconnu"}\n"
                    "Agence: $agencyName\n"
                    "Business: $businessName",
              ),
            ),
          );
        },
      ),
    );
  }

}
