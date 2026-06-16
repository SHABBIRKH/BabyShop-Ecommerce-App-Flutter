import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:myfirstapp/Productdetail.dart';
import 'package:myfirstapp/firebase_options.dart';
import 'package:myfirstapp/login.dart';

import 'addtocart.dart';
import 'ordershow.dart';
import 'user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AllProductsApp());
}

class AllProductsApp extends StatelessWidget {
  const AllProductsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AllProductsPage(userName: "John Doe"), // Example username
    );
  }
}

class AllProductsPage extends StatefulWidget {
  final String userName;

  const AllProductsPage({Key? key, required this.userName}) : super(key: key);

  @override
  _AllProductsPageState createState() => _AllProductsPageState();
}

class _AllProductsPageState extends State<AllProductsPage> {
  final db = FirebaseFirestore.instance;
  int _selectedIndex = 0;
  String? selectedCategory = "All"; // Default category

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: SingleChildScrollView(
        child: Column(
          
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
             child: Text('All Products',style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize:30)),),
            const SizedBox(height: 20),

            // Category Dropdown with "All" option
            Center(
             child: Text('Sort by Category',style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize:15,),textAlign: TextAlign.center, )),
            FutureBuilder<QuerySnapshot>(
              future: db.collection('categories').get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color:Colors.green));
                }
                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading categories"));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No categories available"));
                }

                // Fetch categories and add "All"
                List<String> categories = snapshot.data!.docs
                    .map((doc) => doc['categoryname'].toString())
                    .toList();
                categories.insert(0, "All"); // Default option

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DropdownButton<String>(
                    value: selectedCategory,
                    hint: const Text("Select Category"),
                    isExpanded: true,
                    onChanged: (newCategory) {
                      setState(() {
                        selectedCategory = newCategory;
                      });
                    },
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            // Product Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StreamBuilder<QuerySnapshot>(
                stream: selectedCategory != null && selectedCategory != "All"
                    ? db.collection('products').where('category', isEqualTo: selectedCategory).snapshots()
                    : db.collection('products').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color:Colors.green));
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text("Error loading products"));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No products found"));
                  }

                  var products = snapshot.data!.docs;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.7,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      DocumentSnapshot product = products[index];
                      return ProductCard(
                        imageUrl: product['image'],
                        productName: product['name'],
                        productPrice: '\$${product['price']}',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailPage(
                                productId: product.id,
                                userName: widget.userName,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
     bottomNavigationBar: BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  selectedItemColor: Colors.green,
  unselectedItemColor: Colors.grey,
  selectedLabelStyle: TextStyle(color: Colors.green, fontWeight: FontWeight.bold), // Explicitly set
  unselectedLabelStyle: TextStyle(color: Colors.grey),
  currentIndex: 2,
  onTap: (index) {
    if (index == 0) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => UserPage(userName: widget.userName)));
    } else if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage(userName: widget.userName)));
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => AllProductsPage(userName: widget.userName)));
    } else if (index == 3) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => OrderConfirmationPage(userId: widget.userName)));
    }
  },
  items: const [
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
    BottomNavigationBarItem(icon: Icon(Icons.shop), label: 'Products'),
    BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Order'),
  ],
),

    );
  }
}

class ProductCard extends StatelessWidget {
  final String imageUrl;
  final String productName;
  final String productPrice;
  final VoidCallback onTap;

  const ProductCard({
    Key? key,
    required this.imageUrl,
    required this.productName,
    required this.productPrice,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.network(
                imageUrl,
                height: 130,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(productName, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
              child: Text(
                productPrice,
                style: const TextStyle(color: Color.fromARGB(255, 76, 175, 140), fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
