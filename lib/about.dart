import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'About Jamato',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFFF514E),
        iconTheme: const IconThemeData(color: Colors.white),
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
                color: Color(0xFFFF514E),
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
                color: Color(0xFFFF514E),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'The model is trained using convolutional neural networks (CNN) to classify the cooking stages accurately based on image data.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            // Developers Section
            const Text(
              '👨‍💻 Developers',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF514E),
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _buildDeveloper('Joana Soriano', 'Researcher'),
                  const Divider(),
                  _buildDeveloper('Melony Barias', 'Researcher'),
                  const Divider(),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Version Info
            Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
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
                  backgroundColor: const Color(0xFFFF514E),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeveloper(String name, String role) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFFF514E).withOpacity(0.2),
            child: const Icon(
              Icons.person,
              color: Color(0xFFFF514E),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  role,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
