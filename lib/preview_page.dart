// preview.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pytorch_lite/pytorch_lite.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class PreviewPage extends StatefulWidget {
  final File imageFile;
  final ImageSource imageSource;

  const PreviewPage({
    super.key,
    required this.imageFile,
    required this.imageSource,
  });

  @override
  _PreviewPageState createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  late ClassificationModel classificationModel;
  bool isModelLoaded = false;
  bool _isProcessing = false; // Add processing state

  List<String> labels = [
    "NOT COOKED",
    "SLIGHTLY COOKED",
    "MEDIUM COOKED",
    "FULLY COOKED"
  ];

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  /// ✅ Load PyTorch Lite Model
  Future<void> _loadModel() async {
    try {
      classificationModel = await PytorchLite.loadClassificationModel(
        "assets/cpu-resnet50_traced_jamota.pt",
        244,
        244,
        4,
        labelPath: "assets/labels.txt",
      );

      setState(() {
        isModelLoaded = true;
      });
    } catch (e) {
      print("Error loading model: $e");
    }
  }

  /// ✅ Crop image by removing 7-8px from all sides
  img.Image _cropImage(img.Image originalImage) {
    const int cropPixels = 8; // Crop 8 pixels from all sides

    // Check if image is large enough to crop
    if (originalImage.width <= 2 * cropPixels ||
        originalImage.height <= 2 * cropPixels) {
      print("Image too small for cropping, using original");
      return originalImage;
    }

    // Calculate crop dimensions
    final x = cropPixels;
    final y = cropPixels;
    final width = originalImage.width - 2 * cropPixels;
    final height = originalImage.height - 2 * cropPixels;

    // Perform the crop
    final croppedImage = img.copyCrop(
      originalImage,
      x: x,
      y: y,
      width: width,
      height: height,
    );

    print("Cropped image from ${originalImage.width}x${originalImage.height} "
        "to ${croppedImage.width}x${croppedImage.height}");

    return croppedImage;
  }

  /// ✅ Preprocess image with cropping
  Future<Uint8List> preprocessImage(File imageFile, int inputSize) async {
    try {
      // Decode original image
      final originalImage = img.decodeImage(imageFile.readAsBytesSync())!;

      // Crop image to remove background edges
      final croppedImage = _cropImage(originalImage);

      // Resize to model input size
      final resizedImage = img.copyResize(croppedImage,
          width: inputSize,
          height: inputSize,
          interpolation: img.Interpolation.cubic // Better quality interpolation
          );

      return Uint8List.fromList(img.encodeJpg(resizedImage));
    } catch (e) {
      print("Error in preprocessing: $e");
      // Fallback to original preprocessing if cropping fails
      final rawImage = img.decodeImage(imageFile.readAsBytesSync())!;
      final resizedImage =
          img.copyResize(rawImage, width: inputSize, height: inputSize);
      return Uint8List.fromList(img.encodeJpg(resizedImage));
    }
  }

  /// ✅ Apply Softmax
  List<double> softmax(List<double> logits) {
    final expValues = logits.map((x) => exp(x)).toList();
    final sumExp = expValues.reduce((a, b) => a + b);
    return expValues.map((x) => x / sumExp).toList();
  }

  /// ✅ Classify Image with cropping
  Future<String> classifyImage(File imageFile) async {
    if (!isModelLoaded) return 'Model not loaded';

    setState(() {
      _isProcessing = true;
    });

    try {
      // Preprocess with cropping
      Uint8List imageBytes = await preprocessImage(imageFile, 244);

      // Get predictions
      List<double>? logits =
          await classificationModel.getImagePredictionList(imageBytes);

      if (logits.isEmpty) {
        return "No prediction found";
      }

      // Apply softmax to get probabilities
      List<double> probabilities = softmax(logits);
      double maxConfidence = probabilities.reduce(max);
      int predictedIndex = probabilities.indexOf(maxConfidence);

      const double confidenceThreshold = 0.60;
      if (maxConfidence < confidenceThreshold) {
        return "Invalid Image. Make sure you upload or capture right image with right definition.";
      }

      return labels[predictedIndex];
    } catch (e) {
      print('Error during inference: $e');
      return "Error during inference";
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  /// ✅ Method to show cropped preview (optional)
  Widget _buildCroppedPreview() {
    return FutureBuilder<img.Image>(
      future: _getCroppedImage(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            constraints: const BoxConstraints(maxWidth: 244),
            height: 244,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey[200],
            ),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        } else if (snapshot.hasError) {
          return Container(
            constraints: const BoxConstraints(maxWidth: 244),
            height: 244,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                widget.imageFile,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          );
        } else if (snapshot.hasData) {
          return Container(
            constraints: const BoxConstraints(maxWidth: 244),
            height: 244,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(
                Uint8List.fromList(img.encodeJpg(snapshot.data!)),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          );
        }
        return Container();
      },
    );
  }

  Future<img.Image> _getCroppedImage() async {
    final originalImage = img.decodeImage(widget.imageFile.readAsBytesSync())!;
    return _cropImage(originalImage);
  }

  // Method to retake image
  Future<void> _retakeImage(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? newImage = await picker.pickImage(source: widget.imageSource);

    if (newImage != null && context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewPage(
            imageFile: File(newImage.path),
            imageSource: widget.imageSource,
          ),
        ),
      );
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: const Text(
          "Preview Image",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        width: double.infinity,
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Show cropping info
              // const Padding(
              //   padding: EdgeInsets.only(bottom: 10.0),
              //   child: Text(
              //     "Image will be cropped (8px from edges) before classification",
              //     style: TextStyle(
              //       color: Color(0xFFFF514E),
              //       fontSize: 14,
              //       fontWeight: FontWeight.w500,
              //     ),
              //     textAlign: TextAlign.center,
              //   ),
              // ),

              // Image Preview (show original)
              Container(
                constraints: const BoxConstraints(maxWidth: 244),
                height: 244,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFFF514E), width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    widget.imageFile,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // Cropped preview (optional - uncomment to show)
              /*
              const SizedBox(height: 10),
              const Text(
                "Cropped Preview:",
                style: TextStyle(
                  color: Color(0xFFFF514E),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              _buildCroppedPreview(),
              */

              const SizedBox(height: 20),

              // Classify Button
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: ElevatedButton(
                  onPressed: isModelLoaded && !_isProcessing
                      ? () async {
                          final stage = await classifyImage(widget.imageFile);
                          Color textColor;
                          switch (stage) {
                            case 'NOT COOKED':
                              textColor = Colors.red;
                              break;
                            case 'MEDIUM COOKED':
                              textColor = Colors.orange;
                              break;
                            case 'SLIGHTLY COOKED':
                              textColor = Colors.amber;
                              break;
                            case 'FULLY COOKED':
                              textColor = Colors.green;
                              break;
                            default:
                              textColor = Colors.black;
                          }
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    '🍅',
                                    style: TextStyle(fontSize: 40),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    stage,
                                    style: TextStyle(
                                      fontSize: 27,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isProcessing ? Colors.grey : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                      side: const BorderSide(color: Color(0xFFFF514E)),
                    ),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFFF514E)),
                          ),
                        )
                      : Text(
                          isModelLoaded ? 'CLASSIFY' : 'LOADING MODEL...',
                          style: TextStyle(
                            color: isModelLoaded
                                ? const Color(0xFFFF514E)
                                : Colors.grey,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),

              // Retake Button
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : () => _retakeImage(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isProcessing ? Colors.grey : const Color(0xFFFF514E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'RETAKE',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              // Menu Button
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: ElevatedButton(
                  onPressed:
                      _isProcessing ? null : () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isProcessing ? Colors.grey : const Color(0xFFFF514E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'MENU',
                    style: TextStyle(color: Colors.white),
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
