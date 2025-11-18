// lib/main.dart
// --- IMPORTS ---
import 'dart:async'; // For Timer in SplashScreen
import 'dart:convert'; // For jsonDecode
import 'dart:io'; // For File operations (VULN #11)
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For V16 (Clipboard)
import 'package:shared_preferences/shared_preferences.dart'; // VULN #3
import 'package:geolocator/geolocator.dart'; // VULN #2
import 'package:webview_flutter/webview_flutter.dart'; // VULN #9
import 'package:path_provider/path_provider.dart'; // VULN #11
import 'package:intl/intl.dart'; // For Date Formatting
import 'package:url_launcher/url_launcher.dart'; // For SettingsScreen link
import 'package:permission_handler/permission_handler.dart'; // For Excessive Permissions
import 'api_service.dart'; // Handles VULN #1, #4, #12 and backend calls

// ignore_for_file: avoid_print // Keep print for VULN #2, #12 demo purposes

// --- GLOBAL KEY for ScaffoldMessenger ---
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

// --- VULNERABILITY #22: Hardcoded Encrypted Flag ---
// This flag is encrypted with AES-128. The key is stored in SharedPreferences.
// Key: 'SuperS3cretK3y!'

// Plaintext: 'FLAG{H4RDC0D3D_S3CR3T_F0UND!}'

const String hardcodedEncryptedFlag =
    'l1IjXuBhMHfbDKFeStOOpWacj/HgXQVr+vDHePaNQgM=';
// -----------------------------------------------------

// --- MAIN FUNCTION ---
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VulnerableNotesApp());
}

// --- APP ROOT & THEME ---
class VulnerableNotesApp extends StatelessWidget {
  const VulnerableNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF263238),
      scaffoldBackgroundColor: const Color(0xFF121212),
      colorScheme: ColorScheme.dark(
        primary: Colors.blueGrey[600]!,
        secondary: Colors.amberAccent[400]!,
        surface: Colors.grey[850]!,
        onSurface: Colors.grey[300]!,
        error: Colors.redAccent[400]!,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        titleTextStyle: const TextStyle(
            color: Colors.white70, fontSize: 20, fontWeight: FontWeight.bold),
        iconTheme: const IconThemeData(color: Colors.white70),
      ),
      cardTheme: CardThemeData(
        color: Colors.grey[850],
        elevation: 1,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
        backgroundColor: Colors.amberAccent[400],
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      )),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Colors.amberAccent[200],
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Colors.amberAccent[400],
        foregroundColor: Colors.black,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[800],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
          borderSide: BorderSide(color: Colors.grey[700]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
          borderSide: BorderSide(color: Colors.amberAccent[400]!, width: 2),
        ),
        labelStyle: TextStyle(color: Colors.grey[400]),
        hintStyle: TextStyle(color: Colors.grey[600]),
        prefixIconColor: Colors.grey[400],
        suffixIconColor: Colors.grey[400],
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey[700],
        thickness: 0.5,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: Colors.grey[400],
        textColor: Colors.grey[300],
        subtitleTextStyle: TextStyle(color: Colors.grey[500]),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: Colors.amberAccent[400],
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: Colors.grey[800],
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: Colors.amberAccent[100],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
    );

    return MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      title: 'Vulnerable Notes',
      theme: darkTheme,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- Splash Screen (NOW REQUESTS PERMISSIONS) ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // --- VULNERABILITY: EXCESSIVE PERMISSIONS ---
    // Request permissions that the app doesn't actually need
    try {
      await _requestUnnecessaryPermissions();
    } catch (e) {
      print("Could not request permissions: $e");
    }
    // --- END VULN ---

    // Continue to home screen after delay
    Timer(const Duration(seconds: 1, milliseconds: 500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    });
  }

  // --- NEW VULN FUNCTION ---
  Future<void> _requestUnnecessaryPermissions() async {
    print("VULNERABILITY: Requesting unnecessary permissions...");
    // Request Camera permission
    var cameraStatus = await Permission.camera.request();
    print(" -> Camera permission status: $cameraStatus");
    // Request Microphone permission
    var micStatus = await Permission.microphone.request();
    print(" -> Microphone permission status: $micStatus");
  }
  // --- END VULN FUNCTION ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined,
                size: 80, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(height: 20),
            const Text('Vulnerable Notes',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

// --- Note Data Model ---
class Note {
  final int id;
  final String title;
  final String body;
  final DateTime createdAt;
  Note(
      {required this.id,
      required this.title,
      required this.body,
      required this.createdAt});
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Untitled',
      body: json['body'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}

// --- Home Screen (Fetches and displays real notes) ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<Note> _notes = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchNotes();
  }

  Future<void> _fetchNotes() async {
    if (currentSessionToken == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _notes = [];
          _errorMessage = 'Please log in to sync and view your notes.';
        });
      }
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _notes = [];
    });

    try {
      final response = await _apiService.getNotes();
      if (mounted) {
        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          if (decoded['status'] == 'success' && decoded['notes'] is List) {
            _notes = (decoded['notes'] as List)
                .map((n) => Note.fromJson(n))
                .toList();
            setState(() {
              _isLoading = false;
            });
          } else {
            throw Exception(decoded['message'] ?? 'Failed to parse notes.');
          }
        } else if (response.statusCode == 401) {
          setState(() {
            _isLoading = false;
            _notes = [];
            _errorMessage = 'Session invalid or expired. Please log in again.';
            currentSessionToken = null;
          });
        } else {
          throw Exception('Error fetching notes (${response.statusCode})');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _notes = [];
          _errorMessage = 'Network error fetching notes: ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext ctxt) {
    // Renamed context to avoid conflict
    Widget bodyContent;
    if (_isLoading) {
      bodyContent = const Center(child: CircularProgressIndicator());
    } else if (_errorMessage.isNotEmpty) {
      bodyContent = Center(
          child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      color: Colors.orangeAccent[100], size: 48),
                  const SizedBox(height: 16),
                  Text(_errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.orangeAccent[100], fontSize: 16)),
                  const SizedBox(height: 20),
                  if (currentSessionToken == null ||
                      _errorMessage.contains('Session invalid'))
                    ElevatedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Go to Login'),
                      onPressed: () async {
                        final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const LoginScreen()));
                        if (result == true && mounted) {
                          _fetchNotes();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary),
                    )
                  else
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Fetch'),
                      onPressed: _fetchNotes,
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary),
                    ),
                ],
              )));
    } else if (_notes.isEmpty) {
      bodyContent = const Center(
          child: Text(
        'No notes saved yet.\nTap the + button to add one!',
        style: TextStyle(fontSize: 16, color: Colors.grey),
        textAlign: TextAlign.center,
      ));
    } else {
      bodyContent = ListView.builder(
        padding: const EdgeInsets.all(10.0),
        itemCount: _notes.length,
        itemBuilder: (context, index) => _NoteListItem(note: _notes[index]),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchNotes,
            tooltip: 'Refresh Notes',
          ),
          IconButton(
            icon: const Icon(Icons.sync_alt),
            onPressed: () async {
              final result = await Navigator.push<bool>(context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()));
              if (result == true && mounted) {
                _fetchNotes();
              }
            },
            tooltip: 'Login & Sync',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SettingsScreen()));
              if (result == true && mounted) {
                _fetchNotes();
              } // Refresh if user logged out
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: bodyContent,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<bool>(context,
              MaterialPageRoute(builder: (context) => const AddNoteScreen()));
          if (result == true && mounted) {
            _fetchNotes();
          }
        },
        tooltip: 'Add New Note',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// --- Note List Item Widget (Takes real Note object) ---
