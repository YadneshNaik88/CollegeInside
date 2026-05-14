import 'package:flutter/material.dart';

const kNavy = Color(0xFF1B2A6B);
const kBg = Color(0xFFF5F6FA);

class StressReliefScreen extends StatefulWidget {
  const StressReliefScreen({super.key});

  @override
  State<StressReliefScreen> createState() => _StressReliefScreenState();
}

class _StressReliefScreenState extends State<StressReliefScreen> {
  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Exam Stress',
    'Homesickness',
    'Motivation',
    'Sleep',
    'Focus',
  ];

  final List<Map<String, dynamic>> tips = [
    // Exam Stress
    {
      'category': 'Exam Stress',
      'title': 'The 5-5-5 Breathing Technique',
      'description':
          'Inhale for 5 seconds, hold for 5 seconds, exhale for 5 seconds. Repeat 5 times. This activates your parasympathetic nervous system and reduces anxiety within minutes.',
      'icon': Icons.air,
      'color': Color(0xFF1B2A6B),
      'time': '2 min',
    },
    {
      'category': 'Exam Stress',
      'title': 'Break It Into 25-Minute Blocks',
      'description':
          'Study for 25 minutes, then take a 5-minute break. After 4 blocks, take a 20-minute break. This is called the Pomodoro technique — used by millions of students worldwide.',
      'icon': Icons.timer_outlined,
      'color': Color(0xFFC2185B),
      'time': 'Ongoing',
    },
    {
      'category': 'Exam Stress',
      'title': 'Write Down Your Worries',
      'description':
          'Before studying, spend 5 minutes writing every worry on paper. Research shows this "offloads" anxiety from your brain, freeing up mental space for actual studying.',
      'icon': Icons.edit_note,
      'color': Color(0xFF2E7D32),
      'time': '5 min',
    },
    {
      'category': 'Exam Stress',
      'title': 'The Night Before Ritual',
      'description':
          'Don\'t study the night before an exam. Instead: review your notes for 30 minutes, eat a good meal, sleep by 10pm. Your brain consolidates memory during sleep — rest IS studying.',
      'icon': Icons.nightlight_outlined,
      'color': Color(0xFF6A1B9A),
      'time': 'Evening',
    },

    // Homesickness
    {
      'category': 'Homesickness',
      'title': 'Schedule a Weekly Call',
      'description':
          'Pick a fixed time every week to call your family — Sunday 7pm for example. Having it scheduled reduces the random urge to go home and gives you something to look forward to.',
      'icon': Icons.call_outlined,
      'color': Color(0xFF1B2A6B),
      'time': 'Weekly',
    },
    {
      'category': 'Homesickness',
      'title': 'Bring a Piece of Home',
      'description':
          'Keep one familiar object in your room — a photo, a mug, a small item from home. It sounds simple but studies show familiar objects reduce cortisol (stress hormone) levels.',
      'icon': Icons.home_outlined,
      'color': Color(0xFFE65100),
      'time': 'Always',
    },
    {
      'category': 'Homesickness',
      'title': 'Find Your "Third Place"',
      'description':
          'Home is first place, college is second place. Find a third place — a café, a library corner, a bench in campus — where you feel comfortable. Visit it regularly until it feels like yours.',
      'icon': Icons.place_outlined,
      'color': Color(0xFF2E7D32),
      'time': 'Daily',
    },

    // Motivation
    {
      'category': 'Motivation',
      'title': 'The 2-Minute Rule',
      'description':
          'If a task takes less than 2 minutes, do it immediately. For bigger tasks, commit to just starting for 2 minutes. Starting is the hardest part — momentum builds automatically once you begin.',
      'icon': Icons.flash_on_outlined,
      'color': Color(0xFFE8A020),
      'time': '2 min',
    },
    {
      'category': 'Motivation',
      'title': 'Track One Small Win Daily',
      'description':
          'Every evening write one thing you accomplished today — no matter how small. "Attended all lectures" counts. This builds a success identity over time and combats the feeling of going nowhere.',
      'icon': Icons.check_circle_outline,
      'color': Color(0xFF2E7D32),
      'time': '5 min',
    },
    {
      'category': 'Motivation',
      'title': 'Find Your Why',
      'description':
          'Write down why you chose your course. Not what others want — what YOU want. Put it somewhere visible. On tough days reading your own words is more powerful than any motivational quote.',
      'icon': Icons.psychology_outlined,
      'color': Color(0xFF6A1B9A),
      'time': '10 min',
    },

    // Sleep
    {
      'category': 'Sleep',
      'title': 'No Screens 30 Minutes Before Bed',
      'description':
          'Blue light from phones suppresses melatonin by up to 50%. Switch to reading, stretching or music 30 minutes before sleep. You\'ll fall asleep faster and feel more rested.',
      'icon': Icons.phone_android,
      'color': Color(0xFF1B2A6B),
      'time': '30 min',
    },
    {
      'category': 'Sleep',
      'title': 'The Military Sleep Method',
      'description':
          'Relax your face muscles, drop your shoulders, breathe out slowly, relax your legs. Clear your mind for 10 seconds. US military claims this works in 2 minutes after 6 weeks of practice.',
      'icon': Icons.hotel_outlined,
      'color': Color(0xFF0277BD),
      'time': '2 min',
    },
    {
      'category': 'Sleep',
      'title': 'Fix Your Wake Time First',
      'description':
          'Instead of trying to sleep earlier (hard), fix your wake time and never change it. Your body will naturally start feeling sleepy earlier within a week. Wake time anchors your sleep cycle.',
      'icon': Icons.alarm_outlined,
      'color': Color(0xFFE8A020),
      'time': 'Daily',
    },

    // Focus
    {
      'category': 'Focus',
      'title': 'Phone in Another Room',
      'description':
          'Research from University of Texas found that just having your phone on your desk — even face down — reduces your cognitive capacity. Put it in another room while studying.',
      'icon': Icons.do_not_disturb_outlined,
      'color': Color(0xFFC2185B),
      'time': 'While studying',
    },
    {
      'category': 'Focus',
      'title': 'The "One Tab" Rule',
      'description':
          'When studying on a laptop, allow yourself only one browser tab open at a time. This single constraint eliminates most digital distraction without needing any app.',
      'icon': Icons.tab_outlined,
      'color': Color(0xFF2E7D32),
      'time': 'While studying',
    },
    {
      'category': 'Focus',
      'title': 'Study With Background Noise',
      'description':
          'Complete silence is actually harder to focus in than moderate background noise (65 decibels). Try lo-fi music, café sounds or rain sounds on YouTube. Many students study better this way.',
      'icon': Icons.headphones_outlined,
      'color': Color(0xFF6A1B9A),
      'time': 'While studying',
    },
  ];

  List<Map<String, dynamic>> get filteredTips {
    if (selectedCategory == 'All') return tips;
    return tips.where((t) => t['category'] == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          // Navy header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            decoration: const BoxDecoration(
              color: kNavy,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_back_ios,
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Stress Relief Tips',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Science-backed techniques for student life',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Category chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => selectedCategory = cat),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected ? kNavy : Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Tips count
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Text(
                  '${filteredTips.length} tips',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                const Text(
                  'Tap any tip to read more',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          // Tips list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredTips.length,
              itemBuilder: (context, index) {
                final tip = filteredTips[index];
                return _tipCard(tip);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tipCard(Map<String, dynamic> tip) {
    final color = tip['color'] as Color;

    return GestureDetector(
      onTap: () => _showTipDetail(tip),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8EAF0)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(tip['icon'] as IconData, color: color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tip['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tip['description'],
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tip['category'],
                          style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tip['time'],
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade300, size: 20),
          ],
        ),
      ),
    );
  }

  void _showTipDetail(Map<String, dynamic> tip) {
    final color = tip['color'] as Color;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(tip['icon'] as IconData, color: color, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tip['category'],
                          style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tip['time'],
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              tip['title'],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              tip['description'],
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
                height: 1.7,
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Got it, thanks! 👍',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
