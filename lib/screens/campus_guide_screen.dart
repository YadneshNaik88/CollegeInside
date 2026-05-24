import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const kNavy = Color(0xFF1B2A6B);
const kGold = Color(0xFFE8A020);
const kBg = Color(0xFFF5F6FA);

class CampusGuideScreen extends StatefulWidget {
  const CampusGuideScreen({super.key});

  @override
  State<CampusGuideScreen> createState() =>
      _CampusGuideScreenState();
}

class _CampusGuideScreenState
    extends State<CampusGuideScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String buildingSearch = '';
  String facultySearch = '';

  final List<Map<String, dynamic>> buildings = [
    {
      'name': 'Design Building',
      'description': 'Main design and project lab',
      'icon': Icons.architecture,
      'color': kNavy,
      'lat': 18.674753748624838,
      'lng': 73.89185499485143,
      'tags': ['Labs', 'Projects'],
    },
    {
      'name': 'A Wing',
      'description': 'Classrooms and faculty cabins',
      'icon': Icons.apartment,
      'color': Color(0xFF2E7D32),
      'lat': 18.67504837083603,
      'lng': 73.89229676858695,
      'tags': ['Classrooms', 'Faculty'],
    },
    {
      'name': 'D Wing',
      'description': 'Classrooms and labs',
      'icon': Icons.business,
      'color': Color(0xFFC2185B),
      'lat': 18.675053658922412,
      'lng': 73.89261573879207,
      'tags': ['Classrooms', 'Labs'],
    },
    {
      'name': 'H Wing',
      'description': 'Lecture halls and seminar rooms',
      'icon': Icons.school,
      'color': Color(0xFF6A1B9A),
      'lat': 18.675568868823728,
      'lng': 73.89242834379418,
      'tags': ['Lectures', 'Seminars'],
    },
    {
      'name': 'Workshop',
      'description': 'Mechanical and civil workshop',
      'icon': Icons.handyman,
      'color': Color(0xFFE65100),
      'lat': 18.676350038856153,
      'lng': 73.8924210467135,
      'tags': ['Workshop', 'Mechanical'],
    },
    {
      'name': 'E Wing',
      'description': 'Electronics and computer labs',
      'icon': Icons.computer,
      'color': Color(0xFF0277BD),
      'lat': 18.675122845611778,
      'lng': 73.89211458238022,
      'tags': ['Electronics', 'Computer'],
    },
    {
      'name': 'Canteen',
      'description': 'Main college canteen',
      'icon': Icons.restaurant,
      'color': kGold,
      'lat': 18.67397706745301,
      'lng': 73.89169004337231,
      'tags': ['Food', 'Canteen'],
    },
  ];

  final List<Map<String, dynamic>> faculty = [
    // Add real faculty data here
    // Format: name, department, cabin, building, email
    {
      'name': 'Dr. Sample Professor',
      'department': 'Computer Engineering',
      'cabin': 'A Wing, Room 201',
      'building': 'A Wing',
      'email': 'professor@mitaoe.ac.in',
      'lat': 18.67504837083603,
      'lng': 73.89229676858695,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openDirections(
    double lat, double lng, String name) async {
  final url = Uri.parse(
    'https://www.google.com/maps/dir/?api=1'
    '&destination=$lat,$lng'
    '&travelmode=walking',
  );

  try {
    await launchUrl(
      url,
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: '_blank',
    );
  } catch (e) {
    // Fallback
    final fallback = Uri.parse(
        'https://maps.google.com/?q=$lat,$lng');
    await launchUrl(
      fallback,
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: '_blank',
    );
  }
}

  List<Map<String, dynamic>> get filteredBuildings {
    if (buildingSearch.isEmpty) return buildings;
    return buildings.where((b) {
      final name = (b['name'] as String).toLowerCase();
      final desc =
          (b['description'] as String).toLowerCase();
      final tags = (b['tags'] as List<String>)
          .join(' ')
          .toLowerCase();
      return name.contains(buildingSearch) ||
          desc.contains(buildingSearch) ||
          tags.contains(buildingSearch);
    }).toList();
  }

  List<Map<String, dynamic>> get filteredFaculty {
    if (facultySearch.isEmpty) return faculty;
    return faculty.where((f) {
      final name = (f['name'] as String).toLowerCase();
      final dept =
          (f['department'] as String).toLowerCase();
      final cabin = (f['cabin'] as String).toLowerCase();
      return name.contains(facultySearch) ||
          dept.contains(facultySearch) ||
          cabin.contains(facultySearch);
    }).toList();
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
            padding:
                const EdgeInsets.fromLTRB(20, 56, 20, 0),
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
                  child: const Icon(Icons.arrow_back_ios,
                      color: Colors.white70, size: 20),
                ),
                const SizedBox(height: 16),
                const Text('Campus Guide',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                const SizedBox(height: 4),
                const Text(
                    'Find buildings and faculty at MIT AOE',
                    style: TextStyle(
                        color: Colors.white60,
                        fontSize: 13)),
                const SizedBox(height: 16),

                // Tabs
                TabBar(
                  controller: _tabController,
                  indicatorColor: kGold,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white54,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14),
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.map_outlined,
                          size: 18),
                      text: 'Buildings',
                    ),
                    Tab(
                      icon: Icon(Icons.people_outlined,
                          size: 18),
                      text: 'Faculty',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Buildings Tab
                _buildBuildingsTab(),

                // Faculty Tab
                _buildFacultyTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuildingsTab() {
    return Column(
      children: [
        // Search
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (val) => setState(
                () => buildingSearch = val.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search buildings, labs...',
              hintStyle: const TextStyle(
                  color: Colors.grey, fontSize: 14),
              prefixIcon: const Icon(Icons.search,
                  color: kNavy, size: 20),
              suffixIcon: buildingSearch.isNotEmpty
                  ? GestureDetector(
                      onTap: () => setState(
                          () => buildingSearch = ''),
                      child: const Icon(Icons.close,
                          color: Colors.grey, size: 20),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE8EAF0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE8EAF0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                    color: kNavy, width: 1.5),
              ),
            ),
          ),
        ),

        // Info banner
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kNavy.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: kNavy.withOpacity(0.15)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline,
                    color: kNavy, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tap any building to get live walking directions from your current location',
                    style: TextStyle(
                        color: kNavy,
                        fontSize: 12,
                        height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Buildings list
        Expanded(
          child: filteredBuildings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off,
                          size: 60,
                          color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      const Text('No buildings found',
                          style: TextStyle(
                              color: Colors.grey,
                              fontSize: 15)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16),
                  itemCount: filteredBuildings.length,
                  itemBuilder: (context, index) {
                    final building =
                        filteredBuildings[index];
                    return _buildingCard(building);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildingCard(Map<String, dynamic> building) {
    final color = building['color'] as Color;
    final tags =
        List<String>.from(building['tags'] as List);

    return GestureDetector(
      onTap: () => _openDirections(
        building['lat'] as double,
        building['lng'] as double,
        building['name'] as String,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: const Color(0xFFE8EAF0)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.07),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                    child: Icon(
                        building['icon'] as IconData,
                        color: Colors.white,
                        size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(building['name'] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF1A1A2E))),
                        const SizedBox(height: 3),
                        Text(
                            building['description']
                                as String,
                            style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kNavy,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    child: const Icon(
                        Icons.directions_walk,
                        color: Colors.white,
                        size: 20),
                  ),
                ],
              ),
            ),

            // Tags + directions hint
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  ...tags.map((tag) => Container(
                        margin:
                            const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.08),
                          borderRadius:
                              BorderRadius.circular(6),
                        ),
                        child: Text(tag,
                            style: TextStyle(
                                fontSize: 12,
                                color: color,
                                fontWeight:
                                    FontWeight.w500)),
                      )),
                  const Spacer(),
                  const Icon(Icons.navigation_outlined,
                      size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  const Text('Get directions',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFacultyTab() {
  return Column(
    children: [
      // Search
      Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          onChanged: (val) => setState(
              () => facultySearch = val.toLowerCase()),
          decoration: InputDecoration(
            hintText:
                'Search by name, department, cabin...',
            hintStyle: const TextStyle(
                color: Colors.grey, fontSize: 14),
            prefixIcon: const Icon(Icons.search,
                color: kNavy, size: 20),
            suffixIcon: facultySearch.isNotEmpty
                ? GestureDetector(
                    onTap: () => setState(
                        () => facultySearch = ''),
                    child: const Icon(Icons.close,
                        color: Colors.grey, size: 20),
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFFE8EAF0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFFE8EAF0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: kNavy, width: 1.5),
            ),
          ),
        ),
      ),

      // Faculty list from Firestore
      Expanded(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirestoreService().getFaculty(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: kNavy));
            }

            if (!snapshot.hasData ||
                snapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline,
                        size: 60,
                        color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    const Text('No faculty added yet',
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15)),
                    const SizedBox(height: 6),
                    const Text(
                        'Admin can add faculty from dashboard',
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13)),
                  ],
                ),
              );
            }

            // Filter by search
            var docs = snapshot.data!.docs.where((doc) {
              if (facultySearch.isEmpty) return true;
              final data =
                  doc.data() as Map<String, dynamic>;
              final name = (data['name'] ?? '')
                  .toLowerCase();
              final dept = (data['department'] ?? '')
                  .toLowerCase();
              final cabin = (data['cabin'] ?? '')
                  .toLowerCase();
              return name.contains(facultySearch) ||
                  dept.contains(facultySearch) ||
                  cabin.contains(facultySearch);
            }).toList();

            if (docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_search_outlined,
                        size: 60,
                        color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    const Text('No faculty found',
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15)),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data()
                    as Map<String, dynamic>;
                return _facultyCard(data);
              },
            );
          },
        ),
      ),
    ],
  );
}

  Widget _facultyCard(Map<String, dynamic> f) {
    final name = f['name'] as String;
    final initial =
        name.isNotEmpty ? name[0].toUpperCase() : 'F';

    return GestureDetector(
      onTap: () => _showFacultyDetail(f),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: const Color(0xFFE8EAF0)),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 26,
              backgroundColor: kNavy,
              child: Text(initial,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 3),
                  Text(f['department'] as String,
                      style: const TextStyle(
                          color: kNavy,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(f['cabin'] as String,
                          style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),

            // Direction button
            GestureDetector(
              onTap: () => _openDirections(
                f['lat'] as double,
                f['lng'] as double,
                f['building'] as String,
              ),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: kNavy,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.directions_walk,
                    color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFacultyDetail(Map<String, dynamic> f) {
    final name = f['name'] as String;
    final initial =
        name.isNotEmpty ? name[0].toUpperCase() : 'F';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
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

            // Avatar
            CircleAvatar(
              radius: 36,
              backgroundColor: kNavy,
              child: Text(initial,
                  style: const TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 14),

            Text(name,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E))),
            const SizedBox(height: 4),
            Text(f['department'] as String,
                style: const TextStyle(
                    color: kNavy,
                    fontWeight: FontWeight.w500,
                    fontSize: 14)),

            const SizedBox(height: 20),

            // Info cards
            Row(
              children: [
                _detailCard(Icons.location_on_outlined,
                    'Cabin', f['cabin'] as String),
                const SizedBox(width: 12),
                _detailCard(Icons.apartment_outlined,
                    'Building', f['building'] as String),
              ],
            ),

            if ((f['email'] as String).isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.email_outlined,
                        color: kNavy, size: 18),
                    const SizedBox(width: 10),
                    Text(f['email'] as String,
                        style: const TextStyle(
                            color: kNavy,
                            fontSize: 14)),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Get directions button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _openDirections(
                    f['lat'] as double,
                    f['lng'] as double,
                    f['building'] as String,
                  );
                },
                icon: const Icon(
                    Icons.directions_walk_outlined,
                    size: 18),
                label: const Text(
                    'Get Directions to Cabin'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _detailCard(
      IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: kNavy, size: 20),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Color(0xFF1A1A2E)),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}