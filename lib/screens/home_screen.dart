import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'detail_screen.dart';
import 'post_gig_screen.dart';
import '../widgets/gig_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FreelanceHub',
    style: TextStyle(fontFamily: 'Pacifico', fontSize: 24)),
        actions: [
          IconButton(
            tooltip: 'Post a Gig',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PostGigScreen(),
                ),
              );
            },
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
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
  height: 200,
  width: double.infinity,
  child: Image.asset('assets/images/banner.jpeg', fit: BoxFit.cover),
),
       
            const Padding(
              padding: EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Popular Gigs',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),
            GigCard(
              title: 'Logo Design',
              seller: 'Ali Khan',
              image: 'assets/images/gig1.jpeg',
              price: 25,
              rating: 4.8,
              onTap: () => _openGigDetails(
                context,
                title: 'Logo Design',
                seller: 'Ali Khan',
                image: 'assets/images/gig1.jpeg',
                category: 'Design',
                price: 25,
                rating: 4.8,
              ),
            ),
            GigCard(
              title: 'Flutter App Development',
              seller: 'Sara Ahmed',
              image: 'assets/images/gig4.jpeg',
              price: 150,
              rating: 4.9,
              onTap: () => _openGigDetails(
                context,
                title: 'Flutter App Development',
                seller: 'Sara Ahmed',
                image: 'assets/images/gig4.jpeg',
                category: 'Development',
                price: 150,
                rating: 4.9,
              ),
            ),
            GigCard(
              title: 'Content Writing',
              seller: 'Usman Ali',
              image: 'assets/images/gig2.jpeg',
              price: 15,
              rating: 4.5,
              onTap: () => _openGigDetails(
                context,
                title: 'Content Writing',
                seller: 'Usman Ali',
                image: 'assets/images/gig2.jpeg',
                category: 'Writing',
                price: 15,
                rating: 4.5,
              ),
            ),
            GigCard(
              title: 'Video Editing',
              seller: 'Hina Malik',
              image: 'assets/images/gig3.jpeg',
              price: 40,
              rating: 4.7,
              onTap: () => _openGigDetails(
                context,
                title: 'Video Editing',
                seller: 'Hina Malik',
                image: 'assets/images/gig3.jpeg',
                category: 'Video Editing',
                price: 40,
                rating: 4.7,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openGigDetails(
    BuildContext context, {
    required String title,
    required String seller,
    required String image,
    required String category,
    required int price,
    required double rating,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          title: title,
          seller: seller,
          image: image,
          category: category,
          price: price,
          rating: rating,
        ),
      ),
    );
  }
}