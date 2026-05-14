import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _hometownController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  String? selectedYear;
  String? selectedCourse;
  String? selectedType;
  bool isLoading = false;
  String? errorMessage;
  String? selectedCity;

  final List<String> cities = [
    // ── Maharashtra ──
    'Pune', 'Mumbai', 'Thane', 'Nashik', 'Nagpur',
    'Aurangabad', 'Solapur', 'Kolhapur', 'Ahmednagar',
    'Nanded', 'Satara', 'Sangli', 'Jalgaon', 'Akola',
    'Latur', 'Dhule', 'Ratnagiri', 'Sindhudurg',
    'Raigad', 'Palghar', 'Beed', 'Osmanabad',
    'Wardha', 'Yavatmal', 'Buldhana', 'Washim',
    'Hingoli', 'Parbhani', 'Chandrapur', 'Gadchiroli',
    'Gondia', 'Bhandara', 'Amravati', 'Alibaug',
    'Lonavala', 'Mahabaleshwar', 'Shirdi', 'Alandi',
    // ── Gujarat ──
    'Ahmedabad', 'Surat', 'Vadodara', 'Rajkot',
    'Bhavnagar', 'Jamnagar', 'Gandhinagar', 'Silvassa',
    // ── Delhi & NCR ──
    'Delhi & NCR',
    // ── Karnataka ──
    'Karnataka',
    // ── Telangana & Andhra Pradesh ──
    'Telangana & Andhra Pradesh',
    // ── Tamil Nadu ──
    'Tamil Nadu',
    // ── West Bengal ──
    'West Bengal',
    // ── Rajasthan ──
    'Rajasthan',
    // ── Uttar Pradesh ──
    'Uttar Pradesh',
    // ── Madhya Pradesh ──
    'Madhya Pradesh',
    // ── Bihar & Jharkhand ──
    'Patna', 'Bihar',
    // ── Punjab & Haryana ──
    'Punjab', 'Haryana',
    // ── Kerala ──
    'Kerala',
    // ── Odisha ──
    'Odisha',
    // ── Chhattisgarh & Uttarakhand ──
    'Dehradun', 'Chhattisgarh',
    // ── Goa ──
    'Goa',
    // ── Jammu & Kashmir ──
    'Srinagar', 'Jammu', 'Kashmir',
    // ── Other ──
    'Other',
  ];

  final List<String> years = [
    'First Year',
    'Second Year',
    'Third Year',
    'Fourth Year',
  ];

  final List<String> courses = [
    'Computer Engineering',
    'Software Engineering',
    'AI & ML',
    'Data Science',
    'Information Technology',
    'Electronics & Telecom',
    'Mechanical Engineering',
    'Civil Engineering',
    'Chemical Engineering',
    'Design',
  ];

  final List<String> types = ['Hosteller', 'Day Scholar'];

  final List<Map<String, dynamic>> allInterests = [
    {'label': 'Music', 'icon': Icons.music_note},
    {'label': 'Sports', 'icon': Icons.sports_soccer},
    {'label': 'Coding', 'icon': Icons.code},
    {'label': 'Movies', 'icon': Icons.movie_outlined},
    {'label': 'Gaming', 'icon': Icons.sports_esports},
    {'label': 'Reading', 'icon': Icons.menu_book},
    {'label': 'Dance', 'icon': Icons.accessibility_new},
    {'label': 'Art', 'icon': Icons.palette_outlined},
    {'label': 'Photography', 'icon': Icons.camera_alt_outlined},
    {'label': 'Cooking', 'icon': Icons.restaurant_outlined},
    {'label': 'Travel', 'icon': Icons.flight_outlined},
    {'label': 'Fitness', 'icon': Icons.fitness_center},
  ];

  final List<String> selectedInterests = [];

  Future<void> _handleContinue() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => errorMessage = 'Please enter your name.');
      return;
    }
    if (selectedYear == null) {
      setState(() => errorMessage = 'Please select your year.');
      return;
    }
    if (selectedCourse == null) {
      setState(() => errorMessage = 'Please select your course.');
      return;
    }
    if (selectedCity == null) {
      setState(() => errorMessage = 'Please select your city.');
      return;
    }
    if (selectedCity == 'Other' && _hometownController.text.trim().isEmpty) {
      setState(() => errorMessage = 'Please enter your city name.');
      return;
    }
    if (selectedType == null) {
      setState(() => errorMessage = 'Please select Hosteller or Day Scholar.');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final error = await _firestoreService.saveProfile(
      name: _nameController.text.trim(),
      year: selectedYear!,
      course: selectedCourse!,
      hometown: selectedCity == 'Other'
          ? _hometownController.text.trim()
          : selectedCity!,
      type: selectedType!,
      interests: selectedInterests,
    );

    setState(() => isLoading = false);

    if (error != null) {
      setState(() => errorMessage = error);
    } else {
      // Auto join hometown community
      final hometown = selectedCity == 'Other'
          ? _hometownController.text.trim()
          : selectedCity!;
      await _firestoreService.autoJoinHometownCommunity(hometown);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Column(
        children: [
          // Navy header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(28, 60, 28, 32),
            decoration: const BoxDecoration(
              color: Color(0xFF1B2A6B),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set Up Profile',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Tell us about yourself',
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
              ],
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  _label('Full Name'),
                  const SizedBox(height: 8),
                  _inputField(
                    controller: _nameController,
                    hint: 'Your full name',
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 20),

                  _label('Year'),
                  const SizedBox(height: 8),
                  _dropdown(
                    value: selectedYear,
                    hint: 'Select your year',
                    items: years,
                    onChanged: (val) => setState(() => selectedYear = val),
                  ),

                  const SizedBox(height: 20),

                  _label('Course'),
                  const SizedBox(height: 8),
                  _dropdown(
                    value: selectedCourse,
                    hint: 'Select your course',
                    items: courses,
                    onChanged: (val) => setState(() => selectedCourse = val),
                  ),

                  const SizedBox(height: 20),

                  _label('Hometown / City'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedCity,
                    hint: const Text(
                      'Select your city',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    isExpanded: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.location_city_outlined,
                        color: kNavy,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: kNavy, width: 1.5),
                      ),
                    ),
                    items: cities
                        .map(
                          (city) =>
                              DropdownMenuItem(value: city, child: Text(city)),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => selectedCity = val),
                  ),

                  // Show text field only if Other is selected
                  if (selectedCity == 'Other') ...[
                    const SizedBox(height: 12),
                    _inputField(
                      controller: _hometownController,
                      hint: 'Enter your city name',
                      icon: Icons.edit_location_outlined,
                    ),
                  ],

                  const SizedBox(height: 20),

                  _label('I am a...'),
                  const SizedBox(height: 8),
                  Row(
                    children: types.map((type) {
                      final isSelected = selectedType == type;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => selectedType = type),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF1B2A6B)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF1B2A6B)
                                    : const Color(0xFFE8EAF0),
                              ),
                            ),
                            child: Text(
                              type,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1B2A6B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  _label('Your Interests'),
                  const SizedBox(height: 4),
                  const Text(
                    'Pick as many as you like',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.2,
                    children: allInterests.map((interest) {
                      final isSelected = selectedInterests.contains(
                        interest['label'],
                      );
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedInterests.remove(interest['label']);
                            } else {
                              selectedInterests.add(interest['label']);
                            }
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF1B2A6B)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF1B2A6B)
                                  : const Color(0xFFE8EAF0),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                interest['icon'] as IconData,
                                size: 14,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1B2A6B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                interest['label'],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF1B2A6B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  if (errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade400,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B2A6B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Continue →',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 14,
      color: Color(0xFF1B2A6B),
    ),
  );

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(icon, color: const Color(0xFF1B2A6B), size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1B2A6B), width: 1.5),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(
        hint,
        style: const TextStyle(color: Colors.grey, fontSize: 14),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EAF0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1B2A6B), width: 1.5),
        ),
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );
  }
}
