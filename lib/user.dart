import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:myfirstapp/firebase_options.dart';
import 'productdetail.dart';
import 'addtocart.dart';
import 'ordershow.dart';
import 'showproduct.dart';
import 'login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MaterialApp(home: UserPage(userName: "Guest")));
}

class UserPage extends StatefulWidget {
  final String userName;
  UserPage({Key? key, required this.userName}) : super(key: key);

  @override
  _UserPageState createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  int _selectedIndex = 1;
  final List<String> bannerImages = [
    'assets/ban2.jpg',
    'assets/download.jpg',
    'assets/banner.jpg',
  ];
  final db = FirebaseFirestore.instance;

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
      body: SingleChildScrollView(child: _buildBody()),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildCarousel(),
          Text('Latest Products',style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize:30)),
          const SizedBox(height: 10),
        _buildProductGrid(),
      ],
    );
  }
  Widget _buildCarousel() {
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: CarouselSlider(
        items: bannerImages.map((imageUrl) {
          return Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              Positioned(
                bottom: 10,
                left: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Great Deals!',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
        options: CarouselOptions(
          autoPlay: true,
          enlargeCenterPage: true,
          height: 200,
          aspectRatio: 16 / 9,
          viewportFraction: 1.0,
        ),
      ),
    );
  }

   Widget _buildProductGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color:Colors.green));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text('No Products Available'));
        }

        final products = snapshot.data!.docs;

        return GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2, // Adjust grid count based on screen width
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final productData =products[index].data() as Map<String, dynamic>;
final productId = products[index].id; // Get document ID
            final product = products[index].data() as Map<String, dynamic>;

            return InkWell( child : Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: product['image'] ?? '',
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => Icon(Icons.error),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      product['name'] ?? 'Title',
                      style: TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      
                      product['description'] ?? 'No Description',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${product['price'] ?? '0.00'}',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(
          productId: products[index].id,
          userName: widget.userName,
        ),
      ),
    );
  },
  style: ElevatedButton.styleFrom(
    foregroundColor: Colors.white, // Text color
    backgroundColor: Colors.green, // Button color
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12), // Padding
    textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), // Text styling
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12), // Rounded corners
    ),
    elevation: 5, // Shadow effect
    shadowColor: Colors.black54, // Shadow color
  ),
  child:       Icon(Icons.add_shopping_cart, size: 18, color: Colors.white),
),

                      ],
                    ),
                  ),
                ],
              ),
            ),
            onTap: () {
              Navigator.push(
              context,
              MaterialPageRoute(
                              builder: (context) => ProductDetailPage(
                                productId: products[index].id,
                                userName: widget.userName,
                              ),
                            ),
              );
            },
            );
          },
        );
      },
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  selectedItemColor: Colors.green,
  unselectedItemColor: Colors.grey,
  unselectedLabelStyle: TextStyle(color: Colors.grey),
  currentIndex: 0,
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
);

  }
}
