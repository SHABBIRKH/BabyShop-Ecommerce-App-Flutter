import 'package:myfirstapp/admin/alluser.dart';
import 'package:myfirstapp/admin/product.dart';
import 'package:flutter/material.dart';
import 'package:myfirstapp/admin/admin.dart';
import 'package:myfirstapp/login.dart';
import 'category.dart';
import 'showproduct.dart';
import 'orders.dart';
import 'alluser.dart';

class sidebar extends StatelessWidget {
  final String userName;
  const sidebar({super.key, required this.userName});
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(10)),
                  child: Image.asset('assets/logo.png'),
                ),
                // const SizedBox(height: 10),
                Text(
                  userName, // Display the userName dynamically
                  style: const TextStyle(
                    color: Color.fromARGB(255, 74, 74, 74),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            title: const Text('Dashboard'),
            leading: const Icon(Icons.dashboard),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminPage(userName: userName),
                ),
              );
            },
          ),
          ListTile(
            title: const Text('Categories'),
            leading: const Icon(Icons.category),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => MyCategory(
                    userName: userName,
                  ), // Pass userName
                ),
              );
            },
          ),
          ListTile(
            title: const Text('Products'),
            leading: const Icon(Icons.shopping_bag),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductForm(
                    userName: userName,
                  ), // Pass userName
                ),
              );
            },
          ),
          ListTile(
            title: const Text('Orders'),
            leading: const Icon(Icons.shopping_bag),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderConfirmationPage(
                    userName: userName,
                  ), // Pass userName
                ),
              );
            },
          ),
          ListTile(
            title: const Text('show Products'),
            leading: const Icon(Icons.shopping_bag),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductListPage(
                    userName: userName,
                  ), // Pass userName
                ),
              );
            },
          ),
          ListTile(
            title: const Text('user Details'),
            leading: const Icon(Icons.settings),
            onTap: () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UsersPage(
                      // Pass userName
                      userName: userName,
                    ),
                  ));
            },
          ),
          ListTile(
            title: const Text('Logout'),
            leading: const Icon(Icons.exit_to_app),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => MyLogin(), // Pass userName
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
