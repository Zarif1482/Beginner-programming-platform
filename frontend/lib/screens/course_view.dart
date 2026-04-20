import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CourseView extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final String courseIcon;
  final int initialLessonIndex;

  const CourseView({
    super.key,
    required this.courseId,
    required this.courseTitle,
    required this.courseIcon,
    this.initialLessonIndex = 0,
  });

  @override
  State<CourseView> createState() => _CourseViewState();
}

class _CourseViewState extends State<CourseView> {
  int currentLessonIndex = 0;
  bool _isLoading = false;

  final List<String> modules = [
    'Variables & types',
    'Control flow',
    'Functions',
    'Lists & dicts',
    'Object Oriented Programming',
  ];

  @override
  void initState() {
    super.initState();
    currentLessonIndex = widget.initialLessonIndex;
    if (currentLessonIndex >= modules.length) {
      currentLessonIndex = modules.length - 1;
    }
  }

  void _nextLesson() async {
    if (widget.courseId.isNotEmpty) {
      setState(() => _isLoading = true);
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token') ?? '';
      try {
        await http.put(
          Uri.parse('http://127.0.0.1:5000/api/student/progress/${widget.courseId}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } catch (e) {}
      if (!mounted) return;
      setState(() => _isLoading = false);
    }

    if (currentLessonIndex < modules.length - 1) {
      setState(() {
        currentLessonIndex++;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void _previousLesson() {
    if (currentLessonIndex > 0) {
      setState(() {
        currentLessonIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    int completePercent = (currentLessonIndex / modules.length * 100).round();
    if (currentLessonIndex == modules.length - 1 && currentLessonIndex > 0) {
      completePercent = 100;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        title: Row(
          children: [
            Text(widget.courseIcon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Text(
              widget.courseTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF047857)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Text(
              '$completePercent% complete',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar
          Container(
            width: 250,
            color: const Color(0xFF0F172A),
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              children: [
                const Text(
                  'COURSE MODULES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white54,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(modules.length, (index) {
                  return _buildSidebarItem(
                    '${index + 1}. ${modules[index]}',
                    isActive: currentLessonIndex == index,
                    isCompleted: index < currentLessonIndex,
                    isLocked: index > currentLessonIndex,
                  );
                }),
                const SizedBox(height: 24),
                const Divider(color: Colors.white10),
                const SizedBox(height: 12),
                _buildSidebarItem('💬 Q&A forum', isLocked: true),
                _buildSidebarItem('📝 Assignments', isLocked: true),
              ],
            ),
          ),
          const VerticalDivider(width: 1, color: Colors.white10),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40.0),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                    ),
                    child: Text(
                      'Lesson ${currentLessonIndex + 1}',
                      style: const TextStyle(
                        color: Color(0xFF60A5FA),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    modules[currentLessonIndex],
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'This is interactive module content designed to wow the user. Dive into the concepts below and practice the examples before marking this lesson as complete.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.code, color: Colors.white54, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'main.js',
                              style: TextStyle(
                                color: Colors.white54,
                                fontFamily: 'monospace',
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 12),
                        Text(
                          '// Example code for ${modules[currentLessonIndex]}\n\nfunction initialize() {\n   console.log("Welcome to ${modules[currentLessonIndex]}!");\n}\n\ninitialize();',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            color: Color(0xFF93C5FD),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),

                  Row(
                    children: [
                      if (currentLessonIndex > 0)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _previousLesson,
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            label: const Text('Previous', style: TextStyle(color: Colors.white)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              side: const BorderSide(color: Colors.white24),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      if (currentLessonIndex > 0) const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _nextLesson,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                            shadowColor: const Color(0xFF3B82F6).withOpacity(0.5),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      currentLessonIndex == modules.length - 1
                                          ? 'Complete Course 🎓'
                                          : 'Mark Complete & Continue',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (currentLessonIndex < modules.length - 1) ...[
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward, color: Colors.white),
                                    ],
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    String title, {
    bool isActive = false,
    bool isCompleted = false,
    bool isLocked = false,
  }) {
    Color textColor = Colors.white54;
    if (isActive) textColor = Colors.white;
    if (isCompleted) textColor = const Color(0xFF10B981);
    if (isLocked) textColor = Colors.white24;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF3B82F6).withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF3B82F6).withOpacity(0.3) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          if (isCompleted)
            const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 16)
          else if (isLocked)
            const Icon(Icons.lock, color: Colors.white24, size: 16)
          else if (isActive)
            const Icon(Icons.play_circle_fill, color: Color(0xFF60A5FA), size: 16)
          else
            const SizedBox(width: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
