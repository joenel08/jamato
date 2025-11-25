import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pytorch_lite/pytorch_lite.dart';
import 'package:image/image.dart' as img;

class PreviewPage extends StatefulWidget {
  final File imageFile;
  const PreviewPage({super.key, required this.imageFile});

  @override
  _PreviewPageState createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  late ClassificationModel classificationModel;
  bool isModelLoaded = false;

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

      // print("Model loaded successfully.");
    } catch (e) {
      // print("Error loading model: $e");
    }
  }

  /// ✅ Preprocess image
  Future<Uint8List> preprocessImage(File imageFile, int inputSize) async {
    final rawImage = img.decodeImage(imageFile.readAsBytesSync())!;

    // Resize the image
    final resizedImage = img.copyResize(rawImage, width: 244, height: 244);

    // Encode image to Uint8List
    return Uint8List.fromList(img.encodeJpg(resizedImage));
  }

  /// ✅ Apply Softmax
  List<double> softmax(List<double> logits) {
    final expValues = logits.map((x) => exp(x)).toList();
    final sumExp = expValues.reduce((a, b) => a + b);
    return expValues.map((x) => x / sumExp).toList();
  }

  /// ✅ Classify Image
  Future<String> classifyImage(File imageFile) async {
    if (!isModelLoaded) return 'Model not loaded';

    try {
      Uint8List imageBytes = await preprocessImage(imageFile, 244);
      List<double>? logits =
          await classificationModel.getImagePredictionList(imageBytes);

      if (logits.isEmpty) {
        return "No prediction found";
      }

      List<double> probabilities = softmax(logits);
      double maxConfidence = probabilities.reduce(max);
      int predictedIndex = probabilities.indexOf(maxConfidence);

      // print('Probabilities: $probabilities');
      // print('Max Confidence: $maxConfidence');

      // Confidence threshold
      const double confidenceThreshold = 0.60;
      if (maxConfidence < confidenceThreshold) {
        // return "Invalid Image (Confidence: ${maxConfidence.toStringAsFixed(2)})";
        return "Invalid Image. Make sure you upload or capture right image with right definition.";
      }

      // return '${labels[predictedIndex]} (Confidence: ${maxConfidence.toStringAsFixed(2)})';
      return labels[predictedIndex];
    } catch (e) {
      print('Error during inference: $e');
      return "Error during inference";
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
        color: const Color(0xFFFF514E),
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image Preview
              Container(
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
              ),
              const SizedBox(height: 20),

              // Classify Button
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: ElevatedButton(
                  onPressed: isModelLoaded
                      ? () async {
                          final stage = await classifyImage(widget.imageFile);
// Define the text color based on the stage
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
                              textColor = Colors.black; // Fallback color
                          }
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              content: Column(
                                mainAxisSize: MainAxisSize
                                    .min, // Prevents unnecessary space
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
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text(
                    isModelLoaded ? 'CLASSIFY' : 'LOADING...',
                    style: TextStyle(
                      color: isModelLoaded
                          ? const Color(0xFFFF514E)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Retake Button
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'RETAKE',
                    style: TextStyle(
                      color: Color(0xFFFF514E),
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
