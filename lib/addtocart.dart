import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'bill.dart';
import 'login.dart';
import 'showproduct.dart';
import 'user.dart';
import 'ordershow.dart';

class CartPage extends StatelessWidget {
  final String userName;
  const CartPage({Key? key, required this.userName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: const Center(child: Text('Please login to view the cart.')),
      );
    }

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
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('Cart')
            .where('userid', isEqualTo: userName)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color:Colors.green));
          }

          final cartItems = snapshot.data!.docs;
          double subtotal = cartItems.fold(0, (sum, item) => sum + item['price']);

          return Container(
            padding: const EdgeInsets.all(16),
           
            child: Column(
              children: [
                Text('Your Cart',style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize:30), ),
                
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      var item = cartItems[index];
                      String imageUrl = item['image'] ?? '';
                      String itemName = item['name'] ?? 'Unnamed Item';
                      int quantity = item['quantity'] ?? 1;
                      double totalPrice = item['price']?.toDouble() ?? 0.0;
                      double unitPrice = totalPrice / quantity;

                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  imageUrl,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(itemName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 5),
                                    Text('Rs. ${totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, color: Colors.green)),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                                        onPressed: () {
                                          if (quantity > 1) {
                                            FirebaseFirestore.instance.collection('Cart').doc(item.id).update({'quantity': quantity - 1, 'price': unitPrice * (quantity - 1)});
                                          }
                                        },
                                      ),
                                      Text('$quantity', style: const TextStyle(fontSize: 16)),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle, color: Colors.blue),
                                        onPressed: () {
                                          FirebaseFirestore.instance.collection('Cart').doc(item.id).update({'quantity': quantity + 1, 'price': unitPrice * (quantity + 1)});
                                        },
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => FirebaseFirestore.instance.collection('Cart').doc(item.id).delete(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            Text('Rs. ${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, color: Colors.green)),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
  onPressed: () {
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart is empty! Add items before proceeding.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BillingForm(subtotal: subtotal, userId: userId!),
        ),
      );
    }
  },
  style: ElevatedButton.styleFrom(
    minimumSize: const Size(double.infinity, 50),
    backgroundColor: Colors.green,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ),
  child: const Text('Buy Now', style: TextStyle(fontSize: 18, color: Colors.white)),
),

                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => UserPage(userName: userName)));
          } else if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage(userName: userName)));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => AllProductsPage(userName: userName)));
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => OrderConfirmationPage(userId: userName)));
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