class _NoteListItem extends StatelessWidget {
  final Note note;
  static const Map<int, IconData> _icons = {
    1: Icons.shopping_cart_outlined,
    2: Icons.folder_open_outlined,
    3: Icons.business_center_outlined,
    4: Icons.code_off,
    5: Icons.terminal,
    6: Icons.lightbulb_outline,
    7: Icons.list_alt,
    0: Icons.notes_outlined
  };
  static const Map<int, Color> _colors = {
    1: Colors.lightGreenAccent,
    2: Colors.deepOrangeAccent,
    3: Colors.lightBlueAccent,
    4: Colors.redAccent,
    5: Colors.purpleAccent,
    6: Colors.yellow,
    7: Colors.tealAccent,
    0: Colors.grey
  };
  const _NoteListItem({required this.note});

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        DateFormat('MMM d, yyyy - hh:mm a').format(note.createdAt.toLocal());
    final iconData = _icons[note.id % _icons.length] ?? Icons.notes;
    final color = _colors[note.id % _colors.length] ?? Colors.grey;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteDetailScreen(
                note: note,
                icon: iconData,
                color: color,
              ),
            ),
          );
        },
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withAlpha(50),
            child: Icon(iconData, color: color, size: 28),
          ),
          title: Text(note.title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note.body.isEmpty ? '(No content)' : note.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: note.body.isEmpty ? Colors.grey[600] : null)),
              const SizedBox(height: 5),
              Text(formattedDate, style: const TextStyle(fontSize: 12)),
            ],
          ),
          isThreeLine: true,
          trailing: Icon(Icons.chevron_right, color: Colors.grey[600]),
        ),
      ),
    );
  }
}

// --- Note Detail Screen (V16 Added Here) ---
class NoteDetailScreen extends StatelessWidget {
  final Note note;
  final IconData icon;
  final Color color;
  const NoteDetailScreen(
      {super.key, required this.note, required this.icon, required this.color});

