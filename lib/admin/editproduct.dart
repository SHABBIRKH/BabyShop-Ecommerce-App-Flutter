import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:myfirstapp/firebase_options.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'drawer.dart'; // Assuming you have the sidebar drawer
Future<void> main() async {
  var Firebase;
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}
class EditProductPage extends StatefulWidget {
  final Map<String, dynamic> product;  // Product data passed for editing

  const EditProductPage({super.key, required this.product});

  @override
  _EditProductPageState createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final db = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  String? selectedCategory;
  List<String> categories = [];
  File? _image;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.product['name'] ?? '';
    _descriptionController.text = widget.product['description'] ?? '';
    _priceController.text = widget.product['price']?.toString() ?? '';
    selectedCategory = widget.product['category'] ?? '';  // Fallback to an empty string if null

    getCategories();
  }

  Future<void> getCategories() async {
    try {
      final snapshot = await db.collection('categories').get();
      setState(() {
        categories = snapshot.docs
            .map((doc) => doc['categoryname'].toString())
            .toList();
      });
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      String imageUrl = widget.product['image'] ?? ''; // Default to current image if not available
      if (_image != null) {
        imageUrl = await _uploadToCloudinary(_image!);  // Upload new image if picked
      }

      try {
        await db.collection('products').doc(widget.product['id']).update({
          'name': _nameController.text,
          'description': _descriptionController.text,
          'price': double.tryParse(_priceController.text) ?? 0.0,  // Default to 0 if not a valid number
          'category': selectedCategory,
          'image': imageUrl,  // Use updated image URL
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Product updated successfully")),
        );

        Navigator.pop(context);  // Go back after successful update
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error updating product: $e")),
        );
      }
    }
  }

  Future<String> _uploadToCloudinary(File image) async {
    String cloudinaryUrl = 'https://api.cloudinary.com/v1_1/dbivu2nuz/image/upload';
    String preset = 'jishepvx';

    final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl))
      ..fields['upload_preset'] = preset
      ..files.add(await http.MultipartFile.fromPath('file', image.path));

    final response = await request.send();
    if (response.statusCode == 200) {
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      final jsonMap = jsonDecode(responseString);
      return jsonMap['secure_url'];
    } else {
      throw Exception('Failed to upload image');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Product'),
        backgroundColor: Color(0xFFB1B9C4),
      ),
      drawer: sidebar(userName: widget.product['userName'] ?? ''),  // Assuming userName is available in the product data
    
      body: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Text(
                  'Edit Product',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
        
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Product Name',
                    labelStyle: const TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 0, 0, 0), width: 1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 0, 0, 0), width: 2.0),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: Icon(Icons.text_fields, color: const Color.fromARGB(255, 0, 0, 0)),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter product name';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
        
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Product Description',
                    labelStyle: const TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 0, 0, 0), width: 1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 0, 0, 0), width: 2.0),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: Icon(Icons.description, color: const Color.fromARGB(255, 0, 0, 0)),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter product description';
                    }
                    return null;
                  },
                  maxLines: 3,
                ),
                SizedBox(height: 16),
        
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Product Price',
                    labelStyle: const TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 0, 0, 0), width: 1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 0, 0, 0), width: 2.0),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: Icon(Icons.attach_money, color: const Color.fromARGB(255, 0, 0, 0)),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter product price';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid price';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
        
               DropdownButtonFormField<String>(
  value: categories.contains(selectedCategory) ? selectedCategory : null,  // ✅ Ensure the value exists in categories
  hint: Text(
    "Select Category",
    style: TextStyle(color: Colors.white),
  ),
  onChanged: (newValue) {
    setState(() {
      selectedCategory = newValue ?? '';
    });
  },
  validator: (value) {
    if (value == null || value.isEmpty) {
      return "Please select a category";
    }
    return null;
  },
  items: categories.map((category) {
    return DropdownMenuItem<String>(
      value: category,
      child: Text(
        category,
        style: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)),
      ),
    );
  }).toList(),
  decoration: InputDecoration(
    labelText: 'Product Category',
    labelStyle: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: const Color.fromARGB(255, 0, 0, 0), width: 1),
      borderRadius: BorderRadius.circular(15),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: const Color.fromARGB(255, 0, 0, 0), width: 2.0),
      borderRadius: BorderRadius.circular(15),
    ),
    prefixIcon: Icon(Icons.category, color: const Color.fromARGB(255, 0, 0, 0)),
  ),
  style: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)),
),

                SizedBox(height: 16),
        
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 80.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB1B9C4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      elevation: 5,
                    ),
                    onPressed: _pickImage,
                    child: const Text(
                      'Pick Image',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 44),
        
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 80.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB1B9C4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      elevation: 5,
                    ),
                    onPressed: _updateProduct,
                    child: const Text(
                      'Update Product',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}