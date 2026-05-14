import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

const kNavy = Color(0xFF1B2A6B);
const kBg = Color(0xFFF5F6FA);
const kGold = Color(0xFFE8A020);

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _hometownController;

  String? selectedYear;
  String? selectedCourse;
  String? selectedType;
  List<String> selectedInterests = [];
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;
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

  @override
  void initState() {
    super.initState();
    // In initState add:
    selectedCity = cities.contains(widget.userData['hometown'])
        ? widget.userData['hometown']
        : 'Other';

    // If Other, pre-fill the text controller
    if (selectedCity == 'Other') {
      _hometownController = TextEditingController(
        text: widget.userData['hometown'] ?? '',
      );
    }
    // Pre-fill all fields with existing data
    _nameController = TextEditingController(
      text: widget.userData['name'] ?? '',
    );
    _hometownController = TextEditingController(
      text: widget.userData['hometown'] ?? '',
    );
    selectedYear = widget.userData['year'];
    selectedCourse = widget.userData['course'];
    selectedType = widget.userData['type'];
    selectedInterests = List<String>.from(widget.userData['interests'] ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hometownController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => errorMessage = 'Please enter your name.');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    final error = await FirestoreService().saveProfile(
      name: _nameController.text.trim(),
      year: selectedYear ?? widget.userData['year'] ?? '',
      course: selectedCourse ?? widget.userData['course'] ?? '',
      hometown: selectedCity == 'Other'
          ? _hometownController.text.trim()
          : selectedCity!,
      type: selectedType ?? widget.userData['type'] ?? '',
      interests: selectedInterests,
    );

    setState(() => isLoading = false);

    if (error != null) {
      setState(() => errorMessage = error);
    } else {
      setState(() => successMessage = 'Profile updated successfully!');
      // Go back after short delay
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pop(context, true); // true = profile was updated
      });
    }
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
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 28),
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
                  'Edit Profile',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Update your information',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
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

                  // Avatar section
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: kGold,
                          child: Text(
                            _nameController.text.isNotEmpty
                                ? _nameController.text[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(
                              fontSize: 36,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: kNavy,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  _label('Full Name'),
                  const SizedBox(height: 8),
                  _inputField(
                    controller: _nameController,
                    hint: 'Your full name',
                    icon: Icons.person_outline,
                    onChanged: (_) => setState(() {}),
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
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected ? kNavy : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? kNavy
                                    : const Color(0xFFE8EAF0),
                              ),
                            ),
                            child: Text(
                              type,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected ? Colors.white : kNavy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  _label('Interests'),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap to select or deselect',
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
                            color: isSelected ? kNavy : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? kNavy
                                  : const Color(0xFFE8EAF0),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                interest['icon'] as IconData,
                                size: 14,
                                color: isSelected ? Colors.white : kNavy,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                interest['label'],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected ? Colors.white : kNavy,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Success message
                  if (successMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Colors.green.shade600,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            successMessage!,
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Error message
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

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kNavy,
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
                              'Save Changes',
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
      color: kNavy,
    ),
  );

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    void Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(icon, color: kNavy, size: 20),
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
          borderSide: const BorderSide(color: kNavy, width: 1.5),
        ),
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );
  }
}
