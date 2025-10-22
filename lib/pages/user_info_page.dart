import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_task/models/userInfo_model.dart';
import 'package:my_task/utils/user_storage.dart';
import 'package:my_task/pages/task_home_page.dart';

class UserInfoPage extends StatefulWidget {
  final VoidCallback toggleTheme;

  const UserInfoPage({
    super.key,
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

  Future<void> _saveAndContinue() async {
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

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TaskHomePage(toggleTheme: widget.toggleTheme),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _ein.dispose();
    _workstation.dispose();
    _supName.dispose();
    _supEmail.dispose();
    _ccEmail.dispose();
    _greeting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gradientColors = [Colors.indigo, Colors.blueAccent];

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
                shadowColor: Colors.indigo.withOpacity(0.4),
                margin: const EdgeInsets.only(top: 10),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildField(_name, 'Full Name', Icons.person),
                      _buildField(
                        _ein,
                        'EIN',
                        Icons.confirmation_number,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                      ),
                      _buildField(
                          _workstation, 'Workstation Name', Icons.work),
                      _buildField(_supName, 'Supervisor Name', Icons.supervisor_account),
                      _buildField(
                          _supEmail, 'Supervisor Email', Icons.email_outlined),
                      _buildField(_ccEmail, 'CC Email (Optional)',
                          Icons.mark_email_read_outlined,
                          required: false),
                      _buildField(_greeting, 'Mail Greeting', Icons.mail,
                          maxLines: 2),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),
              GestureDetector(
                onTap: _saveAndContinue,
                child: Container(
                  width: double.infinity,
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: gradientColors),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Text(
                      'Save & Continue',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    bool required = true,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.indigo),
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.95),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: (value) => required && (value == null || value.isEmpty)
            ? 'Enter $label'
            : null,
      ),
    );
  }
}
