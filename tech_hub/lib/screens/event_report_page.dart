// lib/screens/event_report_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'profile_page.dart';

class EventReportPage extends StatefulWidget {
  const EventReportPage({super.key});

  @override
  State<EventReportPage> createState() => _EventReportPageState();
}

class _EventReportPageState extends State<EventReportPage> {
  final _eventName = TextEditingController();
  final _startDate = TextEditingController();
  final _startTime = TextEditingController();
  final _endDate = TextEditingController();
  final _endTime = TextEditingController();
  final _winnerName = TextEditingController();
  final _winnerRoll = TextEditingController();
  final _runnerName = TextEditingController();
  final _runnerRoll = TextEditingController();
  final _participants = TextEditingController();

  final List<TextEditingController> _conductedByList = [
    TextEditingController(),
  ];

  bool _loading = false;
  File? _capturedImage;

  // Capture image using camera
  Future<void> _captureImage() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );
      
      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
        });
        _snack("Photo captured successfully!", Colors.green);
      }
    } catch (e) {
      print("Error capturing image: $e");
      _snack("Failed to capture image", Colors.red);
    }
  }

  // Alternative: Pick from gallery
  Future<void> _pickImageFromGallery() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
        });
        _snack("Image selected from gallery", Colors.green);
      }
    } catch (e) {
      print("Error picking image: $e");
      _snack("Failed to pick image", Colors.red);
    }
  }

  // Show image source options
  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text("Take Photo"),
              onTap: () {
                Navigator.pop(context);
                _captureImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            if (_capturedImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Remove Photo"),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _capturedImage = null;
                  });
                  _snack("Photo removed", Colors.orange);
                },
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- DATE PICKER ----------------
  Future<void> _pickDate(TextEditingController c) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      c.text =
          "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
    }
  }

  // ---------------- TIME PICKER ----------------
  Future<void> _pickTime(TextEditingController c) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (t != null) {
      c.text =
          "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";
    }
  }

  // ---------------- SUBMIT ----------------
  Future<void> _submit() async {
    if (_eventName.text.isEmpty) {
      _snack("Enter event name", Colors.red);
      return;
    }

    if (_capturedImage == null) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("No Photo Captured"),
          content: const Text("You haven't captured a photo. Submit without photo?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Submit Anyway"),
            ),
          ],
        ),
      );
      
      if (proceed != true) return;
    }

    setState(() => _loading = true);
    
    // Here you would upload the image to Firebase/storage
    if (_capturedImage != null) {
      // TODO: Upload image to Firebase Storage
      print("Image path: ${_capturedImage!.path}");
    }
    
    // TODO: Save other form data to Firebase Firestore
    
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loading = false);

    _snack("Report successfully submitted ✅", Colors.green);

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ProfilePage()),
      (route) => false,
    );
  }

  void _snack(String m, Color c) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m), backgroundColor: c));
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Event Report",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _section(
              title: "Event Name",
              child: Column(
                children: [
                  _field(_eventName, "Event Name"),
                  const SizedBox(height: 16),

                  // 🔹 CONDUCTED BY
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Conducted By",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Column(
                    children: [
                      ...List.generate(_conductedByList.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _conductedByList[index],
                                  decoration: InputDecoration(
                                    hintText: "Faculty / Organizer Name",
                                    filled: true,
                                    fillColor: Colors.grey[100],
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              if (_conductedByList.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.remove_circle,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _conductedByList.removeAt(index);
                                    });
                                  },
                                ),
                            ],
                          ),
                        );
                      }),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _conductedByList
                                  .add(TextEditingController());
                            });
                          },
                          icon: const Icon(Icons.add),
                          label: const Text("Add"),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(children: [
                    Expanded(
                      child: _dateField("Start Date", _startDate,
                          () => _pickDate(_startDate)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _timeField("Start Time", _startTime,
                          () => _pickTime(_startTime)),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: _dateField(
                          "End Date", _endDate, () => _pickDate(_endDate)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _timeField(
                          "End Time", _endTime, () => _pickTime(_endTime)),
                    ),
                  ]),
                ],
              ),
            ),

            _section(
              title: "Winners",
              child: Column(
                children: [
                  _field(_winnerName, "Winner Name"),
                  const SizedBox(height: 10),
                  _field(_winnerRoll, "Winner Roll No",
                      type: TextInputType.number),
                  const SizedBox(height: 16),
                  _field(_runnerName, "Runner Name"),
                  const SizedBox(height: 10),
                  _field(_runnerRoll, "Runner Roll No",
                      type: TextInputType.number),
                ],
              ),
            ),

            _section(
              title: "Event Proof",
              child: GestureDetector(
                onTap: _showImageSourceOptions,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _capturedImage != null ? Colors.green[50] : Colors.blue[50],
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _capturedImage != null ? Colors.green : Colors.blue,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_capturedImage != null)
                        Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                _capturedImage!,
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Photo Captured ✓",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Tap to change photo",
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            const Icon(Icons.camera_alt, size: 50, color: Colors.blue),
                            const SizedBox(height: 10),
                            const Text(
                              "Tap to Capture Photo",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Take a photo as proof of event",
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),

            _section(
              title: "Total No of Student Count",
              child: _field(_participants, "Total Participants",
                  type: TextInputType.number),
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Submit Event Report",
                        style: TextStyle(
                            fontSize: 16, 
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ---------------- HELPERS ----------------

  Widget _section({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }

  Widget _field(TextEditingController c, String hint,
      {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: c,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dateField(String label, TextEditingController c, VoidCallback tap) {
    return _iconField(label, c, Icons.calendar_today, tap);
  }

  Widget _timeField(String label, TextEditingController c, VoidCallback tap) {
    return _iconField(label, c, Icons.access_time, tap);
  }

  Widget _iconField(
      String label, TextEditingController c, IconData icon, VoidCallback tap) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(height: 6),
      TextField(
        controller: c,
        readOnly: true,
        onTap: tap,
        decoration: InputDecoration(
          suffixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    ]);
  }
}