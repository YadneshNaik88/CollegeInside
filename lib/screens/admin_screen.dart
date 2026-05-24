import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

const kNavy = Color(0xFF1B2A6B);
const kGold = Color(0xFFE8A020);
const kBg = Color(0xFFF5F6FA);

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kGold,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ADMIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Dashboard',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Manage home feed content',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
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
                    fontSize: 13,
                  ),
                  tabs: const [
                    Tab(text: 'Events'),
                    Tab(text: 'Mess Menu'),
                    Tab(text: 'Announcements'),
                    Tab(text: 'Communities'),
                    Tab(text: 'Faculty'),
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
    _EventsTab(firestoreService: _firestoreService),
    _MessTab(firestoreService: _firestoreService),
    _AnnouncementsTab(firestoreService: _firestoreService),
    _CommunitiesAdminTab(firestoreService: _firestoreService),
    _FacultyAdminTab(firestoreService: _firestoreService),
  ],
),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Events Tab
// ─────────────────────────────────────────
class _EventsTab extends StatefulWidget {
  final FirestoreService firestoreService;
  const _EventsTab({required this.firestoreService});

  @override
  State<_EventsTab> createState() => _EventsTabState();
}

class _EventsTabState extends State<_EventsTab> {
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _locationController = TextEditingController();
  String selectedColor = '#1B2A6B';
  bool isLoading = false;

  final List<Map<String, String>> colorOptions = [
    {'label': 'Navy', 'hex': '#1B2A6B'},
    {'label': 'Red', 'hex': '#C2185B'},
    {'label': 'Green', 'hex': '#2E7D32'},
    {'label': 'Gold', 'hex': '#E8A020'},
    {'label': 'Purple', 'hex': '#6A1B9A'},
  ];

