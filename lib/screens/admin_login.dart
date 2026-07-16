import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/pin_storage.dart' as pin_storage;
import '../services/admin_auth_service.dart';
import '../main.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  static const String _pinStorageKey = 'fundedx_admin_pin';

  final emailController = TextEditingController();
  final passController = TextEditingController();
  final pinController = TextEditingController();
  final confirmPinController = TextEditingController();
  bool showPinSetup = false;

  String? get savedPin => pin_storage.readPin(_pinStorageKey);

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    pinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }

  Future<bool> ensureFirebaseAdminLogin() async {
    try {
      await AdminAuthService.ensureSignedIn();
      return true;
    } catch (e) {
      showMessage(e.toString());
      return false;
    }
  }

  Future<void> login() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passController.text.trim();

    if (email == AdminAuthService.adminEmail &&
        password == AdminAuthService.adminPassword) {
      final firebaseOk = await ensureFirebaseAdminLogin();
      if (!firebaseOk) return;
      setState(() {
        showPinSetup = true;
      });
    } else {
      showMessage("Access Denied");
    }
  }

  Future<void> createPin() async {
    final pin = pinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    if (pin.length != 4 || confirmPin.length != 4) {
      showMessage("PIN must be exactly 4 digits");
      return;
    }

    if (pin != confirmPin) {
      showMessage("PIN and confirm PIN must match");
      return;
    }

    pin_storage.savePin(_pinStorageKey, pin);
    final firebaseOk = await ensureFirebaseAdminLogin();
    if (!firebaseOk) return;
    openAdminHome();
  }

  Future<void> loginWithPin() async {
    if (pinController.text.trim() == savedPin) {
      final firebaseOk = await ensureFirebaseAdminLogin();
      if (!firebaseOk) return;
      openAdminHome();
    } else {
      showMessage("Wrong PIN");
    }
  }

  void openAdminHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => AdminHome()),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPin = savedPin != null && savedPin!.length == 4;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasPin) ...buildPinLogin(),
              if (!hasPin && showPinSetup) ...buildPinSetup(),
              if (!hasPin && !showPinSetup) ...buildPasswordLogin(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> buildPasswordLogin() {
    return [
      Text("Admin Login", style: TextStyle(color: Colors.white, fontSize: 24)),
      SizedBox(height: 20),
      TextField(
        controller: emailController,
        decoration: InputDecoration(
          hintText: "Email",
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      SizedBox(height: 10),
      TextField(
        controller: passController,
        obscureText: true,
        decoration: InputDecoration(
          hintText: "Password",
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      SizedBox(height: 20),
      ElevatedButton(
        onPressed: login,
        child: Text("Login"),
      ),
    ];
  }

  List<Widget> buildPinSetup() {
    return [
      Text("Create 4 Digit PIN",
          style: TextStyle(color: Colors.white, fontSize: 24)),
      SizedBox(height: 20),
      buildPinField(pinController, "PIN"),
      SizedBox(height: 10),
      buildPinField(confirmPinController, "Confirm PIN"),
      SizedBox(height: 20),
      ElevatedButton(
        onPressed: createPin,
        child: Text("Create PIN"),
      ),
    ];
  }

  List<Widget> buildPinLogin() {
    return [
      Text("Enter PIN", style: TextStyle(color: Colors.white, fontSize: 24)),
      SizedBox(height: 20),
      buildPinField(pinController, "4 Digit PIN"),
      SizedBox(height: 20),
      ElevatedButton(
        onPressed: loginWithPin,
        child: Text("Open"),
      ),
    ];
  }

  Widget buildPinField(TextEditingController controller, String hintText) {
    return TextField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      decoration: InputDecoration(
        hintText: hintText,
        counterText: "",
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
