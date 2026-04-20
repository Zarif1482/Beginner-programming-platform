import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'course_view.dart';
import 'login_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  List<dynamic> courses = [];
  Map<String, dynamic>? studentData;
  bool isLoading = true;

  final String apiUrl = 'http://127.0.0.1:5000/api/courses';
  final String studentUrl = 'http://127.0.0.1:5000/api/student';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token') ?? '';

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final coursesRes = await http.get(Uri.parse(apiUrl), headers: headers);
      final studentRes = await http.get(Uri.parse('$studentUrl/me'), headers: headers);

      if (coursesRes.statusCode == 200 && studentRes.statusCode == 200) {
        setState(() {
          courses = jsonDecode(coursesRes.body);
          studentData = jsonDecode(studentRes.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _enrollInCourse(String courseId) async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token') ?? '';
      final response = await http.post(
        Uri.parse('$studentUrl/enroll/$courseId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        await _fetchData();
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0B0F19),
        body: Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      );
    }

    final enrolledCoursesData = studentData?['enrolled_courses'] as List<dynamic>? ?? [];
    List<Map<String, dynamic>> myCourses = [];
    List<dynamic> exploreCourses = [];

    // Separate courses into enrolled and explore
    for (var course in courses) {
      final enrollment = enrolledCoursesData.cast<Map<String, dynamic>?>().firstWhere(
        (e) => e != null && (e['course_id'] is Map ? e['course_id']['_id'] : e['course_id']) == course['_id'],
        orElse: () => null,
      );

      if (enrollment != null) {
        myCourses.add({
          'course': course,
          'enrollment': enrollment,
        });
      } else {
        exploreCourses.add(course);
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19), // Deep dark theme
      appBar: AppBar(
        title: const Text(
          'CodeMentor',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Student',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            const Text(
              'Welcome back, Learner 🚀',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Here's your academic progress overview",
              style: TextStyle(fontSize: 14, color: Colors.white54),
            ),
            const SizedBox(height: 24),

            // Academic Progress Stats
            Row(
              children: [
                _buildPremiumStatCard(
                  'Courses',
                  '${studentData?['stats']?['courses_enrolled'] ?? 0}',
                  Icons.auto_awesome_motion,
                  const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                ),
                const SizedBox(width: 16),
                _buildPremiumStatCard(
                  'Lessons',
                  '${studentData?['stats']?['lessons_completed'] ?? 0}',
                  Icons.check_circle_outline,
                  const [Color(0xFF10B981), Color(0xFF047857)],
                ),
                const SizedBox(width: 16),
                _buildPremiumStatCard(
                  'Assignments',
                  '${studentData?['stats']?['assignments_graded'] ?? 0}',
                  Icons.assignment_turned_in,
                  const [Color(0xFFF59E0B), Color(0xFFB45309)],
                ),
              ],
            ),
            const SizedBox(height: 32),

            // My Active Courses (Horizontal Scroll)
            if (myCourses.isNotEmpty) ...[
              const Text(
                'MY LEARNING',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 160,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: myCourses.length,
                  itemBuilder: (context, index) {
                    return _buildActiveCourseCard(myCourses[index]);
                  },
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Explore Courses
            const Text(
              'DISCOVER NEW COURSES',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            if (exploreCourses.isEmpty && myCourses.isNotEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    "You've enrolled in all available courses!",
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              )
            else if (exploreCourses.isEmpty)
              const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
            else
              ...exploreCourses.map((course) => _buildExploreCourseRow(course)),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumStatCard(String label, String value, IconData icon, List<Color> gradient) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.8), size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveCourseCard(Map<String, dynamic> myCourse) {
    final course = myCourse['course'];
    final enrollment = myCourse['enrollment'];
    int currentLesson = enrollment?['current_lesson'] ?? 0;
    int totalLessons = 5;
    double progress = currentLesson / totalLessons;
    if (progress > 1.0) progress = 1.0;

    String icon = _getCourseIcon(course['language']);
    Color color = _getCourseColor(course['language']);

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseView(
              courseId: course['_id'],
              courseTitle: course['title'],
              courseIcon: icon,
              initialLessonIndex: currentLesson,
            ),
          ),
        );
        _fetchData();
      },
      child: Container(
        width: 260,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    course['title'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).round()}% complete',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                Icon(Icons.play_circle_fill, color: color, size: 28),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreCourseRow(dynamic course) {
    String icon = _getCourseIcon(course['language']);
    Color color = _getCourseColor(course['language']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B).withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course['title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _buildBadge(course['difficulty'], Colors.white54),
                      const SizedBox(width: 8),
                      _buildBadge(course['language'], color),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: () => _enrollInCourse(course['_id'] ?? ''),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text('Enroll', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _getCourseIcon(String? language) {
    if (language == 'Python') return '🐍';
    if (language == 'Java') return '☕';
    if (language == 'JavaScript') return '⚡';
    if (language == 'HTML & CSS') return '🌐';
    return '📚';
  }

  Color _getCourseColor(String? language) {
    if (language == 'Python') return const Color(0xFF3B82F6);
    if (language == 'Java') return const Color(0xFFEF4444);
    if (language == 'JavaScript') return const Color(0xFFF59E0B);
    if (language == 'HTML & CSS') return const Color(0xFF10B981);
    return Colors.cyan;
  }
}
