import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'About Jamato',
          style: TextStyle(color: Colors.white), // White text color
        ),
        backgroundColor: Colors.redAccent,
        iconTheme:
            const IconThemeData(color: Colors.white), // White back button icon
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Title
            const Text(
              '🍅 Tomato Sauce Classification',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),

            // Description
            const Text(
              'This application uses a machine learning model to classify tomato sauce into four cooking stages:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),

            // Classification Categories
            const ListTile(
              leading: Icon(Icons.circle, color: Colors.red),
              title: Text('Not Cooked', style: TextStyle(fontSize: 18)),
              subtitle: Text('Raw tomato sauce with no cooking.'),
            ),
            const ListTile(
              leading: Icon(Icons.circle, color: Colors.orange),
              title: Text('Slightly Cooked', style: TextStyle(fontSize: 18)),
              subtitle: Text('Tomato sauce with mild heating.'),
            ),
            const ListTile(
              leading: Icon(Icons.circle, color: Colors.amber),
              title: Text('Medium Cooked', style: TextStyle(fontSize: 18)),
              subtitle: Text('Partially cooked tomato sauce.'),
            ),
            const ListTile(
              leading: Icon(Icons.circle, color: Colors.green),
              title: Text('Fully Cooked', style: TextStyle(fontSize: 18)),
              subtitle: Text('Completely cooked tomato sauce.'),
            ),

            const SizedBox(height: 20),

            // Model Info Section
            const Text(
              '🔍 Model Information',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'The model is trained using convolutional neural networks (CNN) to classify the cooking stages accurately based on image data.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // Footer
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to Home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
