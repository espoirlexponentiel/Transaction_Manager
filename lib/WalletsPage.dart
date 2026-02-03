import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_services.dart';

class WalletsPage extends StatefulWidget {
  const WalletsPage({super.key});

  @override
  State<WalletsPage> createState() => _WalletsPageState();
}

class _WalletsPageState extends State<WalletsPage> {
  List<dynamic> agenciesWithWallets = [];
  bool isLoading = false;
  final amountController = TextEditingController();
  final secretCodeController = TextEditingController();
  int? selectedWalletId;

  @override
  void initState() {
    super.initState();
    _loadWallets();
  }

  Future<void> _loadWallets() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null) return;

    try {
      // 🔹 Nouvelle API qui renvoie toutes les agences du manager avec leurs wallets
      final data = await ApiService().getMyWallets(token);
      setState(() {
        agenciesWithWallets = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  Future<void> _topupWallet() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    if (token == null || selectedWalletId == null) return;

    try {
      await ApiService().topupWallet(
        token,
        selectedWalletId!,
        int.parse(amountController.text),
        int.parse(secretCodeController.text), // ✅ code secret saisi par l’utilisateur
      );

      _loadWallets();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes Wallets par Agence")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: agenciesWithWallets.length,
        itemBuilder: (context, i) {
          final agency = agenciesWithWallets[i];
          final wallets = agency["wallets"] ?? [];

          return Card(
            margin: const EdgeInsets.all(8),
            child: ExpansionTile(
              title: Text(agency["name"] ?? "Agence inconnue"),
              children: wallets.map<Widget>((w) {
                return ListTile(
                  title: Text("Réseau: ${w["network"]}"),
                  subtitle: Text("Solde: ${w["balance"]} F"),
                  trailing: ElevatedButton(
                    onPressed: () {
                      setState(() => selectedWalletId = w["id"]);
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Topup Wallet"),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: amountController,
                                decoration: const InputDecoration(labelText: "Montant"),
                                keyboardType: TextInputType.number,
                              ),
                              TextField(
                                controller: secretCodeController,
                                decoration: const InputDecoration(labelText: "Code secret"),
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Annuler"),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _topupWallet();
                              },
                              child: const Text("Valider"),
                            ),
                          ],
                        ),
                      );
                    },

                    child: const Text("Topup"),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
