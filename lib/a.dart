// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';


// void main (){
//   runApp(MyWidget());
// }
// class MyWidget extends StatefulWidget {
//   const MyWidget({super.key});

//   @override
//   State<MyWidget> createState() => _MyWidgetState();
// }

// class _MyWidgetState extends State<MyWidget> {
//   @override
//   Widget build(BuildContext context) {
//     return   MaterialApp(
//    title: "lect2",
//       home: Scaffold(
//         appBar: AppBar(title: Text("2nd task")),

//         //text button//
//         // body: TextButton(
//         //   child: Text("Click on me"),
//         //   onPressed: () {
//         //     print("button value");
//         //   },

//         //   onLongPress: () {
//         //     print("on long press");
//         //   },

//         // ),

//         // //Elevated button//
//         body: ElevatedButton(
//           child: Text("Click on me"),
//           onPressed: () {
//            Fluttertoast.showToast(
//         msg: "This is Center Short Toast",
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: ToastGravity.CENTER,
//         timeInSecForIosWeb: 1,
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//         fontSize: 16.0
//     );
//             //showAlert();//
//           },
//           style: ElevatedButton.styleFrom(
//               shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10.0),
//           )),
//         ),

// //Outline button//
// //Raised Button//
// //Flat Button//
//         // body: OutlinedButton(
//         //   child: Text("Click on me"),
//         //   onPressed: () {
//         //     print("button value");
//         //   },
//         // ),

// //ICONS//

// //  body: Center(
// //           child: FaIcon(
// //             FontAwesomeIcons.star,
// //             size: 50.0,
// //             color: Colors.orange,
// //           ),
// //         ),
//         // body: Center(
//         //   child: Icon(
//         //     Icons.star,
//         //     size: 50.0, // You can adjust the size of the icon
//         //     color: Colors.blue, // You can set the color of the icon
//         //   ),
//         // ),

//         // body: Center(
//         //   child: IconButton(
//         //     icon: Icon(
//         //       Icons.directions_transit,
//         //     ),
//         //     iconSize: 50,
//         //     color: Colors.green,
//         //     splashColor: Colors.purple,
//         //     onPressed: () {
//         //       // Add your onPressed functionality here
//         //     },
//         //   ),
//         // ),
//       ),
//     );
//   }
// }

// void abc() {
//   Fluttertoast.showToast(
//     msg: "correct welcome admin",
//     toastLength: Toast.LENGTH_LONG, // You can also use Toast.LENGTH_LONG
//     gravity: ToastGravity.CENTER_RIGHT, // Position of the toast
//     timeInSecForIosWeb: 3, // Duration to show the toast (in seconds)
//     backgroundColor: Colors.black, // Background color of the toast
//     textColor: Colors.white, // Text color of the toast
//     fontSize: 16.0, // Font size of the toast text
//   );
// }