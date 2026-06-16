import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:myfirstapp/firebase_options.dart';
import 'drawer.dart';

class MyCategory extends StatefulWidget {
  const MyCategory({super.key, required this.userName});
  final String userName;

  @override
  State<MyCategory> createState() => _MyCategoryState();
}

class _MyCategoryState extends State<MyCategory> {
  final db = FirebaseFirestore.instance;
  final TextEditingController _categoryController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Form key for validation
  String? documentIdToUpdate;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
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
          child: Form(
            key: _formKey, // Attach the form key here
            child: Column(
              children: [
                const SizedBox(height: 20),
                TextFormField(
                  controller: _categoryController,
                  decoration: InputDecoration(
                    label: const Text('Category Name'),
                    labelStyle: const TextStyle(color: Color.fromARGB(255, 74, 74, 74)),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 74, 74, 74), width: 1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color.fromARGB(255, 74, 74, 74), width: 2.0),
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Category name is required';
                    }
                    if (value.trim().length < 3) {
                      return 'Category name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    side: const BorderSide(color: Color.fromARGB(255, 74, 74, 74), width: 1),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      // Perform add or update action only if validation passes
                      try {
                        if (documentIdToUpdate == null) {
                          await db.collection('categories').add({
                            'categoryname': _categoryController.text.trim(),
                          });
                          setState(() {
                            _categoryController.clear();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Category added'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          await db.collection('categories').doc(documentIdToUpdate).update({
                            'categoryname': _categoryController.text.trim(),
                          });
                          documentIdToUpdate = null;
                        }
                      } catch (err) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $err')),
                        );
                      }
                    }
                  },
                  child: const Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color.fromARGB(255, 74, 74, 74),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  child: StreamBuilder(
                    stream: db.collection('categories').snapshots(),
                    builder: (BuildContext context, AsyncSnapshot snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      } else {
                        return ListView.builder(
                          itemCount: snapshot.data?.docs.length,
                          itemBuilder: (context, int index) {
                            DocumentSnapshot documentSnapshot = snapshot.data!.docs[index];
                            return ListTile(
                              title: Text(documentSnapshot['categoryname'] ?? 'No Name'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      _categoryController.text = documentSnapshot['categoryname'];
                                      documentIdToUpdate = documentSnapshot.id;
                                    },
                                    icon: const Icon(Icons.edit),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      try {
                                        await db.collection('categories').doc(documentSnapshot.id).delete();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Category deleted'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text("Error: $e")),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.delete),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }
                    },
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
