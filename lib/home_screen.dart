import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFFF514E), // Set the background color
        child: Center(
          // Center the Column horizontally
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            // crossAxisAlignment: CrossAxisAlignment
            //     .center, // Align items in the center horizontally

            children: <Widget>[
              const SizedBox(height: 30),
              SizedBox(
                width: MediaQuery.of(context).size.width *
                    0.6, // 60% of the screen width for the text
                child: const Text(
                  "WELCOME TO\nJAMATO SCAN",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: MediaQuery.of(context).size.width *
                    0.5, // 30% of the screen width for the logo
                child: Image.asset('assets/jomato_logo.png'),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: MediaQuery.of(context).size.width *
                    0.6, // 60% of the screen width for the text
                child: const Text(
                  "A powerful mobile app utilized\nby image processing to classify\nJomato images",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: MediaQuery.of(context).size.width *
                    0.6, // 60% of the screen width for the button
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/dashboard');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // Corrected to Colors.white
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'GET STARTED',
                    style: TextStyle(
                      color: Color(0xFFFF514E), // Corrected color value
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: MediaQuery.of(context).size.width *
                    0.6, // 60% of the screen width for the button
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/about');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // Corrected to Colors.white
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'ABOUT',
                    style: TextStyle(
                      color: Color(0xFFFF514E), // Corrected color value
                    ),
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