  Future<void> _addEvent() async {
    if (_titleController.text.trim().isEmpty ||
        _dateController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    setState(() => isLoading = true);

    final error = await widget.firestoreService.addEvent(
      title: _titleController.text.trim(),
      date: _dateController.text.trim(),
      location: _locationController.text.trim(),
      colorHex: selectedColor,
    );

    setState(() => isLoading = false);

    if (error == null) {
      _titleController.clear();
      _dateController.clear();
      _locationController.clear();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event added successfully!'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
    }
  }

  void _showAddEventSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Event',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kNavy,
              ),
            ),
            const SizedBox(height: 20),
            _sheetField(_titleController, 'Event Title', Icons.event),
            const SizedBox(height: 12),
            _sheetField(
              _dateController,
              'Date (e.g. April 10)',
              Icons.calendar_today,
            ),
            const SizedBox(height: 12),
            _sheetField(
              _locationController,
              'Location',
              Icons.location_on_outlined,
            ),
            const SizedBox(height: 16),
            const Text(
              'Color',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: kNavy,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: colorOptions.map((c) {
                final color = _hexToColor(c['hex']!);
                final isSelected = selectedColor == c['hex'];
                return GestureDetector(
                  onTap: () => setState(() => selectedColor = c['hex']!),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.black : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _addEvent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Add Event',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddEventSheet,
        backgroundColor: kNavy,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Event', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: widget.firestoreService.getEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kNavy));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 60,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No events yet',
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap + to add an event',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final color = _hexToColor(data['colorHex'] ?? '#1B2A6B');

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE8EAF0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.event,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${data['date']} • ${data['location']}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                      onPressed: () async {
                        await widget.firestoreService.deleteEvent(doc.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Event deleted')),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _sheetField(
    TextEditingController controller,
    String hint,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(icon, color: kNavy, size: 20),
        filled: true,
        fillColor: kBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}

// ─────────────────────────────────────────
// Mess Menu Tab
// ─────────────────────────────────────────
class _MessTab extends StatefulWidget {
  final FirestoreService firestoreService;
  const _MessTab({required this.firestoreService});

  @override
  State<_MessTab> createState() => _MessTabState();
}

class _MessTabState extends State<_MessTab> {
  final _lunchController = TextEditingController();
  final _dinnerController = TextEditingController();
  double lunchRating = 4.0;
  double dinnerRating = 4.0;
  bool isLoading = false;

  Future<void> _updateMenu() async {
    if (_lunchController.text.trim().isEmpty ||
        _dinnerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill both meals')));
      return;
    }

    setState(() => isLoading = true);

    final error = await widget.firestoreService.updateMessMenu(
      lunch: _lunchController.text.trim(),
      lunchRating: lunchRating,
      dinner: _dinnerController.text.trim(),
      dinnerRating: dinnerRating,
    );

    setState(() => isLoading = false);

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mess menu updated!'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current menu
          const Text(
            'Current Menu',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<DocumentSnapshot>(
            stream: widget.firestoreService.getMessMenu(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Text(
                  'No menu set yet',
                  style: TextStyle(color: Colors.grey),
                );
              }
              final data = snapshot.data!.data() as Map<String, dynamic>;
              return Column(
                children: [
                  _currentMealCard(
                    'Lunch',
                    data['lunch'] ?? '',
                    data['lunchRating'],
                  ),
                  const SizedBox(height: 10),
                  _currentMealCard(
                    'Dinner',
                    data['dinner'] ?? '',
                    data['dinnerRating'],
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          // Update menu
          const Text(
            'Update Today\'s Menu',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 16),

          _label('Lunch'),
          const SizedBox(height: 8),
          TextField(
            controller: _lunchController,
            decoration: _inputDecoration('e.g. Dal Tadka, Rice, Roti, Sabzi'),
          ),
          const SizedBox(height: 8),
          _ratingRow(
            'Lunch Rating',
            lunchRating,
            (val) => setState(() => lunchRating = val),
          ),

          const SizedBox(height: 20),

          _label('Dinner'),
          const SizedBox(height: 8),
          TextField(
            controller: _dinnerController,
            decoration: _inputDecoration('e.g. Rajma Chawal, Salad'),
          ),
          const SizedBox(height: 8),
          _ratingRow(
            'Dinner Rating',
            dinnerRating,
            (val) => setState(() => dinnerRating = val),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : _updateMenu,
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
                      'Update Menu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _currentMealCard(String meal, String menu, dynamic rating) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EAF0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.restaurant, color: kGold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  menu,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            children: [
              const Icon(Icons.star, color: kGold, size: 14),
              const SizedBox(width: 4),
              Text(
                rating?.toString() ?? '0',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: kGold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ratingRow(
    String label,
    double value,
    void Function(double) onChanged,
  ) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Expanded(
          child: Slider(
            value: value,
            min: 1,
            max: 5,
            divisions: 8,
            activeColor: kNavy,
            label: value.toStringAsFixed(1),
            onChanged: onChanged,
          ),
        ),
        Text(
          value.toStringAsFixed(1),
          style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy),
        ),
      ],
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

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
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
    );
  }
}

// ─────────────────────────────────────────
// Announcements Tab
// ─────────────────────────────────────────
class _AnnouncementsTab extends StatefulWidget {
  final FirestoreService firestoreService;
  const _AnnouncementsTab({required this.firestoreService});

  @override
  State<_AnnouncementsTab> createState() => _AnnouncementsTabState();
}

class _AnnouncementsTabState extends State<_AnnouncementsTab> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool isLoading = false;

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'New Announcement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kNavy,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'Title',
                filled: true,
                fillColor: kBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Announcement details...',
                filled: true,
                fillColor: kBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (_titleController.text.trim().isEmpty ||
                            _bodyController.text.trim().isEmpty)
                          return;

                        setState(() => isLoading = true);
                        await widget.firestoreService.addAnnouncement(
                          title: _titleController.text.trim(),
                          body: _bodyController.text.trim(),
                        );
                        setState(() => isLoading = false);
                        _titleController.clear();
                        _bodyController.clear();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Announcement posted!'),
                            backgroundColor: Color(0xFF2E7D32),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Post Announcement',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet,
        backgroundColor: kNavy,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Post', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: widget.firestoreService.getAnnouncements(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kNavy));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.campaign_outlined,
                    size: 60,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No announcements yet',
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final time = (data['createdAt'] as Timestamp?)?.toDate();

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE8EAF0)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: kNavy.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.campaign, color: kNavy, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data['body'] ?? '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          if (time != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '${time.day}/${time.month}/${time.year}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 18,
                      ),
                      onPressed: () async {
                        await widget.firestoreService.deleteAnnouncement(
                          doc.id,
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────
// Communities Admin Tab
// ─────────────────────────────────────────
class _CommunitiesAdminTab extends StatefulWidget {
  final FirestoreService firestoreService;
  const _CommunitiesAdminTab({required this.firestoreService});

  @override
  State<_CommunitiesAdminTab> createState() => _CommunitiesAdminTabState();
}

class _CommunitiesAdminTabState extends State<_CommunitiesAdminTab> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  bool isSeeding = false;

  // Initial communities to seed
  final List<Map<String, dynamic>> initialCommunities = [
    {
      'id': 'Clubs',
      'name': 'Clubs',
      'description': 'Hackathons, projects, internships',
      'type': 'open',
      'iconName': 'code',
      'colorHex': '#C2185B',
    },
    {
      'id': 'football',
      'name': 'Football?',
      'description': 'Weekly matches & tournaments',
      'type': 'open',
      'iconName': 'sports_soccer',
      'colorHex': '#2E7D32',
    },
    {
      'id': 'firstyearengineers',
      'name': 'First Year Engineers',
      'description': 'Survive first year together!',
      'type': 'open',
      'iconName': 'school',
      'colorHex': '#E8A020',
    },
    {
      'id': 'music',
      'name': 'Musicians',
      'description': 'Jam sessions & open mics',
      'type': 'open',
      'iconName': 'music_note',
      'colorHex': '#6A1B9A',
    },
    {
      'id': 'alumni_network',
      'name': 'MIT AOE Alumni Network',
      'description': 'Connect with seniors & alumni',
      'type': 'open',
      'iconName': 'people',
      'colorHex': '#1B2A6B',
    },
    {
      'id': 'placement_prep',
      'name': 'Placement Prep',
      'description': 'Interview tips, resume help',
      'type': 'open',
      'iconName': 'work_outline',
      'colorHex': '#2E7D32',
    },
    {
      'id': 'hostel',
      'name': 'Hostel',
      'description': 'Residents of Block hostel',
      'type': 'open',
      'iconName': 'home',
      'colorHex': '#1B2A6B',
    },
  ];

  String selectedIcon = 'code';
  String selectedColor = '#1B2A6B';
  bool isLoading = false;

  final List<Map<String, String>> iconOptions = [
    {'name': 'code', 'label': 'Code'},
    {'name': 'sports_soccer', 'label': 'Football'},
    {'name': 'music_note', 'label': 'Music'},
    {'name': 'school', 'label': 'School'},
    {'name': 'people', 'label': 'People'},
    {'name': 'work_outline', 'label': 'Work'},
    {'name': 'home', 'label': 'Home'},
    {'name': 'camera_alt', 'label': 'Photo'},
    {'name': 'fitness_center', 'label': 'Fitness'},
    {'name': 'book', 'label': 'Books'},
  ];

  final List<Map<String, String>> colorOptions = [
    {'label': 'Navy', 'hex': '#1B2A6B'},
    {'label': 'Red', 'hex': '#C2185B'},
    {'label': 'Green', 'hex': '#2E7D32'},
    {'label': 'Gold', 'hex': '#E8A020'},
    {'label': 'Purple', 'hex': '#6A1B9A'},
    {'label': 'Orange', 'hex': '#E65100'},
  ];

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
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
      default:
        return Icons.groups;
    }
  }

  void _showAddCommunitySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Community',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kNavy,
                  ),
                ),
                const SizedBox(height: 20),

                // Name
                const Text(
                  'Community Name',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: kNavy,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Photography Club',
                    filled: true,
                    fillColor: kBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Description
                const Text(
                  'Description',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: kNavy,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descController,
                  decoration: InputDecoration(
                    hintText: 'What is this community about?',
                    filled: true,
                    fillColor: kBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Icon picker
                const Text(
                  'Icon',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: kNavy,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: iconOptions.map((opt) {
                    final isSelected = selectedIcon == opt['name'];
                    return GestureDetector(
                      onTap: () =>
                          setSheetState(() => selectedIcon = opt['name']!),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isSelected ? kNavy : const Color(0xFFF5F6FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? kNavy : const Color(0xFFE8EAF0),
                          ),
                        ),
                        child: Icon(
                          _getIcon(opt['name']!),
                          color: isSelected ? Colors.white : kNavy,
                          size: 24,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // Color picker
                const Text(
                  'Color',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: kNavy,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: colorOptions.map((c) {
                    final color = _hexToColor(c['hex']!);
                    final isSelected = selectedColor == c['hex'];
                    return GestureDetector(
                      onTap: () =>
                          setSheetState(() => selectedColor = c['hex']!),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Colors.black
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (_nameController.text.trim().isEmpty ||
                                _descController.text.trim().isEmpty)
                              return;

                            setSheetState(() => isLoading = true);

                            final name = _nameController.text.trim();
                            final id = name
                                .toLowerCase()
                                .replaceAll(' ', '_')
                                .replaceAll(RegExp(r'[^a-z0-9_]'), '');

                            await widget.firestoreService.createCommunity(
                              id: id,
                              name: name,
                              description: _descController.text.trim(),
                              type: 'open',
                              iconName: selectedIcon,
                              colorHex: selectedColor,
                            );

                            setSheetState(() => isLoading = false);
                            _nameController.clear();
                            _descController.clear();
                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Community created!'),
                                backgroundColor: Color(0xFF2E7D32),
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kNavy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Create Community',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCommunitySheet,
        backgroundColor: kNavy,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Community',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Seed button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kGold.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'First Time Setup',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: kNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Seed initial communities to Firestore',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSeeding
                          ? null
                          : () async {
                              setState(() => isSeeding = true);
                              for (final c in initialCommunities) {
                                await widget.firestoreService.createCommunity(
                                  id: c['id'],
                                  name: c['name'],
                                  description: c['description'],
                                  type: c['type'],
                                  iconName: c['iconName'],
                                  colorHex: c['colorHex'],
                                );
                              }
                              setState(() => isSeeding = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Communities seeded successfully!',
                                  ),
                                  backgroundColor: Color(0xFF2E7D32),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isSeeding
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Seed Communities'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Communities list
            const Text(
              'All Communities',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 12),

            StreamBuilder<QuerySnapshot>(
              stream: widget.firestoreService.getAllCommunities(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No communities yet. Seed or create one!',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                return Column(
                  children: snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final color = _hexToColor(data['colorHex'] ?? '#1B2A6B');
                    final icon = _getIcon(data['iconName'] ?? 'code');
                    final isHometown = data['type'] == 'hometown';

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
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, color: color, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      data['name'] ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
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
                                        isHometown ? 'Hometown' : 'Open',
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
                                Text(
                                  '${data['memberCount'] ?? 0} members',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isHometown)
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('communities')
                                    .doc(doc.id)
                                    .delete();
                              },
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
// ─────────────────────────────────────────
// Faculty Admin Tab
// ─────────────────────────────────────────
class _FacultyAdminTab extends StatefulWidget {
  final FirestoreService firestoreService;
  const _FacultyAdminTab({required this.firestoreService});

  @override
  State<_FacultyAdminTab> createState() =>
      _FacultyAdminTabState();
}

class _FacultyAdminTabState extends State<_FacultyAdminTab> {
  // Building options matching campus guide
  final List<Map<String, dynamic>> buildings = [
    {
      'name': 'Design Building',
      'lat': 18.674753748624838,
      'lng': 73.89185499485143
    },
    {
      'name': 'A Wing',
      'lat': 18.67504837083603,
      'lng': 73.89229676858695
    },
    {
      'name': 'D Wing',
      'lat': 18.675053658922412,
      'lng': 73.89261573879207
    },
    {
      'name': 'H Wing',
      'lat': 18.675568868823728,
      'lng': 73.89242834379418
    },
    {
      'name': 'Workshop',
      'lat': 18.676350038856153,
      'lng': 73.8924210467135
    },
    {
      'name': 'E Wing',
      'lat': 18.675122845611778,
      'lng': 73.89211458238022
    },
    {
      'name': 'Canteen',
      'lat': 18.67397706745301,
      'lng': 73.89169004337231
    },
  ];

  final List<String> departments = [
    'Computer Engineering',
    'Software Engineering',
    'AI & ML',
    'Data Science',
    'Information Technology',
    'Electronics & Telecom',
    'Mechanical Engineering',
    'Civil Engineering',
    'Chemical Engineering',
    'MBA',
    'Physics',
    'Mathematics',
    'Other',
  ];

  void _showFacultySheet(BuildContext context,
      {String? docId, Map<String, dynamic>? existing}) {
    final nameController = TextEditingController(
        text: existing?['name'] ?? '');
    final cabinController = TextEditingController(
        text: existing?['cabin'] ?? '');
    final emailController = TextEditingController(
        text: existing?['email'] ?? '');

    String selectedDept = existing?['department'] ??
        departments.first;
    String selectedBuilding =
        existing?['building'] ?? buildings.first['name'];
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                    24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 20),

                Text(
                  docId != null
                      ? 'Edit Faculty'
                      : 'Add Faculty',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kNavy),
                ),
                const SizedBox(height: 20),

                // Name
                _sheetLabel('Full Name'),
                const SizedBox(height: 8),
                _sheetField(nameController,
                    'e.g. Dr. Rajesh Kumar'),

                const SizedBox(height: 16),

                // Department dropdown
                _sheetLabel('Department'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedDept,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: kBg,
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: departments
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d,
                                style: const TextStyle(
                                    fontSize: 14)),
                          ))
                      .toList(),
                  onChanged: (val) => setSheetState(
                      () => selectedDept = val!),
                ),

                const SizedBox(height: 16),

                // Cabin
                _sheetLabel('Cabin / Room Number'),
                const SizedBox(height: 8),
                _sheetField(cabinController,
                    'e.g. A Wing, Room 201'),

                const SizedBox(height: 16),

                // Building dropdown
                _sheetLabel('Building'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedBuilding,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: kBg,
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: buildings
                      .map((b) => DropdownMenuItem(
                            value: b['name'] as String,
                            child: Text(
                                b['name'] as String,
                                style: const TextStyle(
                                    fontSize: 14)),
                          ))
                      .toList(),
                  onChanged: (val) => setSheetState(
                      () => selectedBuilding = val!),
                ),

                const SizedBox(height: 16),

                // Email
                _sheetLabel('Email (optional)'),
                const SizedBox(height: 8),
                _sheetField(emailController,
                    'e.g. rajesh@mitaoe.ac.in'),

                const SizedBox(height: 24),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (nameController.text
                                    .trim()
                                    .isEmpty ||
                                cabinController.text
                                    .trim()
                                    .isEmpty) {
                              return;
                            }

                            setSheetState(
                                () => isLoading = true);

                            // Get coordinates from
                            // selected building
                            final buildingData =
                                buildings.firstWhere(
                              (b) =>
                                  b['name'] ==
                                  selectedBuilding,
                            );

                            String? error;
                            if (docId != null) {
                              error = await widget
                                  .firestoreService
                                  .updateFaculty(
                                docId: docId,
                                name: nameController.text
                                    .trim(),
                                department: selectedDept,
                                cabin: cabinController
                                    .text
                                    .trim(),
                                building: selectedBuilding,
                                email: emailController.text
                                    .trim(),
                                lat: buildingData['lat']
                                    as double,
                                lng: buildingData['lng']
                                    as double,
                              );
                            } else {
                              error = await widget
                                  .firestoreService
                                  .addFaculty(
                                name: nameController.text
                                    .trim(),
                                department: selectedDept,
                                cabin: cabinController
                                    .text
                                    .trim(),
                                building: selectedBuilding,
                                email: emailController.text
                                    .trim(),
                                lat: buildingData['lat']
                                    as double,
                                lng: buildingData['lng']
                                    as double,
                              );
                            }

                            setSheetState(
                                () => isLoading = false);

                            if (error == null) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(docId !=
                                          null
                                      ? 'Faculty updated!'
                                      : 'Faculty added!'),
                                  backgroundColor:
                                      const Color(
                                          0xFF2E7D32),
                                ),
                              );
                            }
                          },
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
                    child: isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : Text(
                            docId != null
                                ? 'Update Faculty'
                                : 'Add Faculty',
                            style: const TextStyle(
                                fontWeight:
                                    FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetLabel(String text) => Text(text,
      style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: kNavy));

  Widget _sheetField(
      TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: Colors.grey, fontSize: 14),
        filled: true,
        fillColor: kBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFacultySheet(context),
        backgroundColor: kNavy,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Faculty',
            style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: widget.firestoreService.getFaculty(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
                child:
                    CircularProgressIndicator(color: kNavy));
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline,
                      size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  const Text('No faculty added yet',
                      style: TextStyle(
                          color: Colors.grey, fontSize: 15)),
                  const SizedBox(height: 6),
                  const Text(
                      'Tap + to add faculty members',
                      style: TextStyle(
                          color: Colors.grey, fontSize: 13)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data =
                  doc.data() as Map<String, dynamic>;
              final name = data['name'] ?? '';
              final initial = name.isNotEmpty
                  ? name[0].toUpperCase()
                  : 'F';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFFE8EAF0)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: kNavy,
                      child: Text(initial,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color:
                                      Color(0xFF1A1A2E))),
                          Text(
                              data['department'] ?? '',
                              style: const TextStyle(
                                  color: kNavy,
                                  fontSize: 12,
                                  fontWeight:
                                      FontWeight.w500)),
                          Text(data['cabin'] ?? '',
                              style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12)),
                        ],
                      ),
                    ),

                    // Edit button
                    IconButton(
                      icon: const Icon(
                          Icons.edit_outlined,
                          color: kNavy,
                          size: 20),
                      onPressed: () => _showFacultySheet(
                        context,
                        docId: doc.id,
                        existing: data,
                      ),
                    ),

                    // Delete button
                    IconButton(
                      icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20),
                      onPressed: () async {
                        await widget.firestoreService
                            .deleteFaculty(doc.id);
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Faculty deleted')),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}