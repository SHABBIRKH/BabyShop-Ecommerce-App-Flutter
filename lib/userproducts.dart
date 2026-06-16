import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(EditUserPage(userName: 'guest'));
}

class EditUserPage extends StatefulWidget {
  final String userName;
   EditUserPage({Key? key, required this.userName}) : super(key: key);
  @override
  _EditUserPageState createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Controllers for text fields
  TextEditingController _nameController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _addressController = TextEditingController();

  // To keep track of the gender and role
  String? _gender;
  String _role = 'User'; // Default role is 'User'

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Fetch user data from Firestore
  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      final userDoc = await _firestore.collection('users').doc(widget.userName).get();
      if (userDoc.exists) {
        var data = userDoc.data()!;
        _nameController.text = data['name'] ?? '';
        _emailController.text = data['email'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _addressController.text = data['address'] ?? '';
        _gender = data['gender'];
        _role = data['role'] ?? 'User'; // Default to 'User' if role is not set
        setState(() {});
      }
    }
  }

  // Save updated user data
  Future<void> _saveUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'address': _addressController.text,
        'gender': _gender,
        'role': _role, // Always save 'User' as the role unless explicitly changed
        'updatedAt': FieldValue.serverTimestamp(),
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User data updated successfully')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit User'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name', style: TextStyle(fontSize: 16)),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(hintText: 'Enter your name'),
              ),
              SizedBox(height: 16),
              Text('Email', style: TextStyle(fontSize: 16)),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(hintText: 'Enter your email'),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 16),
              Text('Phone', style: TextStyle(fontSize: 16)),
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(hintText: 'Enter your phone number'),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),
              Text('Address', style: TextStyle(fontSize: 16)),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(hintText: 'Enter your address'),
              ),
              SizedBox(height: 16),
              Text('Gender', style: TextStyle(fontSize: 16)),
              DropdownButton<String>(
                value: _gender,
                hint: Text('Select Gender'),
                onChanged: (value) {
                  setState(() {
                    _gender = value;
                  });
                },
                items: ['Male', 'Female', 'Other']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
              SizedBox(height: 16),
              Text('Role', style: TextStyle(fontSize: 16)),
              // Disable role change if you don't want the user to change their role
              Text(_role, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveUserData,
                child: Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
