// import 'package:flutter/material.dart';
// import 'drawer.dart';

// class AdminPage extends StatelessWidget {
//   final String userName;

//   const AdminPage({super.key, required this.userName});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         appBar: AppBar(
//           title: const Text('Admin Dashboard',style: TextStyle(backgroundColor: Colors.transparent),),
//           flexibleSpace: Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(colors: 
//               [
//                 Color.fromARGB(255, 250, 218, 221),
//                 Color.fromARGB(255, 197, 234, 248),
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,  
              
//               ),
//               border: BorderDirectional(
//                 bottom: BorderSide(
//                   color: Colors.black,
//                   width: 1
//                 ),
//                 top: BorderSide.none,
//                 start: BorderSide.none,
//                 end: BorderSide.none
//               )
//             ),
//           ),
//         ),
//         drawer: sidebar(userName: userName),
//         body: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 Color.fromARGB(255, 250, 218, 221),
//                 Color.fromARGB(255, 197, 234, 248),
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.admin_panel_settings,
//                     size: 100, color: Color.fromRGBO(74, 74, 74, 0.3)),
//                 const SizedBox(height: 20),
//                 Text(
//                   'Welcome, $userName',
//                   style: const TextStyle(
//                     fontSize: 32,
//                     color: Color.fromARGB(255, 74, 74, 74),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ));
//   }
// }





// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'drawer.dart';

// class AdminPage extends StatelessWidget {
//   final String userName;

//   const AdminPage({super.key, required this.userName});

//   Stream<int> _getCount(String collectionName) {
//     return FirebaseFirestore.instance
//         .collection(collectionName)
//         .snapshots()
//         .map((snapshot) => snapshot.docs.length);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Admin Dashboard',
//             style: TextStyle(backgroundColor: Colors.transparent)),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 Color.fromARGB(255, 250, 218, 221),
//                 Color.fromARGB(255, 197, 234, 248),
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       drawer: sidebar(userName: userName),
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
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.admin_panel_settings,
//                   size: 100, color: Color.fromRGBO(74, 74, 74, 0.3)),
//               const SizedBox(height: 20),
//               Text(
//                 'Welcome, $userName',
//                 style: const TextStyle(
//                   fontSize: 32,
//                   color: Color.fromARGB(255, 74, 74, 74),
//                 ),
//               ),
//               const SizedBox(height: 30),
//               _buildStatCard('Users', Icons.people, _getCount('users')),
//               _buildStatCard('Orders', Icons.shopping_bag, _getCount('Orders')),
//               _buildStatCard('Products', Icons.inventory, _getCount('products')),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildStatCard(String title, IconData icon, Stream<int> countStream) {
//     return StreamBuilder<int>(
//       stream: countStream,
//       builder: (context, snapshot) {
//         int count = snapshot.data ?? 0;
//         return Card(
//           margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
//           elevation: 4,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Icon(icon, size: 40, color: Colors.blueGrey),
//                 Text('$count $title',
//                     style:
//                         const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }










import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'drawer.dart';

class AdminPage extends StatelessWidget {
  final String userName;

  const AdminPage({super.key, required this.userName});

  Stream<int> getCount(String collection) {
    return FirebaseFirestore.instance.collection(collection).snapshots().map((snapshot) => snapshot.size);
  }


// this func only shows 2 products not recent. for recent createdAt field is created  
Stream<List<Map<String, dynamic>>> getRecentProducts() {
  return FirebaseFirestore.instance
      .collection('products')
      .snapshots()
      .map((snapshot) {
        var products = snapshot.docs.map((doc) => doc.data()).toList();
        return products.reversed.take(3).toList(); // Take the last two products
      });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard', style: TextStyle(backgroundColor: Colors.transparent)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 250, 218, 221),
                Color.fromARGB(255, 197, 234, 248),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: BorderDirectional(
              bottom: BorderSide(color: Colors.black, width: 1),
            ),
          ),
        ),
      ),
      drawer: sidebar(userName: userName),
      body: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, Admin',
                style: const TextStyle(
                  fontSize: 32,
                  color: Color.fromARGB(255, 74, 74, 74),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  StreamBuilder<int>(
                    stream: getCount('users'),
                    builder: (context, snapshot) {
                      return StatCard(
                        title: 'Users',
                        count: snapshot.data?.toString() ?? '0',
                      );
                    },
                  ),
                  StreamBuilder<int>(
                    stream: getCount('Orders'),
                    builder: (context, snapshot) {
                      return StatCard(
                        title: 'Orders',
                        count: snapshot.data?.toString() ?? '0',
                      );
                    },
                  ),
                  StreamBuilder<int>(
                    stream: getCount('products'),
                    builder: (context, snapshot) {
                      return StatCard(
                        title: 'Products',
                        count: snapshot.data?.toString() ?? '0',
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Recent Products',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: getRecentProducts(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('No recent products available');
                  }
                  return Column(
                    children: snapshot.data!.map((product) {
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: Image.network(
                            product['image'] ?? '',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                          title: Text(product['name'] ?? 'No Name'),
                          subtitle: Text('Price: Rs. ${product['price'] ?? 'N/A'}'),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String count;

  const StatCard({super.key, required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              count,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
            ),
          ],
        ),
      ),
    );
  }
}


