import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'chat_screen.dart';
import 'edit_profile_screen.dart';
import 'community_chat_screen.dart';
import 'admin_screen.dart';
import 'student_profile_screen.dart';
import 'mess_finder_screen.dart';
import 'buy_sell_screen.dart';
import 'peer_support_screen.dart';
import 'stress_relief_screen.dart';
import 'campus_guide_screen.dart';
import 'ai_assistant_screen.dart';

// ─────────────────────────────────────────
// THEME CONSTANTS
// ─────────────────────────────────────────
const kNavy = Color(0xFF1B2A6B);
const kNavyLight = Color(0xFF2D3F8F);
const kBg = Color(0xFFF5F6FA);
const kWhite = Colors.white;
const kGold = Color(0xFFE8A020);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeFeedTab(),
    const FindPeopleTab(),
    const MessagesTab(),
    const CommunitiesTab(),
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: kWhite,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: kNavy,
          unselectedItemColor: Colors.grey.shade400,
          backgroundColor: kWhite,
          elevation: 0,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Find People',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Messages',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.groups_outlined),
              activeIcon: Icon(Icons.groups),
              label: 'Communities',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// TAB 1 — Home Feed
// ─────────────────────────────────────────
class HomeFeedTab extends StatefulWidget {
  const HomeFeedTab({super.key});

  @override
  State<HomeFeedTab> createState() => _HomeFeedTabState();
}