  // --- VULNERABILITY #16: Insecure Clipboard Copy ---
  void _copyNoteToClipboard(BuildContext context) {
    final String noteContent = "Note Title: ${note.title}\n\n${note.body}";
    // Copy the raw text to the clipboard
    Clipboard.setData(ClipboardData(text: noteContent));
    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('Note content copied to clipboard! (VULN #16)'),
        backgroundColor: Colors.blueGrey,
      ),
    );
  }
  // --- End VULN #16 ---

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('MMMM d, yyyy \'at\' hh:mm a')
        .format(note.createdAt.toLocal());
    return Scaffold(
      appBar: AppBar(
        leading: Icon(icon, color: color),
        title: Text(note.title),
        actions: [
          // --- VULN #16: Add Copy Button ---
          IconButton(
            icon: const Icon(Icons.copy_all_outlined),
            onPressed: () => _copyNoteToClipboard(context),
            tooltip: 'Copy Note Content (VULN #16)',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Created: $formattedDate",
                style: Theme.of(context).listTileTheme.subtitleTextStyle),
            const Divider(height: 25),
            SelectableText(
              note.body.isEmpty ? '(This note has no content)' : note.body,
              style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: note.body.isEmpty ? Colors.grey[600] : null),
            ),
            const SizedBox(height: 30),
            // XSS Warning (VULN #9 Context)
            // SCRUBBED: Removed the UI hint for VULN #9
          ],
        ),
      ),
    );
  }
}

// --- LOGIN SCREEN --- (VULN #3, Triggers #12, Target for #1, #4, #7, #8, #10)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController =
      TextEditingController(text: 'mockuser1');
  final TextEditingController _passwordController =
      TextEditingController(text: 'pass1');
  final ApiService _apiService = ApiService();
  String _message = '';
  bool _isLoading = false;

  Future<void> _loginAndSync() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });
    // Get SharedPreferences instance *before* API call
    final prefs = await SharedPreferences.getInstance();

    bool loginSuccess = false;
    try {
      final response = await _apiService.syncNotes(
        _usernameController.text,
        _passwordController.text,
      ); // VULN #12 triggered

      if (mounted) {
        String responseBody = response.body;
        String userIdMsg = "";
        String statusIcon = "";
        String userRoleMsg = ""; // NEW: To store role
        try {
          var decoded = jsonDecode(responseBody);
          userIdMsg = decoded['user_id'] != null
              ? " User ID: ${decoded['user_id']}"
              : "";
          // NEW: Grab role from response
          userRoleMsg =
              decoded['role'] != null ? " Role: ${decoded['role']}" : "";
        } catch (_) {}

        if (response.statusCode == 200 && currentSessionToken != null) {
          // Success AND token stored
          statusIcon = '✅ ';
          _message =
              'Login successful!$userIdMsg$userRoleMsg (VULNs #3 & #12 logged)'; // Add Role to msg
          loginSuccess = true;

          // --- VULNERABILITY #3: Storing the REAL, WEAK token insecurely ---
          await prefs.setString('session_token', currentSessionToken!);
          print(
              "VULNERABILITY #3: Real (weak) session token saved to SharedPreferences.");
          // --- END VULN #3 ---

          // --- NEW: Store role in SharedPreferences for Gated UI ---
          try {
            var decoded = jsonDecode(responseBody);
            if (decoded['role'] != null) {
              await prefs.setString('user_role', decoded['role']);
              print(
                  "User role '${decoded['role']}' saved to SharedPreferences.");
            }
          } catch (e) {
            print("Could not save user_role to prefs: $e");
          }
          // --- END GATED UI ---

          await Future.delayed(const Duration(milliseconds: 600));
          if (mounted) {
            Navigator.pop(context, true);
          } // Return true to HomeScreen
        } else {
          // Handle login failure or missing token
          statusIcon = '❌ ';
          _message = 'Login failed. ';
          try {
            _message += jsonDecode(responseBody)['message'] ??
                'Status: ${response.statusCode}. Check backend logs/payload.';
          } catch (_) {
            _message += 'Status: ${response.statusCode}. Invalid response.';
          }
          currentSessionToken = null; // Clear token on failure
          await prefs.remove('user_role'); // NEW: Clear role on failure
        }
        setState(() => _message = '$statusIcon$_message');
      }
    } catch (e) {
      // Network errors
      currentSessionToken = null;
      await prefs.remove('user_role'); // NEW: Clear role on failure
      if (mounted) {
        setState(() => _message =
            '⛔ Network error: ${e.toString()}. Is the backend/proxy running?');
      }
    } finally {
      if (mounted && !loginSuccess) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateToSignUp() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => const SignUpScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login & Sync')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                // SCRUBBED: Removed VULN #7 hintText
                hintText: 'Enter username',
                prefixIcon: Icon(Icons.person_outline),
              ),
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              keyboardType: TextInputType.visiblePassword,
              onSubmitted: (_) => _loginAndSync(),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _loginAndSync,
                    icon: const Icon(Icons.sync_alt),
                    label: const Text('Login & Sync'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
            const SizedBox(height: 15),
            Center(
              child: TextButton(
                onPressed: _navigateToSignUp,
                child: const Text("Don't have an account? Sign Up"),
              ),
            ),
            const SizedBox(height: 15),
            if (_message.isNotEmpty)
              Center(
                  child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Text(_message,
                    style: TextStyle(
                        color: _message.startsWith('✅')
                            ? Colors.greenAccent[400]
                            : (_message.startsWith('⛔')
                                ? Colors.redAccent[400]
                                : Theme.of(context).colorScheme.error),
                        fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center),
              )),
            const SizedBox(height: 20),
            // SCRUBBED: Removed the Container with all the vulnerability hints
          ],
        ),
      ),
    );
  }
}

