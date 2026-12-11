import 'package:flutter/material.dart';

import 'auth_screen.dart';
import 'detail_screen.dart';
import 'post_gig_screen.dart';
import '../widgets/gig_card.dart';
import '../models/gig.dart';

class HomeScreen extends StatefulWidget {
  final String? userName;
  final String? userEmail;

  const HomeScreen({super.key, this.userName, this.userEmail});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Gig> _gigs = [
    const Gig(
      title: 'Logo Design',
      seller: 'Ali Khan',
      image: 'assets/images/gig1.jpeg',
      category: 'Design',
      price: 25,
      rating: 4.8,
    ),
    const Gig(
      title: 'Flutter App Development',
      seller: 'Sara Ahmed',
      image: 'assets/images/gig4.jpeg',
      category: 'Development',
      price: 150,
      rating: 4.9,
    ),
    const Gig(
      title: 'Content Writing',
      seller: 'Usman Ali',
      image: 'assets/images/gig2.jpeg',
      category: 'Writing',
      price: 15,
      rating: 4.5,
    ),
    const Gig(
      title: 'Video Editing',
      seller: 'Hina Malik',
      image: 'assets/images/gig3.jpeg',
      category: 'Video Editing',
      price: 40,
      rating: 4.7,
    ),
  ];

  int _selectedIndex = 0;

  String get _displayName {
    final name = widget.userName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = widget.userEmail?.trim();
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Freelancer';
  }

  Future<void> _openPostGig() async {
    final result = await Navigator.push<Gig>(
      context,
      MaterialPageRoute(builder: (_) => const PostGigScreen()),
    );
    if (!mounted || result == null) return;
    setState(() => _gigs.insert(0, result));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${result.title} added')));
  }

  Future<void> _openGigDetails(Gig gig) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          gig: gig,
          title: gig.title,
          seller: gig.seller,
          image: gig.image,
          category: gig.category,
          price: gig.price,
          rating: gig.rating,
          onDelete: () {
            setState(() => _gigs.remove(gig));
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('${gig.title} deleted')));
          },
        ),
      ),
    );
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
          const Icon(Icons.search),
          IconButton(
            tooltip: 'Log out',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              );
            },
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 12),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'FreelanceHub',
                  style: TextStyle(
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
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: _selectedIndex == 2
          ? _buildProfile()
          : SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/banner.jpeg',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Popular Gigs',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _gigs.length,
                    itemBuilder: (context, index) {
                      final gig = _gigs[index];
                      return GigCard(
                        title: gig.title,
                        seller: gig.seller,
                        image: gig.image,
                        imageBytes: gig.imageBytes,
                        price: gig.price,
                        rating: gig.rating,
                        heroTag: 'gig-image-${gig.title}',
                        onTap: () => _openGigDetails(gig),
                      );
                    },
                  ),
                ],
              ),
            ),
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
