import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/gig.dart';
import '../services/auth_service.dart';
import '../services/gig_repository.dart';
import '../widgets/gig_card.dart';
import 'auth_screen.dart';
import 'detail_screen.dart';
import 'post_gig_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userId;
  final String? userName;
  final String? userEmail;
  final AuthService? authService;
  final GigRepository? gigRepository;

  const HomeScreen({
    super.key,
    required this.userId,
    this.userName,
    this.userEmail,
    this.authService,
    this.gigRepository,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AuthService _authService;
  late final GigRepository _gigRepository;
  late final TextEditingController _searchController;
  late Stream<List<Gig>> _gigsStream;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? FirebaseAuthService();
    _gigRepository = widget.gigRepository ?? FirestoreGigRepository();
    _searchController = TextEditingController();
    _gigsStream = _gigRepository.watchGigs(widget.userId);
    _loadSavedSearch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _displayName {
    final name = widget.userName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = widget.userEmail?.trim();
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Freelancer';
  }

  Future<void> _loadSavedSearch() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedSearch = preferences.getString(_searchPreferenceKey);
      if (!mounted || savedSearch == null) return;
      setState(() => _searchController.text = savedSearch);
    } on PlatformException {
      if (mounted) _showMessage('Could not load your saved search preference.');
    }
  }

  Future<void> _saveSearch(String search) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (search.trim().isEmpty) {
        await preferences.remove(_searchPreferenceKey);
      } else {
        await preferences.setString(_searchPreferenceKey, search.trim());
      }
    } on PlatformException {
      if (mounted) _showMessage('Could not save your search preference.');
    }
  }

  String get _searchPreferenceKey => 'last_gig_search_${widget.userId}';

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showFirebaseError(String action, FirebaseException error) {
    _showMessage(
      error.message ??
          'Could not $action. Check your connection and try again.',
    );
  }

  Future<void> _openPostGig({Gig? existingGig}) async {
    final result = await Navigator.push<Gig>(
      context,
      MaterialPageRoute(builder: (_) => PostGigScreen(gig: existingGig)),
    );
    if (!mounted || result == null) return;

    try {
      if (existingGig == null) {
        await _gigRepository.addGig(widget.userId, result);
      } else {
        await _gigRepository.updateGig(widget.userId, result);
      }
      if (!mounted) return;
      _showMessage(
        existingGig == null
            ? '${result.title} added'
            : '${result.title} updated',
      );
    } on FirebaseException catch (error) {
      _showFirebaseError(
        existingGig == null ? 'add the gig' : 'update the gig',
        error,
      );
    } on ArgumentError catch (error) {
      _showMessage(error.message?.toString() ?? 'The gig data is invalid.');
    }
  }

  Future<void> _editGig(Gig gig) async {
    final updatedGig = await Navigator.push<Gig>(
      context,
      MaterialPageRoute(builder: (_) => PostGigScreen(gig: gig)),
    );
    if (!mounted || updatedGig == null) return;

    try {
      await _gigRepository.updateGig(widget.userId, updatedGig);
      if (!mounted) return;
      Navigator.pop(context);
      _showMessage('${updatedGig.title} updated');
    } on FirebaseException catch (error) {
      _showFirebaseError('update the gig', error);
    } on ArgumentError catch (error) {
      _showMessage(error.message?.toString() ?? 'The gig data is invalid.');
    }
  }

  Future<void> _deleteGig(Gig gig) {
    final id = gig.id;
    if (id == null) {
      throw StateError('Cannot delete a gig without a saved document ID.');
    }
    return _gigRepository.deleteGig(widget.userId, id);
  }

  Future<void> _openGigDetails(Gig gig) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          gig: gig,
          onEdit: () => _editGig(gig),
          onDelete: () => _deleteGig(gig),
        ),
      ),
    );
  }

  Future<void> _logOut() async {
    try {
      await _authService.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => AuthScreen(
            authService: _authService,
            gigRepository: _gigRepository,
          ),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      _showMessage(error.message ?? 'Could not log out. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FreelanceHub',
          style: TextStyle(fontFamily: 'Pacifico', fontSize: 24),
        ),
        actions: [
          IconButton(
            tooltip: 'Post a Gig',
            onPressed: _openPostGig,
            icon: const Icon(Icons.add_circle_outline),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Log out',
            onPressed: _logOut,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 12),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.teal),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  _displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                setState(() => _selectedIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text('Post a Gig'),
              onTap: () {
                Navigator.pop(context);
                _openPostGig();
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                setState(() => _selectedIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: _logOut,
            ),
          ],
        ),
      ),
      body: _selectedIndex == 2 ? _buildProfile() : _buildGigList(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index == 1) {
            _openPostGig();
            return;
          }
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.add_circle), label: 'Post'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildGigList() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Image.asset('assets/images/banner.jpeg', fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search gigs',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                    _saveSearch('');
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
  setState(() {});
  _saveSearch(value);
},
              onSubmitted: _saveSearch,
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Popular Gigs',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          StreamBuilder<List<Gig>>(
            stream: _gigsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return _buildListMessage(
                  'Could not load gigs. Check your connection and try again.',
                  action: TextButton(
                    onPressed: () => setState(
                      () =>
                          _gigsStream = _gigRepository.watchGigs(widget.userId),
                    ),
                    child: const Text('Retry'),
                  ),
                );
              }

              final query = _searchController.text.trim().toLowerCase();
              final gigs = (snapshot.data ?? const <Gig>[]).where((gig) {
                return query.isEmpty ||
                    gig.title.toLowerCase().contains(query) ||
                    gig.seller.toLowerCase().contains(query) ||
                    gig.category.toLowerCase().contains(query) ||
                    gig.description.toLowerCase().contains(query);
              }).toList();

              if (gigs.isEmpty) {
                return _buildListMessage(
                  query.isEmpty
                      ? 'No gigs yet. Post your first gig to get started.'
                      : 'No gigs match "$query". Try another search.',
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: gigs.length,
                itemBuilder: (context, index) {
                  final gig = gigs[index];
                  return GigCard(
                    title: gig.title,
                    seller: gig.seller,
                    image: gig.image,
                    imageBytes: gig.imageBytes,
                    price: gig.price,
                    rating: gig.rating,
                    heroTag: gig.id == null ? null : 'gig-image-${gig.id}',
                    onTap: () => _openGigDetails(gig),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildListMessage(String message, {Widget? action}) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.work_outline, size: 40, color: Colors.teal),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    );
  }

  Widget _buildProfile() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 42,
                  child: Icon(Icons.person, size: 48),
                ),
                const SizedBox(height: 16),
                Text(
                  _displayName,
                  key: const Key('profile-name'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.userEmail?.trim().isNotEmpty == true
                      ? widget.userEmail!.trim()
                      : 'No email provided',
                  key: const Key('profile-email'),
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.work_outline),
                  title: Text('Freelancer account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
