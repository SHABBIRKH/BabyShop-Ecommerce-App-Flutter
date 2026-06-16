import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:myfirstapp/firebase_options.dart';
import 'drawer.dart';

import 'editproduct.dart'; // Assuming you have the sidebar drawer

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    print('Firebase initialized successfully!');
  } catch (e) {
    print("Error initializing Firebase: $e");
  }
}

class ProductListPage extends StatefulWidget {
  final String userName;
  const ProductListPage({super.key, required this.userName});

  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final db = FirebaseFirestore.instance;
  List<Map<String, dynamic>> products = [];

  @override
  void initState() {
    super.initState();
    // Fetch products from Firestore
    getProducts();
  }

  // Fetch the list of products from Firestore
  Future<void> getProducts() async {
    try {
      final snapshot = await db.collection('products').get();
      setState(() {
        products = snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  'name': doc['name'],
                  'image': doc['image'],
                  'price': doc['price'],
                  'description': doc['description'],
                  'category': doc['category'],
                })
            .toList();
      });
    } catch (e) {
      print("Error fetching products: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching products")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product List',
         style: TextStyle(backgroundColor: Colors.transparent),
         ),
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
            ),
          ),
      ),
      drawer: sidebar(userName: widget.userName),
    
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
        padding: const EdgeInsets.all(16.0),
        child: products.isEmpty
            ? Center(
                child: CircularProgressIndicator(),
              )
            : ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    color: Colors.transparent,
                    elevation: 0,
                    
                    child: ListTile(
                      leading: product['image'] != null
                          ? Image.network(
                              product['image'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : Icon(Icons.image, color: Color.fromARGB(255, 74, 74, 74)),
                      title: Text(
                        product['name'],
                        style: TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '\$${product['price'].toString()}',
                            style: TextStyle(
                                color: Color.fromARGB(255, 74, 74, 74),
                                fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text(
                            product['description'],
                            style: TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Edit Icon
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              // Navigate to the EditProductPage
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EditProductPage(product: product),
                                ),
                              );
                            },
                          ),
                          // Delete Icon
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              try {
                                // Get the product document ID from the list (assuming you added 'id' when fetching)
                                String productId = product['id'];

                                // Delete the product from Firestore by using the document ID
                                await db
                                    .collection('products')
                                    .doc(productId)
                                    .delete();

                                // Show a confirmation message
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Product deleted'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              } catch (e) {
                                // Handle errors
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Error: $e")),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}