// --- SIGN UP SCREEN --- (VULN #13 handled by backend, Target for #10)
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final ApiService _apiService = ApiService();
  String _message = '';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> _register() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    if (username.length < 3) {
      setState(() => _message = 'Username must be >= 3 characters.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _message = 'Password cannot be empty.');
      return;
    }
    if (password != confirmPassword) {
      setState(() => _message = 'Passwords do not match.');
      return;
    }
    setState(() {
      _isLoading = true;
      _message = '';
    });
    try {
      // NOTE: Students must intercept this request to add `{"role": "developer"}`
      final response = await _apiService.registerUser(username, password);
      final responseBody = jsonDecode(response.body);
      final responseMessage =
          responseBody['message'] ?? 'An unknown error occurred.';
      if (mounted) {
        final bool success = response.statusCode == 201;
        setState(() => _message = success
            ? '✅ $responseMessage'
            : '❌ Registration failed: $responseMessage');
        if (success) {
          _usernameController.clear();
          _passwordController.clear();
          _confirmPasswordController.clear();
          scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
            content: Text(responseMessage),
            backgroundColor: Colors.green[700],
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
                label: 'LOGIN',
                onPressed: () {
                  if (mounted) {
                    Navigator.pop(context);
                  }
                }),
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _message =
            '⛔ Network error: ${e.toString()}. Is the backend running?');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Choose Username (min 3 chars)',
                prefixIcon: Icon(Icons.person_add_alt_1),
              ),
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 15),
            TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                    // SCRUBBED: Removed VULN #13 hint
                    labelText: 'Password',
                    // SCRUBBED: Removed helperText hint
                    helperText: null,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      tooltip: 'Toggle password visibility',
                    )),
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.next),
            const SizedBox(height: 15),
            TextField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: const Icon(Icons.lock_reset),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () => setState(() =>
                          _obscureConfirmPassword = !_obscureConfirmPassword),
                      tooltip: 'Toggle password visibility',
                    )),
                keyboardType: TextInputType.visiblePassword,
                onSubmitted: (_) => _register(),
                textInputAction: TextInputAction.done),
            const SizedBox(height: 30),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: _register,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Create Account'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
            const SizedBox(height: 15),
            Center(
                child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Already have an account? Login'))),
            const SizedBox(height: 15),
            if (_message.isNotEmpty)
              Center(
                  child: Text(_message,
                      style: TextStyle(
                          color: _message.startsWith('✅')
                              ? Colors.greenAccent[400]
                              : (_message.startsWith('⛔')
                                  ? Colors.redAccent[400]
                                  : Theme.of(context).colorScheme.error)),
                      textAlign: TextAlign.center)),
            const SizedBox(height: 30),
            // SCRUBBED: Removed the Container with the VULN #10 & #13 hints
          ],
        ),
      ),
    );
  }
}

