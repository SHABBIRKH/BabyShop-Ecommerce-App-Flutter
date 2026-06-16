// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:myfirstapp/ordershow.dart';
// import 'addtocart.dart';
// import 'login.dart';
// import 'showproduct.dart';
// import 'user.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   try {
//     await Firebase.initializeApp();
//   } catch (e) {
//     print("Error initializing Firebase: $e");
//   }
// }

// class ProductDetailPage extends StatelessWidget {
//   final String productId;
//   final dynamic userName;

//   const ProductDetailPage({
//     Key? key,
//     required this.productId,
//     required this.userName,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final db = FirebaseFirestore.instance;

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//         title: Image.asset(
//           'assets/logo.png',
//           height: 40,
//           width: 150,
//           fit: BoxFit.contain,
//         ),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             onPressed: () {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (context) => MyLogin()),
//               );
//             },
//             icon: const Icon(
//               Icons.logout,
//               color: Color.fromARGB(255, 72, 195, 220),
//             ),
//           ),
//         ],
//       ),
//       body: Container(
//          constraints: const BoxConstraints.expand(),
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//                 Color.fromARGB(255, 250, 218, 221),
//               Color.fromARGB(255, 197, 234, 248),

//             ],
//           ),
//         ),
//         child: FutureBuilder<DocumentSnapshot>(
//           future: db.collection('products').doc(productId).get(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (snapshot.hasError) {
//               return const Center(child: Text("Error loading product details"));
//             }

//             if (!snapshot.hasData || !snapshot.data!.exists) {
//               return const Center(child: Text("Product not found"));
//             }

//             var productData = snapshot.data!;
//             var productImage = productData['image'];
//             var productName = productData['name'];
//             var productDescription = productData['description'];
//             var productPrice = productData['price'];

//             return SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Center(
//                       child: Image.network(
//                         productImage,
//                         height: 200,
//                         fit: BoxFit.contain,
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Text(
//                       productName,
//                       style: const TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       productDescription,
//                       style: const TextStyle(
//                         fontSize: 16,
//                         color: Colors.white70,
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           '\$$productPrice',
//                           style: const TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.yellowAccent,
//                           ),
//                         ),
//                         ElevatedButton(
//                           onPressed: () async {
//                             try {
//                               await db.collection('Cart').add({
//                                 'productId': productId,
//                                 'name': productName,
//                                 'price': productPrice,
//                                 'image': productImage,
//                                 'description': productDescription,
//                                 'quantity': 1,
//                                 'userid': userName,
//                                 'addedAt': FieldValue.serverTimestamp(),
//                               });
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) =>
//                                       CartPage(userName: userName),
//                                 ),
//                               );
//                             } catch (e) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text('Failed to add product to cart'),
//                                 ),
//                               );
//                             }
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.amberAccent,
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 16.0, vertical: 12.0),
//                           ),
//                           child: const Text(
//                             'Buy Now',
//                             style: TextStyle(
//                               fontSize: 16,
//                               color: Colors.black,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         selectedItemColor: Colors.green,
//         unselectedItemColor: Colors.grey,
//         currentIndex: 0,
//         onTap: (index) {
//           if (index == 0) {
//              Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => UserPage(userName: userName),
//               ),
//             );
//           } else if (index == 1) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => CartPage(userName: userName),
//               ),
//             );
//           } else if (index == 2) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => AllProductsPage(userName: userName),
//               ),
//             );
//           }
//            else if (index == 3) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => OrderConfirmationPage(userId: userName),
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
//             icon: Icon(Icons.shop),
//             label: 'Products',
//           ),
//            BottomNavigationBarItem(
//             icon: Icon(Icons.shopping_bag_outlined),
//             label: 'order',
//           ),
//         ],
//       ),
//     );
//   }
// }



// // Mock Product List Page
// class ProductListPage extends StatelessWidget {
//   final dynamic userName;

//   const ProductListPage({Key? key, required this.userName}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Products')),
//       body: const Center(child: Text("Products Page")),
//     );
//   }
// }




import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:myfirstapp/ordershow.dart';
import 'addtocart.dart';
import 'login.dart';
import 'showproduct.dart';
import 'user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Error initializing Firebase: $e");
  }
}

class ProductDetailPage extends StatelessWidget {
  final String productId;
  final dynamic userName;

  const ProductDetailPage({
    Key? key,
    required this.productId,
    required this.userName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Image.asset(
          'assets/logo.png',
          height: 40,
          width: 150,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => MyLogin()),
              );
            },
            icon: const Icon(Icons.logout, color: Colors.redAccent),
          ),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: db.collection('products').doc(productId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green,) );
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading product details"));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Product not found"));
          }

          var productData = snapshot.data!;
          var productImage = productData['image'];
          var productName = productData['name'];
          var productDescription = productData['description'];
          var productPrice = productData['price'];

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        productImage,
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    productName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    productDescription,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$$productPrice',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          try {
                            await db.collection('Cart').add({
                              'productId': productId,
                              'name': productName,
                              'price': productPrice,
                              'image': productImage,
                              'description': productDescription,
                              'quantity': 1,
                              'userid': userName,
                              'addedAt': FieldValue.serverTimestamp(),
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CartPage(userName: userName),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to add product to cart'),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 4,
                        ),
                        child: const Text(
                          'Buy Now',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        currentIndex: 0, // You may need to manage the index dynamically
        onTap: (index) {
          if (index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => UserPage(userName: userName),
              ),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartPage(userName: userName),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AllProductsPage(userName: userName),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderConfirmationPage(userId: userName),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shop),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            label: 'Order',
          ),
        ],
      ),
    );
  }
}
