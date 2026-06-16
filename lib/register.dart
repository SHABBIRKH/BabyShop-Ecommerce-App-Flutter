import 'package:myfirstapp/login.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myfirstapp/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

class MyRegister extends StatelessWidget {
  const MyRegister({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.yellow,
        textTheme: GoogleFonts.josefinSansTextTheme(),
      ),
      home: const RegistrationPage(),
    );
  }
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  String? _gender;
  final String? _role = 'user'; // Default role is User

  // Firebase Authentication instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Register the user with Firebase Authentication
        UserCredential userCredential =
            await _auth.createUserWithEmailAndPassword(
          email: _emailController.text,
          password: _passwordController.text,
        );

        // Get the user object
        User? user = userCredential.user;

        // Store the user data in Firestore
        await _firestore.collection('users').doc(user?.uid).set({
          'name': _nameController.text,
          'email': _emailController.text,
          'phone': _phoneController.text,
          'address': _addressController.text,
          'gender': _gender,
          'role': _role, // Storing the role (Admin/User)
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Show success message and navigate
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Registration Successful! please login to continue')));
            await Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LoginPage(),
            ),
          );
        // Navigate to home page or login screen
        // Example: Navigator.pushReplacementNamed(context, '/home');
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        // Add ScrollView here
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 250, 218, 221),
                Color.fromARGB(255, 197, 234, 248),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child : Column(children: [
            Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50)
            ),
            child: Image.asset('assets/logo.png'),
          ),
          
           Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Get the screen size
                  double screenWidth = constraints.maxWidth;
                  double screenHeight = constraints.maxHeight;

                  // Define responsive font size and padding
                  double fontSize = screenWidth < 400 ? 18 : 20;
                  double padding = screenWidth < 400 ? 12 : 16;

                  return Card(
                    color: Colors.transparent, // Semi-transparent white background
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(padding),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Register',
                              style: TextStyle(
                                fontSize: fontSize +
                                    12, // Adjusting font size for larger screens
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 74, 74, 74),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildTextFormField(
                              controller: _nameController,
                              label: 'Name',
                              icon: Icons.person,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildTextFormField(
                              controller: _emailController,
                              label: 'Email',
                              icon: Icons.email,
                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty ||
                                    !RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                        .hasMatch(value)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildTextFormField(
                              controller: _phoneController,
                              label: 'Phone Number',
                              icon: Icons.phone,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your phone number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildTextFormField(
                              controller: _passwordController,
                              label: 'Password',
                              icon: Icons.lock,
                              obscureText: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildTextFormField(
                              controller: _addressController,
                              label: 'Address',
                              icon: Icons.home,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildGenderDropdown(),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _register,
                              style: ElevatedButton.styleFrom(
                                     side: BorderSide(color: Color.fromARGB(255, 74, 74, 74),width: 1),
                                backgroundColor:
                                    Colors.transparent,
                                    
                                padding: EdgeInsets.symmetric(
                                    vertical: screenWidth < 400 ? 12 : 15,horizontal: 20),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                'Register',
                                style: TextStyle(
                                    fontSize: fontSize, color: Color.fromARGB(255, 74, 74, 74) ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Navigating to Login...')),
                                );
                                 Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                                builder: (context) => const MyLogin()),
                          );
                              },
                              child: const Text(
                                'Already have an account? Login',
                                style: TextStyle(
                                  // color: Colors.orange,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ])),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
          labelStyle: TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                          enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color.fromARGB(255, 74, 74, 74),width: 1),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                          borderRadius: BorderRadius.circular(15),
                        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        
        prefixIcon: Icon(
          icon,
          color: Color.fromARGB(255, 74, 74, 74),
        ),
        
      ),
      validator: validator,
    );    
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      value: _gender,
      decoration: InputDecoration(
          labelStyle: TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                          enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color.fromARGB(255, 74, 74, 74),width: 1),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                          borderRadius: BorderRadius.circular(15),
                        ),
        labelText: 'Gender',
         border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: <String>['Male', 'Female', 'Other']
          .map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _gender = newValue;
        });
      },
      validator: (value) {
        if (value == null) {
          return 'Please select your gender';
        }
        return null;
      },
    );
  }
}




// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:babyshophub/firebase_options.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
// }

// class MyRegister extends StatelessWidget {
//   const MyRegister({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         primarySwatch: Colors.yellow,
//       ),
//       home: const RegistrationPage(),
//     );
//   }
// }

// class RegistrationPage extends StatefulWidget {
//   const RegistrationPage({super.key});

//   @override
//   _RegistrationPageState createState() => _RegistrationPageState();
// }

// class _RegistrationPageState extends State<RegistrationPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _addressController = TextEditingController();
//   String? _gender;
//   final String? _role = 'User';

//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   Future<void> _register() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         UserCredential userCredential =
//             await _auth.createUserWithEmailAndPassword(
//           email: _emailController.text,
//           password: _passwordController.text,
//         );

//         User? user = userCredential.user;

//         await _firestore.collection('users').doc(user?.uid).set({
//           'name': _nameController.text,
//           'email': _emailController.text,
//           'phone': _phoneController.text,
//           'address': _addressController.text,
//           'gender': _gender,
//           'role': _role,
//           'createdAt': FieldValue.serverTimestamp(),
//         });

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Registration Successful')),
//         );

//         Navigator.of(context).pop();
//       } catch (e) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text('Error: $e')));
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Color.fromARGB(255, 250, 218, 221),
//               Color.fromARGB(255, 197, 234, 248),
//             ],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child : Column(children: [
//           Container(
//             width: 150,
//             height: 150,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(50)
//             ),
//             child: Image.asset('../assets/logo.png'),
//           ),
//          Center(
//           child: SingleChildScrollView(
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(
//                 maxWidth: 400, // Adjusts form width for larger screens
//                 minWidth: 300, // Ensures proper scaling on smaller screens
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Card(
//                   elevation: 8,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Text(
//                             'Register',
//                             style: TextStyle(
//                               fontSize: 24,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           _buildTextFormField(
//                             controller: _nameController,
//                             label: 'Name',
//                             icon: Icons.person,
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your name';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 16),
//                           _buildTextFormField(
//                             controller: _emailController,
//                             label: 'Email',
//                             icon: Icons.email,
//                             validator: (value) {
//                               if (value == null ||
//                                   value.isEmpty ||
//                                   !RegExp(r'^[^@]+@[^@]+\.[^@]+')
//                                       .hasMatch(value)) {
//                                 return 'Please enter a valid email';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 16),
//                           _buildTextFormField(
//                             controller: _phoneController,
//                             label: 'Phone Number',
//                             icon: Icons.phone,
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your phone number';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 16),
//                           _buildTextFormField(
//                             controller: _passwordController,
//                             label: 'Password',
//                             icon: Icons.lock,
//                             obscureText: true,
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your password';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 16),
//                           _buildTextFormField(
//                             controller: _addressController,
//                             label: 'Address',
//                             icon: Icons.home,
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your address';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 16),
//                           _buildGenderDropdown(),
//                           const SizedBox(height: 16),
//                           ElevatedButton(
//                             onPressed: _register,
//                             style: ElevatedButton.styleFrom(
//                               padding:
//                                   const EdgeInsets.symmetric(vertical: 14),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                             child: const Text(
//                               'Register',
//                               style: TextStyle(fontSize: 16),
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//                           TextButton(
//                             onPressed: () {
//                               Navigator.of(context).pop();
//                             },
//                             child: const Text(
//                               'Already have an account? Login',
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//     ])  ),
//     );
//   }

//   Widget _buildTextFormField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     bool obscureText = false,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//       validator: validator,
//     );
//   }

//   Widget _buildGenderDropdown() {
//     return DropdownButtonFormField<String>(
//       value: _gender,
//       decoration: InputDecoration(
//         labelText: 'Gender',
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//       items: ['Male', 'Female', 'Other']
//           .map((gender) => DropdownMenuItem<String>(
//                 value: gender,
//                 child: Text(gender),
//               ))
//           .toList(),
//       onChanged: (value) {
//         setState(() {
//           _gender = value;
//         });
//       },
//       validator: (value) {
//         if (value == null) return 'Please select your gender';
//         return null;
//       },
//     );
//   }
// }

