// import 'package:flutter/material.dart';
// import '../utils/user_storage.dart';
//
// class UserInfoUpdate extends StatefulWidget {
//   final VoidCallback onSave;
//   const UserInfoUpdate({super.key, required this.onSave});
//
//   @override
//   State<UserInfoUpdate> createState() => _UserInfoUpdateState();
// }
//
// class _UserInfoUpdateState extends State<UserInfoUpdate> {
//   final _formKey = GlobalKey<FormState>();
//   final _name = TextEditingController();
//   final _ein = TextEditingController();
//   final _workstation = TextEditingController();
//   final _supName = TextEditingController();
//   final _supEmail = TextEditingController();
//   final _ccEmail = TextEditingController();
//   final _greeting = TextEditingController(text: "Respected Vaia,");
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUser();
//   }
//
//   void _loadUser() async {
//     final user = await UserStorage.getUserInfo();
//     if (user != null) {
//       _name.text = user.name;
//       _ein.text = user.ein;
//       _workstation.text = user.workstation;
//       _supName.text = user.supervisorName;
//       _supEmail.text = user.supervisorEmail;
//       _ccEmail.text = user.ccEmail;
//       _greeting.text = user.greeting;
//     }
//   }
//
//   void _save() async {
//     if (!_formKey.currentState!.validate()) return;
//     final user = UserInfo(
//       name: _name.text,
//       ein: _ein.text,
//       workstation: _workstation.text,
//       supervisorName: _supName.text,
//       supervisorEmail: _supEmail.text,
//       ccEmail: _ccEmail.text,
//       greeting: _greeting.text,
//     );
//     await UserStorage.saveUserInfo(user);
//     widget.onSave();
//     Navigator.pop(context); // go back to home
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text('Update Profile'),
//         centerTitle: true,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Colors.blueAccent, Colors.indigo],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               _buildField(_name, 'Full Name', Icons.person),
//               _buildField(_ein, 'EIN', Icons.confirmation_number),
//               _buildField(_workstation, 'Workstation Name', Icons.work),
//               _buildField(_supName, '1st Supervisor Name', Icons.supervisor_account),
//               _buildField(_supEmail, '1st Supervisor Email', Icons.email),
//               _buildField(_ccEmail, 'Other Supervisor Email (CC)', Icons.email_outlined),
//               _buildField(_greeting, 'Mail Greeting', Icons.mail, maxLines: 2),
//               const SizedBox(height: 30),
//               GestureDetector(
//                 onTap: _save,
//                 child: Container(
//                   width: double.infinity,
//                   height: 55,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Colors.indigo, Colors.blueAccent],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(30),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.blueAccent.withOpacity(0.5),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: const Center(
//                     child: Text(
//                       'Update Profile',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         letterSpacing: 1,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildField(TextEditingController c, String label, IconData icon,
//       {int maxLines = 1}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: TextFormField(
//         controller: c,
//         maxLines: maxLines,
//         decoration: InputDecoration(
//           prefixIcon: Icon(icon, color: Colors.indigo),
//           labelText: label,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white.withOpacity(0.9),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         ),
//         validator: (v) => v == null || v.isEmpty ? 'Enter $label' : null,
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import '../utils/user_storage.dart';

class UserInfoUpdate extends StatefulWidget {
  final VoidCallback onSave;
  const UserInfoUpdate({super.key, required this.onSave});

  @override
  State<UserInfoUpdate> createState() => _UserInfoUpdateState();
}

class _UserInfoUpdateState extends State<UserInfoUpdate> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _ein = TextEditingController();
  final _workstation = TextEditingController();
  final _supName = TextEditingController();
  final _supEmail = TextEditingController();
  final _ccEmail = TextEditingController();
  final _greeting = TextEditingController(text: "Respected Vaia,");

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    final user = await UserStorage.getUserInfo();
    if (user != null) {
      _name.text = user.name;
      _ein.text = user.ein;
      _workstation.text = user.workstation;
      _supName.text = user.supervisorName;
      _supEmail.text = user.supervisorEmail;
      _ccEmail.text = user.ccEmail;
      _greeting.text = user.greeting;
    }
  }

  void _save() async {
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
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
      appBar: AppBar(
        title: const Text('Your Profile'),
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
              // Single Card wrapping all fields
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 8,
                color: isDark ? Colors.grey[850] : Colors.white,
                shadowColor: Colors.black26,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildField(_name, 'Full Name', Icons.person, isDark: isDark),
                      _buildField(_ein, 'EIN', Icons.confirmation_number, isDark: isDark),
                      _buildField(_workstation, 'Workstation Name', Icons.work, isDark: isDark),
                      _buildField(_supName, '1st Supervisor Name', Icons.supervisor_account, isDark: isDark),
                      _buildField(_supEmail, '1st Supervisor Email', Icons.email, isDark: isDark),
                      _buildField(_ccEmail, 'Other Supervisor Email (CC)', Icons.email_outlined, isDark: isDark),
                      _buildField(_greeting, 'Mail Greeting', Icons.mail, maxLines: 2, isDark: isDark),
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
                      'Update Profile',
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
      {int maxLines = 1, required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: isDark ? Colors.blueAccent : Colors.indigo),
          labelText: label,
          labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.indigo[700]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: (v) => v == null || v.isEmpty ? 'Enter $label' : null,
      ),
    );
  }
}
