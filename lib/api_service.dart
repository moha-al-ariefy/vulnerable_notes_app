// lib/api_service.dart
// FIX: Corrected import statements with colons.
import 'dart:convert';
import 'dart:math';
// FIX: Corrected package import with colon and full path.
import 'package:http/http.dart' as http;

// ignore_for_file: constant_identifier_names, avoid_print

// FIX: Renamed to lowerCamelCase to satisfy linter
const String cloudSyncApiKey = "DEV_KEY_6l4xS3cR3t_DoNotSteal"; // VULN #1

// --- Use HTTPS directly for Cloud Run ---
// Students MUST configure proxy & install proxy CA cert to intercept/modify
const String BASE_URL =
    "https://YOUR_CLOUD_RUN_SERVICE_URL_HERE"; // Functional HTTPS URL

// --- Simple static variable to hold the session token globally ---
String? currentSessionToken;

class ApiService {
  // VULN #12: Insecure Randomness
  String _generateInsecureIDForDemo() {
    final random = Random();
    String id = random.nextInt(9999999).toString().padLeft(7, '0');
    print('VULNERABILITY #12: Insecure "random" ID generated: $id');
    return id;
  }

  // --- Login / Sync Notes (Receives Token) ---
  Future<http.Response> syncNotes(String username, String password) async {
    _generateInsecureIDForDemo(); // Log insecure ID for demo
    var url = Uri.parse('$BASE_URL/api/sync');
    print('Attempting POST to (Sync/Login): $url'); // Now HTTPS

    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'X-API-KEY': cloudSyncApiKey, // VULN #1 (FIX: Using renamed const)
    };
    String bodyJson = jsonEncode({
      'username': username,
      'password': password,
    });

    try {
      // Direct HTTPS POST request
      final response = await http
          .post(url, headers: headers, body: bodyJson)
          .timeout(const Duration(seconds: 15));

      print(
          " -> HTTPS POST (Sync/Login) completed with status ${response.statusCode}.");

      // --- Store Token on Success ---
      if (response.statusCode == 200) {
        try {
          var decoded = jsonDecode(response.body);
          if (decoded['status'] == 'success' &&
              decoded['session_token'] != null) {
            currentSessionToken = decoded['session_token']; // Store the token
            print(
                " -> Session token received and stored: ${currentSessionToken?.substring(0, 8)}..."); // Log partial token
          } else {
            currentSessionToken = null; // Clear token on failed login status
            print(
                " -> Login failed (server status not success or no token). Token cleared.");
          }
        } catch (e) {
          print(" -> Error decoding/storing token: $e");
          currentSessionToken = null;
        }
      } else {
        print(
            " -> Login failed (HTTP Status ${response.statusCode}). Token cleared.");
        currentSessionToken = null; // Clear token on HTTP error
      }
      return response; // Return the original response
    } catch (e) {
      print(' -> HTTP Sync/Login Error: $e');
      currentSessionToken = null; // Clear token on network error
      rethrow; // Rethrow the error for UI handling
    }
  }

  // --- Register User --- (No token involved)
  Future<http.Response> registerUser(String username, String password) async {
    var url = Uri.parse('$BASE_URL/api/register');
    print('Attempting POST to (Register): $url'); // Now HTTPS
    Map<String, String> headers = {'Content-Type': 'application/json'};
    String bodyJson = jsonEncode({'username': username, 'password': password});

    try {
      final response = await http
          .post(url, headers: headers, body: bodyJson)
          .timeout(const Duration(seconds: 15));
      print(
          " -> HTTPS POST (Register) completed with status ${response.statusCode}.");
      return response;
    } catch (e) {
      print(' -> HTTP Register Error: $e');
      rethrow;
    }
  }

  // --- Get Notes (Requires Token) ---
  Future<http.Response> getNotes() async {
    if (currentSessionToken == null) {
      print("Get Notes Error: No session token available.");
      return http.Response(
          jsonEncode({
            "status": "error",
            "message": "Authentication required: Not logged in"
          }),
          401);
    }
    var url = Uri.parse('$BASE_URL/api/notes');
    print('Attempting GET to (Get Notes): $url'); // Now HTTPS
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'X-Session-Token': currentSessionToken!, // Send stored token
    };

    try {
      final response = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 15));
      print(
          " -> HTTPS GET (Get Notes) completed with status ${response.statusCode}.");
      // Handle token expiry/invalidity based on 401 response if needed
      if (response.statusCode == 401) {
        print(
            " -> Get Notes failed: Invalid session token (401). Clearing token.");
        currentSessionToken = null;
      }
      return response;
    } catch (e) {
      print(' -> HTTP Get Notes Error: $e');
      rethrow;
    }
  }

  // --- Save Note (Requires Token) ---
  Future<http.Response> saveNote(String title, String body) async {
    if (currentSessionToken == null) {
      print("Save Note Error: No session token available.");
      return http.Response(
          jsonEncode({
            "status": "error",
            "message": "Authentication required: Not logged in"
          }),
          401);
    }
    var url = Uri.parse('$BASE_URL/api/notes');
    print('Attempting POST to (Save Note): $url'); // Now HTTPS
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'X-Session-Token': currentSessionToken!, // Send stored token
    };
    String bodyJson = jsonEncode({'title': title, 'body': body});

    try {
      final response = await http
          .post(url, headers: headers, body: bodyJson)
          .timeout(const Duration(seconds: 15));
      print(
          " -> HTTPS POST (Save Note) completed with status ${response.statusCode}.");
      // Handle token expiry/invalidity based on 401 response if needed
      if (response.statusCode == 401) {
        print(
            " -> Save Note failed: Invalid session token (401). Clearing token.");
        currentSessionToken = null;
      }
      return response;
    } catch (e) {
      print(' -> HTTP Save Note Error: $e');
      rethrow;
    }
  }

  // --- NEW: Get Developer User List (Requires Dev/Admin Token) ---
  Future<http.Response> getDeveloperUserList() async {
    if (currentSessionToken == null) {
      print("GetDevUsers Error: No session token available.");
      return http.Response(jsonEncode({"status": "error", "message": "Not logged in"}), 401);
    }
    
    var url = Uri.parse('$BASE_URL/api/developer/all_users');
    print('Attempting GET to (Get Dev Users): $url');
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'X-Session-Token': currentSessionToken!, // Send stored token
    };

    try {
      final response = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 15));
      print(" -> HTTPS GET (Get Dev Users) completed with status ${response.statusCode}.");
      if (response.statusCode == 401) { currentSessionToken = null; } // Clear expired token
      return response;
    } catch (e) {
      print(' -> HTTP Get Dev Users Error: $e');
      rethrow;
    }
  }

  // --- NEW: Check Admin Access (Requires Admin Token) ---
  Future<http.Response> checkAdminAccess() async {
    if (currentSessionToken == null) {
      print("CheckAdmin Error: No session token available.");
      return http.Response(jsonEncode({"status": "error", "message": "Not logged in"}), 401);
    }
    
    var url = Uri.parse('$BASE_URL/api/admin/check');
    print('Attempting GET to (Check Admin): $url');
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'X-Session-Token': currentSessionToken!, // Send stored token
    };

    try {
      final response = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 15));
      print(" -> HTTPS GET (Check Admin) completed with status ${response.statusCode}.");
      if (response.statusCode == 401) { currentSessionToken = null; } // Clear expired token
      return response;
    } catch (e) {
      print(' -> HTTP Check Admin Error: $e');
      rethrow;
    }
  }
}