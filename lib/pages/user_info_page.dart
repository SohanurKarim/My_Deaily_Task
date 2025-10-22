import 'package:flutter/material.dart';
import '../utils/user_storage.dart';
import 'task_home_page.dart';

class UserInfoPage extends StatefulWidget {
  final VoidCallback onSave;
  final VoidCallback toggleTheme;

  const UserInfoPage({
    super.key,
    required this.onSave,
    required this.toggleTheme,
  });

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _ein = TextEditingController();
  final _workstation = TextEditingController();
  final _supName = TextEditingController();
  final _supEmail = TextEditingController();
  final _ccEmail = TextEditingController();
  final _greeting = TextEditingController(text: "Respected Vaia,");

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final user = UserInfo(
      name: _name.text,
      ein: _ein.text,
      workstation: _workstation.text,
      supervisorName: _supName.text,
      supervisorEmail: _supEmail.text,
      ccEmail: _ccEmail.text,
      greeting: _greeting.text,
    );

    await UserStorage.saveUserInfo(user);
    widget.onSave();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TaskHomePage(toggleTheme: widget.toggleTheme),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Information',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.indigo],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 6,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 8,
                shadowColor: Colors.grey.withOpacity(0.3),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white, Color(0xFFE3F2FD)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _buildField(_name, 'Full Name', Icons.person),
                      _buildField(_ein, 'EIN', Icons.confirmation_number),
                      _buildField(_workstation, 'Workstation Name', Icons.work),
                      _buildField(
                          _supName, 'First Supervisor Name', Icons.supervisor_account),
                      _buildField(_supEmail, 'First Supervisor Email', Icons.email),
                      _buildField(
                          _ccEmail, 'Other Supervisor Email (CC)', Icons.email_outlined),
                      _buildField(_greeting, 'Mail Greeting', Icons.mail, maxLines: 2),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: _save,
                child: Container(
                  width: double.infinity,
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.indigo, Colors.blueAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Save & Continue',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController c, String label, IconData icon,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.indigo),
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.8),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: (v) => v == null || v.isEmpty ? 'Enter $label' : null,
      ),
    );
  }
}
