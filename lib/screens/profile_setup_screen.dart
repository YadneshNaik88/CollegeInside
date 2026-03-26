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

  final List<String> years = [
    'First Year',
    'Second Year',
    'Third Year',
    'Fourth Year',
  ];
  final List<String> courses = [
    'Computer Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Electronics',
    'MBA',
    'BCA',
    'Other',
  ];
  final List<String> types = ['Hosteller', 'Day Scholar'];

  final List<String> allInterests = [
    'Music',
    'Sports',
    'Coding',
    'Movies',
    'Gaming',
    'Reading',
    'Dance',
    'Art',
    'Photography',
    'Cooking',
    'Travel',
    'Fitness',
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
    if (_hometownController.text.trim().isEmpty) {
      setState(() => errorMessage = 'Please enter your hometown.');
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

    print('=== Saving profile ===');
    print('Name: ${_nameController.text.trim()}');
    print('Year: $selectedYear');
    print('Course: $selectedCourse');

    final error = await _firestoreService.saveProfile(
      name: _nameController.text.trim(),
      year: selectedYear!,
      course: selectedCourse!,
      hometown: _hometownController.text.trim(),
      type: selectedType!,
      interests: selectedInterests,
    );

    print('=== Save result: $error ===');

    setState(() => isLoading = false);

    if (error != null) {
      setState(() => errorMessage = error);
    } else {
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set up your profile',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Help us find your people.',
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),

              const SizedBox(height: 32),

              _label('Full Name'),
              const SizedBox(height: 8),
              _inputField(
                controller: _nameController,
                hint: 'Your name',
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
              _inputField(
                controller: _hometownController,
                hint: 'e.g. Thane, Pune, Nagpur',
                icon: Icons.location_city_outlined,
              ),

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
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFFF0EFFF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          type,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF6C63FF),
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
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: allInterests.map((interest) {
                  final isSelected = selectedInterests.contains(interest);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedInterests.remove(interest);
                        } else {
                          selectedInterests.add(interest);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFFF0EFFF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        interest,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF6C63FF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              // Error message
              if (errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: Color(0xFF1A1A2E),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6C63FF)),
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
      hint: Text(hint, style: const TextStyle(color: Colors.grey)),
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6C63FF)),
        ),
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );
  }
}
