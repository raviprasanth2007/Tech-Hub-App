import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class HubDetailPage extends StatefulWidget {
  final String hubName;
  const HubDetailPage({super.key, required this.hubName});

  @override
  State<HubDetailPage> createState() => _HubDetailPageState();
}

class _HubDetailPageState extends State<HubDetailPage>
    with SingleTickerProviderStateMixin {
  bool loading = true;
  List<Map<String, dynamic>> students = [];
  List<QueryDocumentSnapshot> hubSchedules = [];
  String selectedType = "Daily";
  final TextEditingController descCtrl = TextEditingController();

  // Animation controller
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOutBack),
      ),
    );

    _waveAnimation = Tween<double>(begin: 0, end: 2 * pi).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Load data and start animation
    _loadData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  // ================= LOAD DATA =================
  Future<void> _loadData() async {
    setState(() => loading = true);
    
    try {
      // Load students
      final studentsSnap = await FirebaseFirestore.instance
          .collection("students")
          .where("hub", isEqualTo: widget.hubName)
          .get();

      students = studentsSnap.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // Store document ID
        return data;
      }).toList();

      // Load schedules
      await _loadHubSchedules();

      setState(() => loading = false);
      
      // Start animations after data is loaded
      _animationController.forward();
    } catch (e) {
      setState(() => loading = false);
      debugPrint("Error loading data: $e");
    }
  }

  // ================= LOAD SCHEDULES =================
  Future<void> _loadHubSchedules() async {
    try {
      // FIXED: Using correct collection path (leader_schedules)
      final snap = await FirebaseFirestore.instance
          .collection("leader_schedules")
          .where("hub", isEqualTo: widget.hubName)
          .where("type", isEqualTo: selectedType)
          .get();

      setState(() {
        hubSchedules = snap.docs;
      });
    } catch (e) {
      debugPrint("Error loading schedules: $e");
      // Fallback to original collection path
      try {
        final snap = await FirebaseFirestore.instance
            .collection("hubs")
            .doc(widget.hubName)
            .collection("schedules")
            .where("type", isEqualTo: selectedType)
            .get();

        setState(() {
          hubSchedules = snap.docs;
        });
      } catch (e2) {
        debugPrint("Error with fallback: $e2");
        setState(() {
          hubSchedules = [];
        });
      }
    }
  }

  // ================= SAVE SCHEDULE =================
  Future<void> _saveSchedule() async {
    if (descCtrl.text.trim().isEmpty) {
      _showSnackBar("Description required", Colors.orange);
      return;
    }

    try {
      // FIXED: Save to correct collection
      await FirebaseFirestore.instance.collection("leader_schedules").add({
        "description": descCtrl.text.trim(),
        "type": selectedType,
        "hub": widget.hubName, // Add hub name
        "createdAt": FieldValue.serverTimestamp(),
        "status": "pending", // Default status
      });

      descCtrl.clear();
      
      // Reload schedules after saving
      await _loadHubSchedules();
      
      // Success animation
      _showSuccessAnimation("Schedule saved successfully!");
    } catch (e) {
      // Fallback to original collection
      try {
        await FirebaseFirestore.instance
            .collection("hubs")
            .doc(widget.hubName)
            .collection("schedules")
            .add({
          "description": descCtrl.text.trim(),
          "type": selectedType,
          "createdAt": FieldValue.serverTimestamp(),
        });

        descCtrl.clear();
        _showSuccessAnimation("Schedule saved successfully!");
      } catch (e2) {
        _showSnackBar("Error saving schedule: $e2", Colors.red);
      }
    }
  }

  // ================= DELETE SCHEDULE =================
  Future<void> _deleteSchedule(QueryDocumentSnapshot doc) async {
    try {
      // Try to delete from leader_schedules first
      await FirebaseFirestore.instance
          .collection("leader_schedules")
          .doc(doc.id)
          .delete();
    } catch (e) {
      // Fallback to original path
      await FirebaseFirestore.instance
          .collection("hubs")
          .doc(widget.hubName)
          .collection("schedules")
          .doc(doc.id)
          .delete();
    }

    await _loadHubSchedules();
    _showSuccessAnimation("Schedule deleted!");
  }

  // ================= UPDATE SCHEDULE =================
  Future<void> _updateSchedule(QueryDocumentSnapshot doc, String newDescription) async {
    try {
      // Try to update in leader_schedules
      await FirebaseFirestore.instance
          .collection("leader_schedules")
          .doc(doc.id)
          .update({"description": newDescription});
    } catch (e) {
      // Fallback to original path
      await FirebaseFirestore.instance
          .collection("hubs")
          .doc(widget.hubName)
          .collection("schedules")
          .doc(doc.id)
          .update({"description": newDescription});
    }

    await _loadHubSchedules();
    _showSuccessAnimation("Schedule updated!");
  }

  // ================= ANIMATED COMPONENTS =================

  Widget _buildAnimatedCard(Widget child, {int delay = 0}) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value * (1 - delay / 100.0)),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildPulsingIcon(IconData icon, Color color) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1 + 0.1 * sin(_waveAnimation.value),
          child: child,
        );
      },
      child: Icon(icon, color: color),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            snap: false,
            stretch: true,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              centerTitle: true,
              title: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, -20 * (1 - _fadeAnimation.value)),
                    child: Opacity(
                      opacity: _fadeAnimation.value,
                      child: child,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.hubName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4361EE),
                      const Color(0xFF3A56D4),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 4,
          ),

          // Main Content
          loading
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildPulsingIcon(Icons.group, const Color(0xFF4361EE)),
                        const SizedBox(height: 20),
                        const Text(
                          "Loading Hub Details...",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Students Section
                      _buildAnimatedCard(
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF1F5F9),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4361EE)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: _buildPulsingIcon(
                                    Icons.group, const Color(0xFF4361EE)),
                              ),
                              const SizedBox(width: 16),
                              const Expanded(
                                child: Text(
                                  "Hub Students",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4361EE)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF4361EE)
                                        .withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  "${students.length}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4361EE),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Students List
                      if (students.isEmpty)
                        _buildAnimatedCard(
                          Container(
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFF1F5F9),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildPulsingIcon(
                                    Icons.people_outline, const Color(0xFF94A3B8)),
                                const SizedBox(height: 16),
                                const Text(
                                  "No students in this hub",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...students.asMap().entries.map((entry) {
                          final index = entry.key;
                          final student = entry.value;
                          return AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(
                                    0, 30 * (1 - _fadeAnimation.value * (index + 1) / students.length)),
                                child: Opacity(
                                  opacity: _fadeAnimation.value *
                                      ((index + 1) / students.length),
                                  child: child,
                                ),
                              );
                            },
                            child: _buildStudentCard(student, index),
                          );
                        }).toList(),

                      const SizedBox(height: 30),

                      // Schedule Section
                      _buildAnimatedCard(
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF1F5F9),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B5CF6)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: _buildPulsingIcon(
                                    Icons.schedule, const Color(0xFF8B5CF6)),
                              ),
                              const SizedBox(width: 16),
                              const Expanded(
                                child: Text(
                                  "Create Schedule",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Type Selector
                      _buildAnimatedCard(
                        Row(
                          children: [
                            _buildTypeChip("Daily"),
                            const SizedBox(width: 12),
                            _buildTypeChip("Weekly"),
                            const Spacer(),
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF97316),
                                    Color(0xFFEF4444),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF97316)
                                        .withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: _openEditSheet,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        _buildPulsingIcon(
                                            Icons.edit, Colors.white),
                                        const SizedBox(width: 8),
                                        const Text(
                                          "Edit Schedule",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Description Input
                      _buildAnimatedCard(
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFF1F5F9),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: descCtrl,
                            maxLines: 3,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF1E293B),
                            ),
                            decoration: InputDecoration(
                              hintText: "Enter schedule description...",
                              hintStyle:
                                  const TextStyle(color: Color(0xFF94A3B8)),
                              prefixIcon: _buildPulsingIcon(
                                  Icons.description, const Color(0xFF4361EE)),
                              border: InputBorder.none,
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              contentPadding: const EdgeInsets.all(20),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Save Button
                      _buildAnimatedCard(
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF2ECC71),
                                Color(0xFF27AE60),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2ECC71).withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: _saveSchedule,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 18, horizontal: 20),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _buildPulsingIcon(Icons.save, Colors.white),
                                    const SizedBox(width: 12),
                                    const Text(
                                      "Save Schedule",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                    ]),
                  ),
                ),
        ],
      ),
    );
  }

  // ================= COMPONENTS =================

  Widget _buildStudentCard(Map<String, dynamic> student, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        elevation: 0,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF4361EE).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: _buildPulsingIcon(
                      Icons.person, const Color(0xFF4361EE)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student['name'] ?? 'No Name',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      student['email'] ?? 'No Email',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${student['department'] ?? ''} • ${student['ph_number'] ?? ''}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChip(String text) {
    final bool active = selectedType == text;

    return GestureDetector(
      onTap: () {
        setState(() => selectedType = text);
        _loadHubSchedules(); // Reload schedules for selected type
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [
                    Color(0xFF4361EE),
                    Color(0xFF3A56D4),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : LinearGradient(
                  colors: [
                    const Color(0xFFF8FAFC),
                    const Color(0xFFF1F5F9),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? Colors.transparent : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF4361EE).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              text == "Daily" ? Icons.today : Icons.date_range,
              color: active ? Colors.white : const Color(0xFF64748B),
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xFF475569),
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              color == Colors.red ? Icons.error : Icons.warning,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 10,
        showCloseIcon: true,
      ),
    );
  }

  void _showSuccessAnimation(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green[50],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: Colors.green.withOpacity(0.2)),
        ),
        elevation: 10,
        showCloseIcon: true,
      ),
    );
  }

  void _openEditSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 100 * (1 - _fadeAnimation.value)),
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: child,
              ),
            );
          },
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(25),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF8B5CF6),
                        Color(0xFF7C3AED),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Edit $selectedType Schedule",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: _buildPulsingIcon(Icons.close, Colors.white),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                const Divider(),

                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: hubSchedules.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildPulsingIcon(
                                    Icons.schedule, const Color(0xFF94A3B8)),
                                const SizedBox(height: 16),
                                const Text(
                                  "No schedules found",
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: hubSchedules.length,
                            itemBuilder: (context, index) {
                              final doc = hubSchedules[index];
                              final data = doc.data() as Map<String, dynamic>;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Material(
                                  elevation: 0,
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: const Color(0xFFF1F5F9),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF4361EE)
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: _buildPulsingIcon(
                                                Icons.schedule,
                                                const Color(0xFF4361EE)),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                data['description'] ??
                                                    'No description',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF1E293B),
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                data['type'] ?? '',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // Edit Button
                                        IconButton(
                                          icon: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF9A826)
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: _buildPulsingIcon(
                                                Icons.edit,
                                                const Color(0xFFF9A826)),
                                          ),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _openEditDialog(doc);
                                          },
                                        ),
                                        // Delete Button
                                        IconButton(
                                          icon: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEF4444)
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: _buildPulsingIcon(
                                                Icons.delete,
                                                const Color(0xFFEF4444)),
                                          ),
                                          onPressed: () => _deleteSchedule(doc),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openEditDialog(QueryDocumentSnapshot doc) {
    final TextEditingController editCtrl =
        TextEditingController(text: doc['description'] ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            _buildPulsingIcon(Icons.edit, const Color(0xFF4361EE)),
            const SizedBox(width: 10),
            const Text(
              "Edit Schedule",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        content: TextField(
          controller: editCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "Update description",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF4361EE),
                width: 2,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (editCtrl.text.trim().isEmpty) {
                _showSnackBar("Description cannot be empty", Colors.orange);
                return;
              }

              await _updateSchedule(doc, editCtrl.text.trim());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4361EE),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Save Changes"),
          ),
        ],
      ),
    );
  }
}