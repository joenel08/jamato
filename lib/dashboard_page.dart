// dashboard.dart
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'preview_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ImagePicker _picker = ImagePicker();
  ImageSource? _lastImageSource; // Track the last used image source

  Future<void> _pickImage(ImageSource source) async {
    _lastImageSource = source; // Store the source
    final XFile? image = await _picker.pickImage(source: source);

    if (image != null) {
      // Navigate to the preview page with the captured image and source
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewPage(
            imageFile: File(image.path),
            imageSource: source, // Pass the source to preview page
          ),
        ),
      );
    }
  }

  // Method to retake image using the last source
  Future<void> _retakeImage() async {
    if (_lastImageSource != null) {
      await _pickImage(_lastImageSource!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF514E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        centerTitle: true,
        title: const Text(
          "Upload Image",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(5.0),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  child: GestureDetector(
                    onTap: () => _pickImage(ImageSource.gallery),
                    child: const DottedBorderButton(
                      icon: Icons.image,
                      label: "Upload Image",
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  child: GestureDetector(
                    onTap: () => _pickImage(ImageSource.camera),
                    child: const DottedBorderButton(
                      icon: Icons.camera_alt,
                      label: "Capture Image",
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ... rest of dashboard.dart remains the same
class DottedBorderButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const DottedBorderButton({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min, // Use minimal size
      children: [
        DottedBorder(
          color: const Color(0xFFFF514E), // Border color
          strokeWidth: 3.0, // Border stroke width
          dashPattern: const [12, 10], // Pattern for dashed line
          borderType: BorderType.RRect, // Use rounded rectangle border
          radius: const Radius.circular(20.0), // Border radius
          child: Container(
            padding: const EdgeInsets.all(10.0), // Padding around the icon
            decoration: BoxDecoration(
              color: Colors.transparent, // Transparent background
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Center(
              child: Icon(
                icon,
                color: const Color(0xFFFF514E), // Icon color
                size: 180.0, // Increase icon size
              ),
            ),
          ),
        ),
        const SizedBox(height: 10), // Space between icon and label
        Text(
          label,
          style: const TextStyle(
            color: const Color(0xFFFF514E),
            fontSize: 16.0, // Adjust font size
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center, // Center the text horizontally
        ),
      ],
    );
  }
}