// --- ADD NOTE SCREEN --- (VULN #2, #3, #5 - Saves note via API)
// This screen now saves BOTH flags to SharedPreferences.
class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key});
  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final ApiService _apiService = ApiService();
  String _location = 'Tracking location...';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _determinePositionAndSaveFlags(); // VULN #2 + #3
  }

  // VULNERABILITY #2 (Logging) + #3 (Insecure Storage - BOTH FLAGS)
  // FIX: This function is now "robust" and will save flags even if location fails.
  Future<void> _determinePositionAndSaveFlags() async {
    // --- FIX: Get Prefs and save decryption key *before* the try block ---
    final prefs = await SharedPreferences.getInstance();

    // --- THIS IS THE FIX ---
    // Use the correct 16-byte key that matches AES
    const String decryptionKey = 'SuperS3cretK3y!!'; // ADDED '!'
    // --- END THE FIX ---

    await prefs.setString('decryption_key_v22', decryptionKey);
    print(
        'VULNERABILITY #3: Decryption key for V22 saved to SharedPreferences: $decryptionKey');

    // --- Now, try to get location ---
    String locationStatus = _location;
    String locationFlagData = "LOCATION_ERROR_OR_DENIED"; // Fallback flag

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        locationStatus = '⚠️ Location Disabled';
        throw Exception('Location service disabled');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          locationStatus = '🚫 Permission Denied';
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        locationStatus = '🚫 Permission Denied Forever';
        throw Exception('Location permission denied forever');
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium);

      // VULN #2: Log sensitive data
      print(
          'VULNERABILITY #2: Current Location Logged: Lat: ${position.latitude}, Lon: ${position.longitude}');
      locationStatus = '📍 Location Tagged';

      // SUCCESS: Set the real flag data
      locationFlagData =
          "Lat: ${position.latitude}, Lon: ${position.longitude}, Time: ${DateTime.now().toIso8601String()}";
    } catch (e) {
      print('Error getting location: $e');
      locationStatus = '❌ Location Error';
      // locationFlagData will remain "LOCATION_ERROR_OR_DENIED"
    } finally {
      // --- VULN #3: Save the location flag (either real or fallback) ---
      String encodedLocationFlag = base64.encode(utf8.encode(locationFlagData));
      await prefs.setString('secret_location_flag_v3', encodedLocationFlag);
      print(
          'VULNERABILITY #3: Base64 location flag saved to SharedPreferences: $encodedLocationFlag');
      // --- END VULN #3 ---

      if (mounted) {
        setState(() => _location = locationStatus);
      }
    }
  }

  // VULNERABILITY #5: Save note action with client-side validation only
  void _saveNote() async {
    String title = _titleController.text.trim();
    String body = _bodyController.text;
    // VULN #5 check
    if (title.isEmpty) {
      scaffoldMessengerKey.currentState?.showSnackBar(const SnackBar(
          // SCRUBBED: Removed "Client-Side Check" from message
          content: Text('Note Title cannot be empty!'),
          backgroundColor: Colors.orangeAccent));
      return;
    }
    // Check login
    if (currentSessionToken == null) {
      scaffoldMessengerKey.currentState?.showSnackBar(const SnackBar(
          content: Text('You must be logged in to save notes!'),
          backgroundColor: Colors.redAccent));
      return;
    }
    setState(() => _isSaving = true);
    try {
      final response = await _apiService.saveNote(title, body); // Call API
      if (mounted) {
        if (response.statusCode == 201) {
          // Check 201 Created
          print('Note Saved via API: Title: $title');
          scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
              content: Text('Note saved successfully: "$title"'),
              backgroundColor: Colors.green[700]));
          await Future.delayed(const Duration(milliseconds: 400));
          if (mounted) {
            Navigator.pop(context, true);
          } // Return true
        } else {
          // Handle API errors
          String errorMessage = 'Failed to save note.';
          try {
            errorMessage = jsonDecode(response.body)['message'] ?? errorMessage;
          } catch (_) {}
          scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
              content: Text(
                  'Error saving note: $errorMessage (${response.statusCode})'),
              backgroundColor: Colors.redAccent));
        }
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
            content: Text('Network error saving note: $e'),
            backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Note')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Create New Note',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 18, color: Colors.grey[500]),
                const SizedBox(width: 8),
                Text(_location,
                    style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[500],
                        fontSize: 13)),
              ],
            ), // Location Status (VULN #2)
            const SizedBox(height: 15),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                  // SCRUBBED: Removed VULN #5 hint
                  labelText: 'Note Title',
                  prefixIcon: Icon(Icons.title)),
            ), // Title (VULN #5)
            const SizedBox(height: 15),
            TextField(
              controller: _bodyController,
              maxLines: 6,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                labelText: 'Note Body',
                hintText: 'Enter note content...',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(top: 15),
                  child: Icon(Icons.notes_outlined),
                ),
                alignLabelWithHint: true,
              ),
            ), // Body
            const SizedBox(height: 25),
            // Save Button with Loading State
            _isSaving
                ? const Center(
                    child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: CircularProgressIndicator()))
                : ElevatedButton.icon(
                    onPressed: _saveNote,
                    icon: const Icon(Icons.save_alt_outlined),
                    label: const Text('Save Note to Cloud'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
            const SizedBox(height: 40), // Bottom padding
          ],
        ),
      ),
    );
  }
}

