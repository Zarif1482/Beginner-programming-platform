const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  name: { type: String, required: false },
  email: { type: String, required: true, unique: true },
  password_hash: { type: String, required: true },
  role: { type: String, enum: ['student', 'mentor'], default: 'student' },
  created_at: { type: Date, default: Date.now },
  stats: {
    courses_enrolled: { type: Number, default: 0 },
    lessons_completed: { type: Number, default: 0 },
    assignments_graded: { type: Number, default: 0 }
  },
  enrolled_courses: [{
    course_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Course' },
    current_lesson: { type: Number, default: 0 },
    is_completed: { type: Boolean, default: false },
    enrolled_at: { type: Date, default: Date.now }
  }]
});

module.exports = mongoose.model('User', userSchema);
