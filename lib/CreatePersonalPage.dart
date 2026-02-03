import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';

class CreatePersonalPage extends StatefulWidget {
  final int agencyId;
  const CreatePersonalPage({super.key, required this.agencyId});

  @override
  State<CreatePersonalPage> createState() => _CreatePersonalPageState();
}

class _CreatePersonalPageState extends State<CreatePersonalPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> _createAndAssignPersonal() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null) return;

    try {
      // 🔹 Création agent
      final data = await ApiService().createAgent(
        token,
        nameController.text,
        phoneController.text,
        emailController.text,
        passwordController.text,
      );

      final personalId = data["personal"]["personal_id"];

      // 🔹 Assignation automatique à l’agence
      await ApiService().assignPersonal(token, personalId, widget.agencyId);

      _toast("Agent créé et assigné ✅");
      Navigator.pop(context); // retour à la liste des agents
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
      appBar: AppBar(title: const Text("Créer un Agent")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nom")),
            TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Téléphone")),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: passwordController, decoration: const InputDecoration(labelText: "Mot de passe"), obscureText: true),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _createAndAssignPersonal, child: const Text("Créer et assigner")),
          ],
        ),
      ),
    );
  }
}