class _HomeFeedTabState extends State<HomeFeedTab> {
  Map<String, dynamic>? userData;
  List<Map<String, dynamic>> events = [];
  Map<String, dynamic>? messMenu;
  List<Map<String, dynamic>> announcements = [];
  String homeSearchQuery = '';
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await FirestoreService().getProfile();
    setState(() => userData = data);
    _listenToFeed();
  }

  void _listenToFeed() {
    FirestoreService().getEvents().listen((snapshot) {
      setState(() {
        events = snapshot.docs
            .map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id})
            .toList();
      });
    });

    FirestoreService().getMessMenu().listen((snapshot) {
      if (snapshot.exists) {
        setState(() => messMenu = snapshot.data() as Map<String, dynamic>);
      }
    });

    FirestoreService().getAnnouncements().listen((snapshot) {
      setState(() {
        announcements = snapshot.docs
            .map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id})
            .toList();
      });
    });
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final name = userData?['name'] ?? 'there';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';
    final course = userData?['course'] ?? '';
    final year = userData?['year'] ?? '';

    return SafeArea(
      child: Column(
        children: [
          // ── Navy Header ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hey, $name 👋',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: kWhite,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          course.isNotEmpty
                              ? '$course • $year'
                              : 'MIT Academy of Engineering',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            _loadProfile();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Feed refreshed!'),
                                duration: Duration(seconds: 1),
                                backgroundColor: kNavy,
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: kGold,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: kWhite,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Search bar
                TextField(
                  onChanged: (value) {
                    setState(() {
                      homeSearchQuery = value.toLowerCase();
                      _showSearchResults = value.isNotEmpty;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search students, events...',
                    hintStyle: const TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white54,
                      size: 20,
                    ),
                    suffixIcon: homeSearchQuery.isNotEmpty
                        ? GestureDetector(
                            onTap: () => setState(() {
                              homeSearchQuery = '';
                              _showSearchResults = false;
                            }),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white54,
                              size: 20,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          // ── End Header ──

          // ── Body ──
          Expanded(
            child: _showSearchResults
                ? _buildSearchResults()
                : RefreshIndicator(
                    color: kNavy,
                    onRefresh: () async {
                      await _loadProfile();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Quick Actions
                          _sectionTitle('Quick Actions'),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _quickActionTap(
                                Icons.restaurant_menu_outlined,
                                'Mess\nFinder',
                                const Color(0xFFFFF3E0),
                                kGold,
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const MessFinderScreen(),
                                  ),
                                ),
                              ),
                              _quickActionTap(
                                Icons.store_outlined,
                                'Buy /\nSell',
                                const Color(0xFFE8F5E9),
                                const Color(0xFF2E7D32),
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const BuySellScreen(),
                                  ),
                                ),
                              ),
                              _quickActionTap(
  Icons.map_outlined,
  'Campus\nGuide',
  const Color(0xFFE3F2FD),
  kNavy,
  () => Navigator.push(
    context,
    MaterialPageRoute(
        builder: (context) =>
            const CampusGuideScreen()),
  ),
),
                              _quickActionTap(
                                Icons.favorite_outline,
                                'Wellbeing',
                                const Color(0xFFFCE4EC),
                                const Color(0xFFC2185B),
                                () => _showWellbeing(context),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // AI Assistant entry
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AiAssistantScreen(),
                              ),
                            ),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: kNavy,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.smart_toy_outlined,
                                      color: kGold, size: 28),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Ask CampusBot',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15)),
                                        Text(
                                            'AI assistant for mess, events, buildings & faculty',
                                            style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward_ios,
                                      color: Colors.white70, size: 14),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Announcements
                          if (announcements.isNotEmpty) ...[
                            _sectionTitle('Announcements'),
                            const SizedBox(height: 14),
                            ...announcements.map(
                              (a) => Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: kNavy.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: kNavy.withOpacity(0.15),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: kNavy,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.campaign,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            a['title'] ?? '',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: kNavy,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            a['body'] ?? '',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],

                          // Upcoming Events
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _sectionTitle('Upcoming Events'),
                              Text(
                                'See all',
                                style: TextStyle(
                                  color: kNavy.withOpacity(0.6),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          events.isEmpty
                              ? Container(
                                  height: 100,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFE8EAF0),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'No upcoming events',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                )
                              : SizedBox(
                                  height: 160,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: events.length,
                                    itemBuilder: (context, index) {
                                      final event = events[index];
                                      final color = _hexToColor(
                                        event['colorHex'] ?? '#1B2A6B',
                                      );
                                      return _eventCard(
                                        event['title'] ?? '',
                                        event['date'] ?? '',
                                        event['location'] ?? '',
                                        Icons.event,
                                        color,
                                      );
                                    },
                                  ),
                                ),

                          const SizedBox(height: 28),

                          // Mess
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _sectionTitle('Today\'s Mess'),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const MessFinderScreen(),
                                  ),
                                ),
                                child: Text(
                                  'Find Mess',
                                  style: TextStyle(
                                    color: kNavy.withOpacity(0.6),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          messMenu == null
                              ? Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFE8EAF0),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Menu not updated yet',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    _messCard(
                                      'Lunch',
                                      messMenu!['lunch'] ?? '',
                                      (messMenu!['lunchRating'] as num)
                                          .toDouble(),
                                    ),
                                    const SizedBox(height: 10),
                                    _messCard(
                                      'Dinner',
                                      messMenu!['dinner'] ?? '',
                                      (messMenu!['dinnerRating'] as num)
                                          .toDouble(),
                                    ),
                                  ],
                                ),

                          const SizedBox(height: 28),

                          // Popular Communities
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _sectionTitle('Popular Communities'),
                              Text(
                                'See all',
                                style: TextStyle(
                                  color: kNavy.withOpacity(0.6),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _communityCard(
                            Icons.location_city,
                            'Thane People',
                            '234 members',
                          ),
                          const SizedBox(height: 10),
                          _communityCard(
                            Icons.sports_soccer,
                            'Football Lovers',
                            '189 members',
                          ),
                          const SizedBox(height: 10),
                          _communityCard(
                            Icons.code,
                            'Coders Club',
                            '312 members',
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
          ),

          // ── End Body ──
        ],
      ),
    );
  }

  // ── Search Results ──
  Widget _buildSearchResults() {
    final matchingEvents = events.where((e) {
      final title = (e['title'] ?? '').toLowerCase();
      final location = (e['location'] ?? '').toLowerCase();
      return title.contains(homeSearchQuery) ||
          location.contains(homeSearchQuery);
    }).toList();

    final matchingAnnouncements = announcements.where((a) {
      final title = (a['title'] ?? '').toLowerCase();
      final body = (a['body'] ?? '').toLowerCase();
      return title.contains(homeSearchQuery) || body.contains(homeSearchQuery);
    }).toList();

    final communityNames = [
      'Thane People',
      'Football Lovers',
      'Coders Club',
      'First Year Engineers',
      'Hostel Block A',
      'Music Lovers',
      'MIT AOE Alumni Network',
      'Placement Prep',
    ];
    final matchingCommunities = communityNames
        .where((c) => c.toLowerCase().contains(homeSearchQuery))
        .toList();

    final hasResults =
        matchingEvents.isNotEmpty ||
        matchingAnnouncements.isNotEmpty ||
        matchingCommunities.isNotEmpty;

    if (!hasResults) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'No results for "$homeSearchQuery"',
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try searching for events, communities...',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (matchingEvents.isNotEmpty) ...[
            _sectionTitle('Events'),
            const SizedBox(height: 12),
            ...matchingEvents.map((e) {
              final color = _hexToColor(e['colorHex'] ?? '#1B2A6B');
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE8EAF0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.event,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${e['date']} • ${e['location']}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 20),
          ],

          if (matchingAnnouncements.isNotEmpty) ...[
            _sectionTitle('Announcements'),
            const SizedBox(height: 12),
            ...matchingAnnouncements
                .map(
                  (a) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE8EAF0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: kNavy.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.campaign,
                            color: kNavy,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a['title'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                a['body'] ?? '',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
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
                )
                .toList(),
            const SizedBox(height: 20),
          ],

          if (matchingCommunities.isNotEmpty) ...[
            _sectionTitle('Communities'),
            const SizedBox(height: 12),
            ...matchingCommunities
                .map(
                  (name) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE8EAF0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: kNavy.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.groups,
                            color: kNavy,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ],
        ],
      ),
    );
  }

  // ── Helpers ──
  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.bold,
      color: Color(0xFF1A1A2E),
    ),
  );

  Widget _quickActionTap(
    IconData icon,
    String label,
    Color bgColor,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: iconColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eventCard(
    String title,
    String date,
    String location,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: kWhite, size: 22),
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
              color: kWhite,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Text(
            location,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _messCard(String meal, String menu, double rating) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAF0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.restaurant, color: kGold, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  menu,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: kGold, size: 14),
                const SizedBox(width: 4),
                Text(
                  rating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: kGold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _communityCard(IconData icon, String name, String members) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EAF0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kNavy.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: kNavy, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  members,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: kNavy,
              foregroundColor: kWhite,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              elevation: 0,
            ),
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  // ── Campus Guide ──
  void _showCampusGuide(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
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
            const SizedBox(height: 20),
            const Text(
              'Campus Guide',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: kNavy,
              ),
            ),
            const SizedBox(height: 16),
            _guideItem(
              Icons.train_outlined,
              'Railway Station',
              'Alandi Road → 15 min auto',
            ),
            _guideItem(
              Icons.directions_bus_outlined,
              'Bus Stop',
              'Gate 2 → PMPML Bus 156, 201',
            ),
            _guideItem(
              Icons.local_hospital_outlined,
              'Hospital',
              'Alandi Hospital → 800m',
            ),
            _guideItem(
              Icons.atm_outlined,
              'ATM',
              'SBI ATM inside campus, HDFC 200m',
            ),
            _guideItem(
              Icons.print_outlined,
              'Xerox & Print',
              'Shop near Gate 1 → ₹1/page',
            ),
            _guideItem(
              Icons.sports_outlined,
              'Sports Ground',
              'Behind Block C → open 6-8AM',
            ),
            _guideItem(
              Icons.library_books_outlined,
              'Library',
              'Main Building 2nd Floor → 9AM-6PM',
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _guideItem(IconData icon, String title, String detail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kNavy.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: kNavy, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Wellbeing ──
  void _showWellbeing(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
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
            const SizedBox(height: 20),
            const Text(
              'Wellbeing & Support',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'You\'re not alone. We\'re here for you. 💙',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PeerSupportScreen(),
                  ),
                );
              },
              child: _wellbeingCard(
                '💬 Peer Support Chat',
                'Talk anonymously with a fellow student',
                const Color(0xFF6A1B9A),
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StressReliefScreen(),
                  ),
                );
              },
              child: _wellbeingCard(
                '🧘 Stress Relief Tips',
                'Quick techniques to calm your mind',
                kNavy,
              ),
            ),
            _wellbeingCard(
              '📞 iCall Helpline',
              '9152987821 — Free counseling for students',
              const Color(0xFF2E7D32),
            ),
            _wellbeingCard(
              '👨‍🏫 Talk to a Senior',
              'Find a mentor in Communities tab',
              kGold,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _wellbeingCard(String title, String subtitle, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: color.withOpacity(0.5),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// TAB 2 — Find People
// ─────────────────────────────────────────
class FindPeopleTab extends StatefulWidget {
  const FindPeopleTab({super.key});

  @override
  State<FindPeopleTab> createState() => _FindPeopleTabState();
}

class _FindPeopleTabState extends State<FindPeopleTab> {
  String selectedFilter = 'Hometown';
  final List<String> filters = ['Hometown', 'Interests', 'Course'];
  List<Map<String, dynamic>> students = [];
  bool isLoading = true;
  Map<String, dynamic>? currentUser;
  String searchQuery = '';

  List<Map<String, dynamic>> get filteredStudents {
    if (searchQuery.isEmpty) return students;
    return students.where((student) {
      final name = (student['name'] ?? '').toLowerCase();
      final hometown = (student['hometown'] ?? '').toLowerCase();
      final course = (student['course'] ?? '').toLowerCase();
      return name.contains(searchQuery) ||
          hometown.contains(searchQuery) ||
          course.contains(searchQuery);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadCurrentUserThenStudents();
  }

  Future<void> _loadCurrentUserThenStudents() async {
    final data = await FirestoreService().getProfile();
    setState(() => currentUser = data);
    await _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => isLoading = true);
    List<Map<String, dynamic>> results = [];

    if (selectedFilter == 'Hometown') {
      final hometown = currentUser?['hometown'] ?? '';
      results = hometown.isNotEmpty
          ? await FirestoreService().getUsersByHometown(hometown)
          : await FirestoreService().getAllUsers();
    } else if (selectedFilter == 'Interests') {
      final interests = List<String>.from(currentUser?['interests'] ?? []);
      results = interests.isNotEmpty
          ? await FirestoreService().getUsersByInterest(interests.first)
          : await FirestoreService().getAllUsers();
    } else if (selectedFilter == 'Course') {
      final course = currentUser?['course'] ?? '';
      results = course.isNotEmpty
          ? await FirestoreService().getUsersByCourse(course)
          : await FirestoreService().getAllUsers();
    }

    setState(() {
      students = results;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Navy header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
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
                const Text(
                  'Find Your People',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kWhite,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Connect with MIT AOE students',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Search bar
                TextField(
                  onChanged: (value) {
                    setState(() => searchQuery = value.toLowerCase());
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by name, hometown...',
                    hintStyle: const TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white54,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),

                const SizedBox(height: 16),

                // Filter chips
                Row(
                  children: filters.map((filter) {
                    final isSelected = selectedFilter == filter;
                    return GestureDetector(
                      onTap: () async {
                        setState(() => selectedFilter = filter);
                        await _loadStudents();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? kWhite
                              : Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          filter,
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
              ],
            ),
          ),

          // Student list
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: kNavy))
                : filteredStudents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 60,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No students found',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try a different name or filter',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) =>
                        _studentCard(filteredStudents[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _studentCard(Map<String, dynamic> student) {
    final name = student['name'] ?? 'Student';
    final course = student['course'] ?? '';
    final year = student['year'] ?? '';
    final hometown = student['hometown'] ?? '';
    final interests = List<String>.from(student['interests'] ?? []);
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StudentProfileScreen(student: student),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8EAF0)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: kNavy,
              child: Text(
                initial,
                style: const TextStyle(
                  color: kWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$hometown • $course • $year',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  if (interests.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      children: interests
                          .take(3)
                          .map(
                            (i) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: kNavy.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                i,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: kNavy,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(
                      otherUid: student['uid'],
                      otherName: student['name'] ?? 'Student',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kNavy,
                foregroundColor: kWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(fontSize: 12),
                elevation: 0,
              ),
              child: const Text('Chat'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// TAB 3 — Messages
// ─────────────────────────────────────────
class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            decoration: const BoxDecoration(
              color: kNavy,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Messages',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kWhite,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your conversations',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirestoreService().getMyChats(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: kNavy),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 60,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No messages yet',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Go to Find People and start a chat!',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                final chats = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chat = chats[index].data() as Map<String, dynamic>;
                    final users = List<String>.from(chat['users'] ?? []);
                    final otherUid = users.firstWhere(
                      (u) => u != myUid,
                      orElse: () => '',
                    );
                    final lastMessage = chat['lastMessage'] ?? '';
                    final lastTime = chat['lastMessageTime'] as Timestamp?;
                    final timeStr = lastTime != null
                        ? _formatTime(lastTime.toDate())
                        : '';

                    return FutureBuilder<Map<String, dynamic>?>(
                      future: FirestoreService().getUserProfile(otherUid),
                      builder: (context, userSnap) {
                        final otherName = userSnap.data?['name'] ?? 'Student';
                        final initial = otherName.isNotEmpty
                            ? otherName[0].toUpperCase()
                            : 'S';

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  otherUid: otherUid,
                                  otherName: otherName,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: kWhite,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE8EAF0),
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: kNavy,
                                  child: Text(
                                    initial,
                                    style: const TextStyle(
                                      color: kWhite,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        otherName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF1A1A2E),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        lastMessage,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  timeStr,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

// ─────────────────────────────────────────
// TAB 4 — Communities (Firestore powered)
// ─────────────────────────────────────────
class CommunitiesTab extends StatefulWidget {
  const CommunitiesTab({super.key});

  @override
  State<CommunitiesTab> createState() => _CommunitiesTabState();
}

class _CommunitiesTabState extends State<CommunitiesTab> {
  final FirestoreService _firestoreService = FirestoreService();
  List<String> joinedIds = [];
  bool isLoading = true;
  String selectedFilter = 'All';
  final List<String> filters = ['All', 'Open', 'Hometown'];

  @override
  void initState() {
    super.initState();
    _loadJoinedCommunities();
  }

  Future<void> _loadJoinedCommunities() async {
    final ids = await _firestoreService.getJoinedCommunityIds();
    setState(() {
      joinedIds = ids;
      isLoading = false;
    });
  }

  Future<void> _toggleJoin(Map<String, dynamic> community) async {
    final id = community['id'] as String;
    final name = community['name'] as String;
    final isJoined = joinedIds.contains(id);

    setState(() {
      if (isJoined) {
        joinedIds.remove(id);
      } else {
        joinedIds.add(id);
      }
    });

    if (isJoined) {
      await _firestoreService.leaveCommunity(id);
    } else {
      await _firestoreService.joinCommunity(id, name);
    }
  }

  IconData _getIcon(String name) {
    switch (name) {
      case 'code':
        return Icons.code;
      case 'sports_soccer':
        return Icons.sports_soccer;
      case 'music_note':
        return Icons.music_note;
      case 'school':
        return Icons.school;
      case 'people':
        return Icons.people;
      case 'work_outline':
        return Icons.work_outline;
      case 'home':
        return Icons.home;
      case 'camera_alt':
        return Icons.camera_alt;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'book':
        return Icons.book;
      case 'location_city':
        return Icons.location_city;
      default:
        return Icons.groups;
    }
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Navy header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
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
                const Text(
                  'Communities',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kWhite,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Find your tribe at MIT AOE',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Filter chips
                Row(
                  children: filters.map((filter) {
                    final isSelected = selectedFilter == filter;
                    return GestureDetector(
                      onTap: () => setState(() => selectedFilter = filter),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? kWhite
                              : Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          filter,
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
              ],
            ),
          ),

          // Communities list
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: kNavy))
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestoreService.getAllCommunities(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.groups_outlined,
                                size: 60,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No communities yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Admin can create communities',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Filter communities
                      var docs = snapshot.data!.docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        if (selectedFilter == 'All') return true;
                        if (selectedFilter == 'Open')
                          return data['type'] == 'open';
                        if (selectedFilter == 'Hometown')
                          return data['type'] == 'hometown';
                        return true;
                      }).toList();

                      final joined = docs
                          .where((doc) => joinedIds.contains(doc.id))
                          .toList();
                      final discover = docs
                          .where((doc) => !joinedIds.contains(doc.id))
                          .toList();

                      return RefreshIndicator(
                        color: kNavy,
                        onRefresh: _loadJoinedCommunities,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // My Communities
                              if (joined.isNotEmpty) ...[
                                Row(
                                  children: [
                                    const Text(
                                      'My Communities',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A1A2E),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: kNavy,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${joined.length}',
                                        style: const TextStyle(
                                          color: kWhite,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ...joined.map((doc) {
                                  final data =
                                      doc.data() as Map<String, dynamic>;
                                  return _communityCard(doc.id, data, true);
                                }).toList(),
                                const SizedBox(height: 24),
                              ],

                              // Discover
                              if (discover.isNotEmpty) ...[
                                const Text(
                                  'Discover',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ...discover.map((doc) {
                                  final data =
                                      doc.data() as Map<String, dynamic>;
                                  return _communityCard(doc.id, data, false);
                                }).toList(),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _communityCard(
    String docId,
    Map<String, dynamic> data,
    bool isJoined,
  ) {
    final color = _hexToColor(data['colorHex'] ?? '#1B2A6B');
    final icon = _getIcon(data['iconName'] ?? 'code');
    final isHometown = data['type'] == 'hometown';

    return GestureDetector(
      onTap: isJoined
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CommunityChatScreen(
                    communityId: docId,
                    communityName: data['name'] ?? '',
                    communityIcon: icon,
                    communityColor: color,
                  ),
                ),
              );
            }
          : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isJoined ? kNavy.withOpacity(0.3) : const Color(0xFFE8EAF0),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data['name'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      // Type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isHometown
                              ? Colors.blue.shade50
                              : Colors.green.shade50,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isHometown ? '🏠 Hometown' : '🌐 Open',
                          style: TextStyle(
                            fontSize: 10,
                            color: isHometown
                                ? Colors.blue.shade700
                                : Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data['description'] ?? '',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  StreamBuilder<int>(
                    stream: _firestoreService.getCommunityMemberCount(docId),
                    builder: (context, snapshot) {
                      final count =
                          snapshot.data ?? (data['memberCount'] as int? ?? 0);
                      return Row(
                        children: [
                          Icon(
                            Icons.people,
                            size: 13,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$count members',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          if (isJoined) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chevron_right,
                              size: 14,
                              color: kNavy,
                            ),
                            const Text(
                              'Open chat',
                              style: TextStyle(
                                fontSize: 11,
                                color: kNavy,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Join/Leave button
            // Hometown communities can't be manually joined
            if (!isHometown)
              GestureDetector(
                onTap: () => _toggleJoin({'id': docId, 'name': data['name']}),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isJoined ? const Color(0xFFF5F6FA) : kNavy,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isJoined ? const Color(0xFFE8EAF0) : kNavy,
                    ),
                  ),
                  child: Text(
                    isJoined ? 'Leave' : 'Join',
                    style: TextStyle(
                      color: isJoined ? Colors.grey : kWhite,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              // Hometown badge - can't manually join
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isJoined ? Colors.blue.shade50 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isJoined ? 'Member' : 'Auto-join',
                  style: TextStyle(
                    color: isJoined ? Colors.blue.shade700 : Colors.grey,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// TAB 5 — Profile
// ─────────────────────────────────────────
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Map<String, dynamic>? userData;
  bool isLoading = true;
  int communitiesCount = 0;
  int connectionsCount = 0;
  int karmaCount = 0;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  bool isAdmin = false;

  Future<void> _loadAll() async {
    final results = await Future.wait([
      FirestoreService().getProfile(),
      FirestoreService().getCommunitiesCount(),
      FirestoreService().getConnectionsCount(),
      FirestoreService().getKarmaCount(),
      FirestoreService().isAdmin(),
    ]);

    setState(() {
      userData = results[0] as Map<String, dynamic>?;
      communitiesCount = results[1] as int;
      connectionsCount = results[2] as int;
      karmaCount = results[3] as int;
      isAdmin = results[4] as bool;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: kNavy));
    }

    final name = userData?['name'] ?? 'Student';
    final course = userData?['course'] ?? '';
    final year = userData?['year'] ?? '';
    final hometown = userData?['hometown'] ?? '';
    final type = userData?['type'] ?? '';
    final interests = List<String>.from(userData?['interests'] ?? []);
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Navy profile header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              decoration: const BoxDecoration(
                color: kNavy,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  // MIT badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'MIT AOE',
                          style: TextStyle(
                            color: kWhite,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          // Admin button — only visible to admins
                          if (isAdmin)
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: kGold,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.admin_panel_settings,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Admin',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          GestureDetector(
                            onTap: () {},
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                color: kWhite,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Avatar
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: kGold,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 36,
                        color: kWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: kWhite,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$course • $year',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.white54,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$hometown • $type',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats
                  Row(
                    children: [
                      _statCard('Communities', communitiesCount.toString()),
                      const SizedBox(width: 12),
                      _statCard('Connections', connectionsCount.toString()),
                      const SizedBox(width: 12),
                      _statCard('Karma', karmaCount.toString()),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Interests
                  const Text(
                    'Interests',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 12),
                  interests.isEmpty
                      ? const Text(
                          'No interests added yet.',
                          style: TextStyle(color: Colors.grey),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: interests
                              .map(
                                (i) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: kNavy.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: kNavy.withOpacity(0.15),
                                    ),
                                  ),
                                  child: Text(
                                    i,
                                    style: const TextStyle(
                                      color: kNavy,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),

                  const SizedBox(height: 24),

                  // Account section
                  const Text(
                    'Account',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _menuItem(Icons.edit_outlined, 'Edit Profile', () async {
                    if (userData == null) return;
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            EditProfileScreen(userData: userData!),
                      ),
                    );
                    if (updated == true) {
                      _loadAll(); // Reload profile after editing
                    }
                  }),
                  _menuItem(Icons.notifications_outlined, 'Notifications', () {
                    _showInfoSheet(
                      context,
                      'Notifications',
                      Icons.notifications_outlined,
                      'Push notifications coming soon! You\'ll get notified when someone messages you or joins your community.',
                    );
                  }),
                  _menuItem(Icons.lock_outline, 'Privacy', () {
                    _showInfoSheet(
                      context,
                      'Privacy Policy',
                      Icons.lock_outline,
                      'CollegeInside only shares your profile with students from your college. Your email and phone number are never shown publicly. You can delete your account anytime.',
                    );
                  }),
                  _menuItem(Icons.help_outline, 'Help & Support', () {
                    _showInfoSheet(
                      context,
                      'Help & Support',
                      Icons.help_outline,
                      'Having trouble? Contact us at support@collegeinside.in\n\nCommon issues:\n• Can\'t login → check your email/password\n• Profile not saving → check your internet\n• Chat not loading → refresh the app',
                    );
                  }),
                  _menuItem(Icons.info_outline, 'About CollegeInside', () {
                    _showInfoSheet(
                      context,
                      'About CollegeInside',
                      Icons.info_outline,
                      'CollegeInside v1.0.0\n\nBuilt for MIT Academy of Engineering, Pune.\n\nHelping students find their people, discover their campus and feel at home.\n\nMade with ❤️ by MIT AOE students.',
                    );
                  }),

                  const SizedBox(height: 12),

                  _menuItem(Icons.logout, 'Log Out', () async {
                    await AuthService().logout();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const _WelcomeRedirect(),
                      ),
                      (route) => false,
                    );
                  }, color: Colors.red),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8EAF0)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: kNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color color = const Color(0xFF1A1A2E),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8EAF0)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey.shade300,
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoSheet(
    BuildContext context,
    String title,
    IconData icon,
    String content,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kNavy.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: kNavy, size: 22),
                ),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              content,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text('Got it'),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// Welcome redirect on logout
// ─────────────────────────────────────────
class _WelcomeRedirect extends StatelessWidget {
  const _WelcomeRedirect();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNavy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'MIT',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kNavy,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'CollegeInside',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: kWhite,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Find your people, discover your\ncampus, feel at home.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white60,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kWhite,
                    foregroundColor: kNavy,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
