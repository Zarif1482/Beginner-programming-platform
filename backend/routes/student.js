const express = require('express');
const router = express.Router();
const User = require('../models/User');
const Course = require('../models/Course');
const auth = require('../middleware/auth');

// Get current student profile and stats
router.get('/me', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id).populate('enrolled_courses.course_id');
    if (!user) return res.status(404).json({ error: 'User not found' });
    
    // Default the response so frontend can easily parse it
    res.json({
      stats: user.stats || { courses_enrolled: 0, lessons_completed: 0, assignments_graded: 0 },
      enrolled_courses: user.enrolled_courses || []
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Server Error' });
  }
});

// Enroll in a course
router.post('/enroll/:courseId', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ error: 'User not found' });

    // Check if course exists
    const course = await Course.findById(req.params.courseId);
    if (!course) return res.status(404).json({ error: 'Course not found' });

    // Check if already enrolled
    const alreadyEnrolled = user.enrolled_courses.some(
      (enrolled) => enrolled.course_id.toString() === req.params.courseId
    );

    if (alreadyEnrolled) {
      return res.status(400).json({ error: 'Already enrolled in this course' });
    }

    user.enrolled_courses.push({
      course_id: course._id,
      current_lesson: 0,
      is_completed: false
    });

    if (!user.stats) user.stats = { courses_enrolled: 0, lessons_completed: 0, assignments_graded: 0 };
    user.stats.courses_enrolled += 1;

    await user.save();
    await Course.updateOne({ _id: course._id }, { $inc: { enrolled_count: 1 } });
    res.json({ message: 'Successfully enrolled', stats: user.stats, enrolled_courses: user.enrolled_courses });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Server Error' });
  }
});

// Update progress in a course
router.put('/progress/:courseId', auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ error: 'User not found' });

    const courseIndex = user.enrolled_courses.findIndex(
      (c) => c.course_id.toString() === req.params.courseId
    );

    if (courseIndex === -1) {
      return res.status(400).json({ error: 'Not enrolled in this course' });
    }

    // Increment current lesson
    user.enrolled_courses[courseIndex].current_lesson += 1;
    
    // Optionally handle completion status based on some max lesson count 
    // Here we'll just boldly increment lesson count.

    if (!user.stats) user.stats = { courses_enrolled: 0, lessons_completed: 0, assignments_graded: 0 };
    user.stats.lessons_completed += 1;

    await user.save();
    res.json({ message: 'Progress updated', current_lesson: user.enrolled_courses[courseIndex].current_lesson });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Server Error' });
  }
});

module.exports = router;
