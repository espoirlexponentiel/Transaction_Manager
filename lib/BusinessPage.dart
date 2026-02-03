import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';
import 'CreateAgencyPage.dart'; // 🔹 page de création d’agence

class BusinessesPage extends StatefulWidget {
  const BusinessesPage({super.key});

  @override
  State<BusinessesPage> createState() => _BusinessesPageState();
}

class _BusinessesPageState extends State<BusinessesPage> {
  List<dynamic> businesses = [];
  final nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null) return;

    try {
      // 🔹 Utiliser la nouvelle fonction qui renvoie uniquement les businesses du manager connecté
      final data = await ApiService().getMyBusinesses(token);
      setState(() {
        businesses = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _toast("Erreur chargement: $e");
    }
  }

  Future<void> _createBusiness() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null) return;

    try {
      await ApiService().createBusiness(token, nameController.text);
      nameController.clear();
      _toast("Business créé ✅");
      _loadBusinesses(); // 🔄 recharge uniquement les businesses du manager connecté
    } catch (e) {
      _toast("Erreur création: $e");
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes Businesses")),
      body: Column(
        children: [
          Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Nom du business"),
                validator: (value) =>
                value == null || value.isEmpty ? "Nom requis" : null,
              ),
            ),
          ),
          ElevatedButton(onPressed: _createBusiness, child: const Text("Créer")),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : businesses.isEmpty
                ? const Center(child: Text("Aucun business trouvé"))
                : ListView.builder(
              itemCount: businesses.length,
              itemBuilder: (context, i) {
                final b = businesses[i];
                return Card(
                  child: ListTile(
                    title: Text(b["name"] ?? "Sans nom"),
                    subtitle: Text("ID: ${b["business_id"]}"),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateAgencyPage(
                                businessId: b["business_id"]),
                          ),
                        );
                      },
                      child: const Text("Créer agence"),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