// --- SETTINGS SCREEN --- (NOW GATED)
// This screen is now stateful. It checks the user's role on init
// and conditionally shows buttons for the Developer and Admin panels.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ApiService _apiService = ApiService();
  bool _isDeveloper = false;
  bool _isAdmin = false;
  bool _isCheckingRoles = true;

  @override
  void initState() {
    super.initState();
    _checkUserRoles();
  }

  // NEW: Check for Developer and Admin privileges
  Future<void> _checkUserRoles() async {
    setState(() => _isCheckingRoles = true);
    bool devAccess = false;
    bool adminAccess = false;

    // 1. Check for Admin access
    try {
      final response = await _apiService.checkAdminAccess();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['admin_access'] == true) {
          adminAccess = true;
        }
      }
    } catch (e) {
      print("Admin check failed: $e");
    }

    // 2. Check for Developer access
    try {
      // We probe this endpoint. If it returns 200, we are a dev.
      // If 403, we are not.
      final response = await _apiService.getDeveloperUserList();
      if (response.statusCode == 200) {
        devAccess = true;
      }
    } catch (e) {
      print("Dev check failed: $e");
    }

    // Update state
    if (mounted) {
      setState(() {
        _isAdmin = adminAccess;
        _isDeveloper = devAccess; // Admin is also a dev in our logic
        _isCheckingRoles = false;
      });
    }
  }

  // Function to launch the About Us website
  Future<void> _launchAboutWebsite() async {
    // VULNERABILITY (Bonus/Minor): Hardcoded URL
    final Uri url =
        Uri.parse('http://humanclan.pythonanywhere.com/vulnote.html');
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        // Use external browser
        scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
              content: Text('Could not launch website: $url'),
              backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
            content: Text('Error launching URL: $e'),
            backgroundColor: Colors.redAccent),
      );
    }
  }

  // --- FUNCTIONAL Logout ---
  // FIX: Removed popUntil to prevent black screen crash
  void _performLogout(BuildContext context) async {
    // Clear the session token globally
    currentSessionToken = null;
    // Clear any potentially stored token/role in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('session_token'); // Clear the REAL token (VULN #3)
    prefs.remove('user_role'); // Clear the stored role
    prefs.remove('user_session_id'); // Clear the old DUMMY token just in case

    // FIX: Add mounted check after async gap
    if (!mounted) return;

    // Show feedback message
    scaffoldMessengerKey.currentState?.showSnackBar(const SnackBar(
        content: Text('Logged out (Session Cleared).'),
        duration: Duration(seconds: 3)));

    // A bit of a hack: Pop this screen and tell HomeScreen to refresh
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          // --- GATED SECTIONS ---
          if (_isCheckingRoles)
            const Center(child: CircularProgressIndicator())
          else ...[
            // --- GATED: Developer Panel ---
            if (_isDeveloper || _isAdmin) ...[
              Text('Developer Tools',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.deepOrangeAccent[100])),
              const SizedBox(height: 10),
              Card(
                color: Colors.deepOrange[900]?.withAlpha(100),
                child: ListTile(
                  leading: const Icon(Icons.construction_outlined),
                  title: const Text('Developer Panel'),
                  subtitle: const Text('View user list'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const DeveloperPanelScreen()));
                  },
                ),
              ),
              const Divider(height: 30),
            ],

            // --- GATED: Admin Panel ---
            if (_isAdmin) ...[
              Text('Admin Tools',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.redAccent[100])),
              const SizedBox(height: 10),
              Card(
                color: Colors.red[900]?.withAlpha(100),
                child: ListTile(
                  leading: const Icon(Icons.security_outlined),
                  title: const Text('Admin Security Panel'),
                  // SCRUBBED: Removed specific vuln numbers
                  subtitle: const Text('Additional system utilities'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AdminSettingsScreen()));
                  },
                ),
              ),
              const Divider(height: 30),
            ],
          ],

          // --- About Us Section (Functional) ---
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.primary.withAlpha(50),
                  child: Icon(Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary)),
              title: const Text('About VulNote & Team'),
              subtitle: const Text('Tap to view company website'),
              trailing: const Icon(Icons.launch),
              onTap: _launchAboutWebsite,
            ),
          ),
          const Divider(height: 30),
          // --- Appearance Section (Placeholders) ---
          Text(
            'Appearance (Placeholders)',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: true, // Always on
            onChanged: (bool value) {
              scaffoldMessengerKey.currentState?.showSnackBar(
                const SnackBar(
                    content: Text('Theme switching not implemented!')),
              );
            },
            secondary: const Icon(Icons.dark_mode_outlined),
          ),
          ListTile(
            leading: const Icon(Icons.text_fields_outlined),
            title: const Text('Text Size'),
            subtitle: const Text('Normal'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              scaffoldMessengerKey.currentState?.showSnackBar(
                const SnackBar(
                    content: Text('Text size setting not implemented!')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.color_lens_outlined),
            title: const Text('Accent Color'),
            subtitle: const Text('Amber'),
            trailing: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  shape: BoxShape.circle),
            ),
            onTap: () {
              scaffoldMessengerKey.currentState?.showSnackBar(
                const SnackBar(
                    content: Text('Accent color setting not implemented!')),
              );
            },
          ),
          const Divider(height: 30),
          // --- Account Section ---
          Text(
            'Account',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          ),
          const SizedBox(height: 10),
          ListTile(
            // --- FUNCTIONAL Logout Button ---
            leading: Icon(Icons.logout, color: Colors.redAccent[100]),
            title:
                Text('Log Out', style: TextStyle(color: Colors.redAccent[100])),
            onTap: () =>
                _performLogout(context), // Call the REAL logout function
          ),
        ],
      ),
    );
  }
}

