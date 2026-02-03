import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "http://192.168.1.66:3000"; // 🔹 adapte selon ton serveur

  // ==========================
  // 🔹 AUTH
  // ==========================
  Future<Map<String, dynamic>> login(String phone, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"phone": phone, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        "token": data["token"],
        "role": data["role"],
        "name": data["name"], // contient name, role, etc.
      };
    } else {
      throw Exception("Login échoué: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> createManager(
      String token, String firstName, String phone, String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/create-manager"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "firstName": firstName,
        "phone": phone,
        "email": email,
        "password": password
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur création manager: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> createAgent(
      String token, String firstName, String phone, String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/create-agent"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "firstName": firstName,
        "phone": phone,
        "email": email,
        "password": password
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur création agent: ${response.body}");
    }
  }

  // ==========================
  // 🔹 BUSINESS
  // ==========================
  Future<List<dynamic>> getBusinesses(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/manager/business"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur récupération businesses: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> createBusiness(String token, String name) async {
    final response = await http.post(
      Uri.parse("$baseUrl/manager/business"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"name": name}),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur création business: ${response.body}");
    }
  }

  // ==========================
  // 🔹 AGENCIES
  // ==========================
  Future<List<dynamic>> getAgencies(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/manager/agencies/mine"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur récupération agences: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> createAgency(
      String token, String name, int businessId, int countryId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/manager/agencies"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "name": name,
        "businessId": businessId,
        "countryId": countryId
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur création agence: ${response.body}");
    }
  }

  // ==========================
  // 🔹 WALLETS
  // ==========================
  Future<List<dynamic>> getWalletsByAgency(String token, int agencyId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/personal/wallets/$agencyId"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur récupération wallets: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> topupWallet(
      String token, int walletId, int amount, int secretCode) async {
    final response = await http.post(
      Uri.parse("$baseUrl/manager/wallets/topup"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "walletId": walletId,
        "amount": amount,
        "secretCode": secretCode
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur topup: ${response.body}");
    }
  }

  // ==========================
  // 🔹 PERSONALS
  // ==========================
  Future<List<dynamic>> getPersonalsByAgency(String token, int agencyId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/manager/personals/agency/$agencyId"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur récupération personals: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> assignPersonal(
      String token, int personalId, int agencyId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/manager/personals/assign"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"personalId": personalId, "agencyId": agencyId}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur assignation personal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> unassignPersonal(
      String token, int personalId, int agencyId) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/manager/personals/unassign"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"personalId": personalId, "agencyId": agencyId}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur désassignation personal: ${response.body}");
    }
  }

  // ==========================
  // 🔹 STATS
  // ==========================
  Future<Map<String, dynamic>> getManagerStats(String token, {String? date}) async {
    final queryParams = {
      if (date != null) "date": date,
    };

    final uri = Uri.parse("$baseUrl/manager/reports/dashboard")
        .replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur stats manager: ${response.body}");
    }
  }

  // ✅ Récupérer la liste des pays
  Future<List<dynamic>> getCountries(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/admin/countries"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur récupération pays: ${response.body}");
    }
  }

  Future<List<dynamic>> getPersonals(String token) async { final response = await http.get( Uri.parse("$baseUrl/manager/personals/precision"), headers: {"Authorization": "Bearer $token"}, ); if (response.statusCode == 200) { return jsonDecode(response.body); } else { throw Exception("Erreur récupération agents: ${response.body}"); } }

  Future<List<dynamic>> getMyBusinesses(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/manager/business/mine"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur récupération businesses du manager: ${response.body}");
    }
  }

  Future<List<dynamic>> getMyWallets(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/manager/wallets/mine"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur récupération wallets: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getTopupsByAgency(String token, {String? date}) async { final uri = Uri.parse("$baseUrl/manager/wallets/topups") .replace(queryParameters: date != null ? {"date": date} : null); final response = await http.get( uri, headers: {"Authorization": "Bearer $token"}, ); if (response.statusCode == 200) { return jsonDecode(response.body); } else { throw Exception("Erreur récupération topups: ${response.body}"); } }


}
