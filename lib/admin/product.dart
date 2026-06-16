import 'dart:convert';
import 'dart:core';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'drawer.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
class ProductForm extends StatefulWidget {
  final String userName;
  const ProductForm({Key? key, required this.userName}) : super(key: key);
  @override
  _ProductFormState createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final db = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  File? _image; // Use File type instead of dynamic
  final picker = ImagePicker();

  // Controllers for each input field
  TextEditingController nameController = TextEditingController();

  TextEditingController priceController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController quantityController = TextEditingController();

  String? selectedCategory; // To store selected category
  List<String> categories = []; // List to hold categories

  // Fetch categories from Firestore
  Future<void> getCategories() async {
    try {
      final snapshot = await db.collection('categories').get();
      setState(() {
        categories =
            snapshot.docs.map((doc) => doc['categoryname'].toString()).toList();
      });
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  // Function for mobile image picking
Future<void> _pickImage() async {
  if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
    // If running on Web or Desktop, use FilePicker
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _image = File(result.files.single.path!);
      });
    }
  } else {
    // If running on Mobile (Android/iOS), use ImagePicker
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }
}



  @override
  void initState() {
    super.initState();
    getCategories();
  }

  // Function to handle form submission

  Future<void> submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Create a new product document in Firebase
      String imageUrl = await _uploadToCloudinary(_image);
      try {
        await db.collection('products').add({
          'name': nameController.text,
          'image': imageUrl,
          'price': double.parse(priceController.text),
          'description': descriptionController.text,
          // 'quantity': int.parse(_quantityController.text),
          'category': selectedCategory,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Product added successfully")),
        );

        // Clear form after submission
        nameController.clear();
       priceController.clear();
        descriptionController.clear();
        // quantityController.clear();
        setState(() {
          selectedCategory = null; // Reset selected category
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error adding product: $e")),
        );
      }
    }
  }
  Future<String> _uploadToCloudinary(dynamic image) async {
    String cloudinaryUrl = 'https://api.cloudinary.com/v1_1/dpefi1rci/image/upload';
    String preset = 'pv8deepb'; // Your Cloudinary upload preset

final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl))
    ..fields['upload_preset'] = preset
    ..files.add(await http.MultipartFile.fromPath('file', image.path));

final response = await request.send();
if (response.statusCode == 200) {
    final responseData = await response.stream.toBytes();
    final responseString = String.fromCharCodes(responseData);
    final jasonMap = jsonDecode(responseString);
    return jasonMap['secure_url'];}
    else{
throw Exception('failed');
    }}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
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
            border: BorderDirectional(
              bottom: BorderSide(color: Colors.black, width: 1),
              top: BorderSide.none,
              start: BorderSide.none,
              end: BorderSide.none,
            ),
          ),
        ),
      ),
      drawer: sidebar(userName: widget.userName),
      body: Container(
        padding: EdgeInsets.all(20),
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
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Category Dropdown
              DropdownButtonFormField<String>(
                value: selectedCategory,
                hint: Text("Select Category"),
                decoration: InputDecoration(
                  label: const Text('Category Name'),
                  labelStyle:
                      const TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onChanged: (newValue) {
                  setState(() {
                    selectedCategory = newValue;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return "Please select a category";
                  }
                  return null;
                },
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
              ),

              SizedBox(height: 16),

              // Product Name Field
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  label: const Text('Product Name'),
                  labelStyle:
                      const TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a product name";
                  }
                  return null;
                },
              ),

              SizedBox(height: 16),

              // Product Price Field
              TextFormField(
                controller: priceController,
                decoration: InputDecoration(
                  label: const Text('Product price'),
                  labelStyle:
                      const TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a price";
                  }
                  if (double.tryParse(value) == null) {
                    return "Please enter a valid number";
                  }
                  return null;
                },
              ),

              SizedBox(height: 16),

              // Product Description Field
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  label: const Text('Description'),
                  labelStyle:
                      const TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a description";
                  }
                  return null;
                },
              ),

              SizedBox(height: 16),

              // Product Quantity Field
              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  label: const Text('Quantity'),
                  labelStyle:
                      const TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter quantity";
                  }
                  if (int.tryParse(value) == null) {
                    return "Please enter a valid number";
                  }
                  return null;
                },
              ),

              SizedBox(height: 16),

              // Product Image URL Field
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.transparent,
    side: BorderSide(color: Color.fromARGB(255, 74, 74, 74), width: 1),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(11),
    ),
    elevation: 0,
  ),
  onPressed: _pickImage, // Updated function call
  child: Text(
    'Pick Image',
    style: TextStyle(
      fontSize: 16,
      color: Color.fromARGB(255, 74, 74, 74),
      fontWeight: FontWeight.w900,
    ),
  ),
),

              SizedBox(height: 20),

              // Submit Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    side: BorderSide(
                        color: Color.fromARGB(255, 74, 74, 74), width: 1),
                    // padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    elevation: 0),
                onPressed: submitForm,
                child: Text(
                  "Submit",
                  style: TextStyle(
                    fontSize: 16,
                    color: Color.fromARGB(255, 74, 74, 74),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