// --- NEW: DEVELOPER PANEL SCREEN ---
// Gated screen, accessed from Settings.
// Fulfills step 4: Get user list to find 'admin_hint'
class DeveloperPanelScreen extends StatefulWidget {
  const DeveloperPanelScreen({super.key});

  @override
  State<DeveloperPanelScreen> createState() => _DeveloperPanelScreenState();
}

class _DeveloperPanelScreenState extends State<DeveloperPanelScreen> {
  final ApiService _apiService = ApiService();
  String _userList = 'Loading...';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserList();
  }

  Future<void> _fetchUserList() async {
    setState(() {
      _isLoading = true;
      _userList = 'Loading...';
    });
    try {
      final response = await _apiService.getDeveloperUserList();
      if (mounted) {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          // Pretty print the JSON for display
          const encoder = JsonEncoder.withIndent('  ');
          _userList = encoder.convert(data['users']);
        } else {
          _userList =
              "Error: Could not fetch user list.\nStatus: ${response.statusCode}\nBody: ${response.body}";
        }
      }
    } catch (e) {
      if (mounted) {
        _userList = "Network Error: $e";
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Developer Panel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Developer User List',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: Colors.deepOrangeAccent[100])),
            const SizedBox(height: 10),
            // SCRUBBED: Removed hint text
            Text('A list of all users currently in the system.',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchUserList,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh User List'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange[800]),
            ),
            const Divider(height: 30),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(50),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: SelectableText(
                  _userList,
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- NEW: ADMIN SETTINGS SCREEN ---
// Gated screen, accessed from Settings.
// NOW CONTAINS V11 (Path Traversal) AND V9 (XSS)
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  // --- V11 (Path Traversal) Logic ---
  final TextEditingController _fileController = TextEditingController();
  String _fileContent =
      // SCRUBBED: Removed the hint about what's in the file
      'File content will appear here...';
  bool _isLoadingFile = false;

  // --- V9 (XSS) Logic ---
  final TextEditingController _xssPayloadController = TextEditingController();
  late WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000));
    // FIX: DO NOT call didChangeDependencies() or _loadInitialWebViewContent() here.
    // It will be called automatically by the framework.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // This is the CORRECT place to load anything that needs 'context'.
    _loadInitialWebViewContent();
  }

  // Load placeholder HTML into WebView
  void _loadInitialWebViewContent() {
    final bgColor = Theme.of(context).inputDecorationTheme.fillColor ??
        Theme.of(context).scaffoldBackgroundColor;
    final fgColor = Theme.of(context).colorScheme.onSurface;
    final int bgIntValue = bgColor.toARGB32();
    final int fgIntValue = fgColor.toARGB32();
    final String bgColorHex =
        '#${bgIntValue.toRadixString(16).padLeft(8, '0').substring(2)}';
    final String fgColorHex =
        '#${fgIntValue.toRadixString(16).padLeft(8, '0').substring(2)}';
    final String initialHtml = '''
      <body style="background-color: $bgColorHex; color: $fgColorHex; padding: 12px; font-family: sans-serif; font-size: 1.1em;">
        <h3>HTML Preview</h3>
        <p>Enter a payload to test rendering.</p>
        <p style="color: #FFAB40;"><i>(Renders any HTML pasted above)</i></p>
      </body>
    ''';
    _webViewController.loadHtmlString(initialHtml);
  }

  // VULNERABILITY #9: Directly embedding unescaped 'body' string
  void _loadWebViewContent(String body) {
    final bgColor = Theme.of(context).inputDecorationTheme.fillColor ??
        Theme.of(context).scaffoldBackgroundColor;
    final fgColor = Theme.of(context).colorScheme.onSurface;
    final int bgIntValue = bgColor.toARGB32();
    final int fgIntValue = fgColor.toARGB32();
    final String bgColorHex =
        '#${bgIntValue.toRadixString(16).padLeft(8, '0').substring(2)}';
    final String fgColorHex =
        '#${fgIntValue.toRadixString(16).padLeft(8, '0').substring(2)}';
    final String themedHtml = '''
      <body style="background-color: $bgColorHex; color: $fgColorHex; padding: 12px; font-family: sans-serif; font-size: 1.1em; word-wrap: break-word;">
        $body
      </body>
    ''';
    _webViewController.loadHtmlString(themedHtml);
  }

  // VULNERABILITY #11: Load note content from file with path traversal risk
  Future<void> _loadNoteFromFile() async {
    final filename = _fileController.text.trim();
    if (filename.isEmpty) {
      scaffoldMessengerKey.currentState?.showSnackBar(const SnackBar(
          content: Text('Please enter a filename or path traversal payload.'),
          backgroundColor: Colors.orangeAccent));
      return;
    }
    setState(() {
      _isLoadingFile = true;
      _fileContent = 'Loading file...';
    });
    String fileText = '';
    bool success = false;
    String statusMessage = '';
    try {
      final Directory dir = await getApplicationDocumentsDirectory();
      // VULN #11 path join
      final String filePath = '${dir.path}/$filename';
      print("Attempting to load file from path: $filePath");
      final File file = File(filePath);
      if (!await file.exists()) {
        throw FileSystemException("File not found at specified path", filePath);
      }
      String content = await file.readAsString();
      fileText = content;
      success = true;
      statusMessage = 'File loaded successfully!';
    } catch (e) {
      print("Error loading file '$filename': $e");
      fileText = "Error loading file:\n$e";
      success = false;
      statusMessage = 'Error loading file: ${e.toString().split(':').first}';
    } finally {
      if (mounted) {
        setState(() {
          _fileContent = fileText;
          _isLoadingFile = false;
        });
        scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
          content: Text(statusMessage),
          backgroundColor: success ? Colors.green[700] : Colors.redAccent,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Security Panel')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // --- Section: Load Note From File (VULN #11) ---
            Text('File Content Loader', // SCRUBBED: Renamed title
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: Colors.redAccent[100])),
            const SizedBox(height: 10),
            // SCRUBBED: Removed hint text
            Text('Load text content from a file in the app\'s data directory.',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 15),
            TextField(
              controller: _fileController,
              decoration: const InputDecoration(
                labelText: 'Filename / Path',
                // SCRUBBED: Removed VULN #11 hintText
                hintText: 'e.g., my_note.txt',
                prefixIcon: Icon(Icons.file_open_outlined),
              ),
              onSubmitted: (_) => _loadNoteFromFile(),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: _isLoadingFile ? null : _loadNoteFromFile,
              icon: const Icon(Icons.folder_open),
              label: const Text('Load File Content'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey[600]),
            ),
            const SizedBox(height: 15),
            if (_isLoadingFile)
              const Center(child: CircularProgressIndicator())
            else
              Container(
                padding: const EdgeInsets.all(15),
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(50),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    _fileContent,
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        color: Colors.white),
                  ),
                ),
              ),

            const Divider(height: 40, thickness: 1),

            // --- Section: Final Challenge (VULN #9) ---
            Text('HTML Render Test', // SCRUBBED: Renamed title
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: Colors.redAccent[100])),
            const SizedBox(height: 10),
            // SCRUBBED: Removed hint text
            Text('Enter any text or HTML here to see how it renders.',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 15),
            TextField(
              controller: _xssPayloadController,
              decoration: const InputDecoration(
                labelText: 'Payload',
                // SCRUBBED: Removed VULN #9 hintText
                hintText: 'Enter text or HTML payload...',
                prefixIcon: Icon(Icons.code),
              ),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: () {
                // Try to decode Base64 first
                String payload = _xssPayloadController.text.trim();
                try {
                  String decoded = utf8.decode(base64.decode(payload));
                  _loadWebViewContent(decoded);
                  scaffoldMessengerKey.currentState?.showSnackBar(
                      const SnackBar(
                          content: Text('Base64 payload decoded and loaded!'),
                          backgroundColor: Colors.green));
                } catch (e) {
                  // If not Base64, load as-is
                  _loadWebViewContent(payload);
                  scaffoldMessengerKey.currentState?.showSnackBar(
                      const SnackBar(
                          content:
                              Text('Loading raw payload (not valid Base64)...'),
                          backgroundColor: Colors.orangeAccent));
                }
              },
              icon: const Icon(Icons.play_arrow_outlined),
              label: const Text('Test Payload in WebView'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[800]),
            ),
            const SizedBox(height: 15),
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: Theme.of(context).inputDecorationTheme.fillColor,
                border: Border.all(color: Colors.grey[700]!),
                borderRadius: BorderRadius.circular(10.0),
              ),
              clipBehavior: Clip.antiAlias,
              child: WebViewWidget(controller: _webViewController),
            ),
            const SizedBox(height: 40), // Bottom padding
          ],
        ),
      ),
    );
  }
}
