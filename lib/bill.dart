// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:myfirstapp/Productdetail.dart';
// import 'package:myfirstapp/firebase_options.dart';

// import 'addtocart.dart';
// import 'login.dart';
// import 'ordershow.dart';
// import 'showproduct.dart';
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   try {
//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform, // Use the generated FirebaseOptions
  
//     );
  
//   } catch (e) {
//     print("Error initializing Firebase: $e");
//   }
// }

// class BillingForm extends StatefulWidget {
//   final double subtotal;
//   final String userId;

//   // Constructor to receive the subtotal and userId
//   const BillingForm({Key? key, required this.subtotal, required this.userId})
//       : super(key: key);

//   @override
//   _BillingFormState createState() => _BillingFormState();
// }

// class _BillingFormState extends State<BillingForm> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _addressController = TextEditingController();
//   final TextEditingController _phoneController = TextEditingController();

//   bool isLoading = false;
//   Future<void> _removeFromCart(String userId ) async {
//   try {
//     // Find the cart item corresponding to the product and userId
//     var cartQuerySnapshot = await FirebaseFirestore.instance
//         .collection('cart')
//         .where('userid', isEqualTo: userId)
        
//         .get();

//     // If the cart item exists, delete it
//     for (var doc in cartQuerySnapshot.docs) {
//       await doc.reference.delete();
//     }
//   } catch (e) {
//     print("Error removing item from cart: $e");
//   }
// }


//   // Function to submit the form and create an order
//   void _submitOrder() async {
//     if (_formKey.currentState?.validate() ?? false) {
//       setState(() {
//         isLoading = true;
//       });

//       try {
//         // Create an order document in Firestore
//         await FirebaseFirestore.instance.collection('Orders').add({
//           'userId': widget.userId,
//           'name': _nameController.text,
//           'address': _addressController.text,
//           'phone': _phoneController.text,
//           'subtotal': widget.subtotal,
//           'orderDate': Timestamp.now(),
//           'status': 'Pending',
          
//            // Status of the order

//         });

//         // Clear form fields
//         _nameController.clear();
//         _addressController.clear();
//         _phoneController.clear();
//          var cartQuerySnapshot = await FirebaseFirestore.instance
//         .collection('Cart')
//         .where('userid', isEqualTo: widget.userId)
//         .get();

//     // If the cart items exist, delete each item
//     for (var doc in cartQuerySnapshot.docs) {
//       await doc.reference.delete();
//     }
//         // Navigate to order confirmation page
//         Navigator.pushReplacement(
//             context, MaterialPageRoute(builder: (context) => OrderConfirmationPage(userId: widget.userId,)));
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: $e')),
//         );
//       }

//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         leading: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Image.asset('assets/logo.png'),
//         ),
//         title: Center(
//           child: Text(
//             "Welcome",
//             style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
//           ),
//         ),
//         actions: [
//           IconButton(
//             onPressed: () {
//                Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => MyLogin(),
//             ),
//           );
//             },
//             icon: const Icon(Icons.logout, color: Color.fromARGB(255, 72, 195, 220)),
//           ),
//         ],
//       ),
//       body: Container(
         
//                constraints: const BoxConstraints.expand(),
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//                 Color.fromARGB(255, 250, 218, 221),
//               Color.fromARGB(255, 197, 234, 248),

//             ],
//           ),),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Enter your details to complete the order',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        
//                 const SizedBox(height: 20),
//                 TextFormField(
//                   controller: _nameController,
//                   decoration: const InputDecoration(labelText: 'Full Name'),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Please enter your name';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 10),
//                 TextFormField(
//                   controller: _addressController,
//                   decoration: const InputDecoration(labelText: 'Address'),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Please enter your address';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 10),
//                 TextFormField(
//                   controller: _phoneController,
//                   decoration: const InputDecoration(labelText: 'Phone Number'),
//                   keyboardType: TextInputType.phone,
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Please enter your phone number';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 20),
        
//                 // Subtotal display
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text('Subtotal', style: TextStyle(fontSize: 16)),
//                     Text('Rs. ${widget.subtotal.toStringAsFixed(2)}',
//                         style: const TextStyle(fontSize: 16)),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
        
//                 // Submit Button
//                 Center(
//                   child: ElevatedButton(
//                     onPressed: isLoading ? null : _submitOrder,
//                     child: isLoading
//                         ? const CircularProgressIndicator()
//                         : const Text('Place Order'),
//                     style: ElevatedButton.styleFrom(
//                       minimumSize: const Size(double.infinity, 50),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//        bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         selectedItemColor: Colors.green,
//         unselectedItemColor: Colors.grey,
//         currentIndex: 0,
//         onTap: (index) {
//           if (index == 0) {
//             Navigator.pop(context);
//           } else if (index == 1) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => CartPage(userName: widget.userId),
//               ),
//             );
//           } else if (index == 2) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => AllProductsPage(userName: widget.userId),
//               ),
//             );
//           }
//         },
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.home),
//             label: 'Home',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.shopping_cart),
//             label: 'Cart',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.list),
//             label: 'Products',
//           ),
//         ],
//       ),
//     );
//   }
// }






import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:myfirstapp/firebase_options.dart';
import 'addtocart.dart';
import 'login.dart';
import 'ordershow.dart';
import 'showproduct.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print("Error initializing Firebase: $e");
  }
}

class BillingForm extends StatefulWidget {
  final double subtotal;
  final String userId;

  const BillingForm({Key? key, required this.subtotal, required this.userId})
      : super(key: key);

  @override
  _BillingFormState createState() => _BillingFormState();
}

class _BillingFormState extends State<BillingForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool isLoading = false;

  void _submitOrder() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        isLoading = true;
      });

      try {
        await FirebaseFirestore.instance.collection('Orders').add({
          'userId': widget.userId,
          'name': _nameController.text,
          'address': _addressController.text,
          'phone': _phoneController.text,
          'subtotal': widget.subtotal,
          'orderDate': Timestamp.now(),
          'status': 'Pending',
        });

        _nameController.clear();
        _addressController.clear();
        _phoneController.clear();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OrderConfirmationPage(userId: widget.userId),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }

      setState(() {
        isLoading = false;
      });
    }
  }

    InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle( color: Colors.black),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.black,),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.black, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   backgroundColor: Colors.white,
      //   elevation: 1,
      //   title: const Text(
      //     "Billing Details",
      //     style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      //   ),
      //   centerTitle: true,
      //   iconTheme: const IconThemeData(color: Colors.black),
      // ),
        appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset('assets/logo.png', height: 40),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () => Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => MyLogin()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
        
                ),
       child: const Text(
          "Billing Details",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        
              ),
 const SizedBox(height: 10),
              const Text(
                'Enter your details to complete the order',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
               TextFormField(
                controller: _nameController,
                decoration: _inputDecoration('Full Name'),
                validator: (value) => value!.isEmpty ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _addressController,
                decoration: _inputDecoration('Address'),
                validator: (value) => value!.isEmpty ? 'Please enter your address' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _phoneController,
                decoration: _inputDecoration('Phone Number'),
                keyboardType: TextInputType.phone,
                validator: (value) => value!.isEmpty ? 'Please enter your phone number' : null,
              ),
                
              
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal', style: TextStyle(fontSize: 16)),
                  Text('Rs. ${widget.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submitOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color:Colors.green)
                      : const Text('Place Order',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}