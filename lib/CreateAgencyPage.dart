import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';

class CreateAgencyPage extends StatefulWidget {
  final int businessId;
  const CreateAgencyPage({super.key, required this.businessId});

  @override
  State<CreateAgencyPage> createState() => _CreateAgencyPageState();
}

class _CreateAgencyPageState extends State<CreateAgencyPage> {
  final nameController = TextEditingController();
  List<dynamic> countries = [];
  int? selectedCountryId;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null) return;

    try {
      final data = await ApiService().getCountries(token); // 🔹 API /admin/countries
      setState(() {
        countries = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    }
  }

  Future<void> _createAgency() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null || selectedCountryId == null) return;

    try {
      await ApiService().createAgency(
        token,
        nameController.text,
        widget.businessId,
        selectedCountryId!,
      );
      _toast("Agence créée ✅");
      Navigator.pop(context); // retour à la liste des agences
    } catch (e) {
      _toast("Erreur: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Créer une Agence")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nom de l’agence")),
            DropdownButton<int>(
              value: selectedCountryId,
              hint: const Text("Choisir un pays"),
              items: countries.map<DropdownMenuItem<int>>((c) {
                return DropdownMenuItem<int>(
                  value: c["country_id"],
                  child: Text(c["name"]),
                );
              }).toList(),
              onChanged: (val) => setState(() => selectedCountryId = val),
            ),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _createAgency, child: const Text("Créer")),
          ],
        ),
      ),
    );
  }
}
