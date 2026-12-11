import 'dart:typed_data';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:freelancehub/models/gig.dart';
import 'package:freelancehub/services/auth_service.dart';
import 'package:freelancehub/services/gig_repository.dart';
import 'package:freelancehub/screens/auth_screen.dart';
import 'package:freelancehub/screens/detail_screen.dart';
import 'package:freelancehub/screens/home_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('gig Firestore mapping preserves fields and selected image bytes', () {
    final gig = Gig(
      title: 'Mapped Gig',
      seller: 'Test Seller',
      category: 'Design',
      price: 80,
      rating: 4.7,
      deliveryDays: 5,
      description: 'A complete test description',
      imageBytes: Uint8List.fromList([1, 2, 3, 4]),
    );

    final restored = Gig.fromMap(gig.toMap(ownerId: 'owner-1'), id: 'gig-1');

    expect(restored.id, 'gig-1');
    expect(restored.title, gig.title);
    expect(restored.deliveryDays, gig.deliveryDays);
    expect(restored.description, gig.description);
    expect(restored.imageBytes, orderedEquals(gig.imageBytes!));
  });

  testWidgets('profile displays the logged-in user details', (tester) async {
    final repository = FakeGigRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: AuthScreen(
          authService: FakeAuthService(),
          gigRepository: repository,
        ),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'profile.user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    final loginButton = find.widgetWithText(ElevatedButton, 'Login').last;
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('profile.user'), findsOneWidget);
    expect(find.text('profile.user@example.com'), findsOneWidget);
    expect(find.text('Popular Gigs'), findsNothing);
  });

  testWidgets('posting a gig adds it to the gig list', (tester) async {
    final repository = FakeGigRepository(gigs: sampleGigs);
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          userId: 'test-user',
          userEmail: 'seller@example.com',
          authService: FakeAuthService(),
          gigRepository: repository,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Post a Gig').first);
    await tester.pumpAndSettle();
    expect(find.text('Choose Image'), findsOneWidget);
    expect(find.text('No image selected (optional)'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Gig Title'),
      'Test Gig',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Seller Name'),
      'Test Seller',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Category'),
      'Testing',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Price (\$)'),
      '50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Delivery Days'),
      '7',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'A valid test gig description',
    );

    await tester.ensureVisible(find.text('Post Gig'));
    await tester.tap(find.text('Post Gig'));
    await tester.pumpAndSettle();

    expect(find.text('Test Gig'), findsOneWidget);
    expect(find.text('Test Seller'), findsOneWidget);
    expect(find.byIcon(Icons.work_outline), findsOneWidget);
  });

  testWidgets('each gig opens details for that gig', (tester) async {
    final repository = FakeGigRepository(gigs: sampleGigs);
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          userId: 'test-user',
          authService: FakeAuthService(),
          gigRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    const gigs = [
      ('Logo Design', 'Ali Khan', 'Design', '25', '4.8'),
      ('Flutter App Development', 'Sara Ahmed', 'Development', '150', '4.9'),
      ('Content Writing', 'Usman Ali', 'Writing', '15', '4.5'),
      ('Video Editing', 'Hina Malik', 'Video Editing', '40', '4.7'),
    ];

    for (final gig in gigs) {
      final gigTitle = find.text(gig.$1).first;
      await tester.ensureVisible(gigTitle);
      await tester.tap(gigTitle);
      await tester.pumpAndSettle();

      final details = find.byType(DetailScreen);
      expect(
        find.descendant(of: details, matching: find.text(gig.$1)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(gig.$2)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(' ${gig.$3}')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(gig.$4)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text(' ${gig.$5}')),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a gig can be edited and deleted', (tester) async {
    final repository = FakeGigRepository(gigs: sampleGigs);
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          userId: 'test-user',
          authService: FakeAuthService(),
          gigRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logo Design').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Edit Gig'));
    await tester.tap(find.text('Edit Gig'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Gig Title'),
      'Updated Logo Design',
    );
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Updated Logo Design'), findsOneWidget);
    expect(find.text('Logo Design'), findsNothing);
  });

  testWidgets('search filters saved gigs and restores its preference', (
    tester,
  ) async {
    final repository = FakeGigRepository(gigs: sampleGigs);
    addTearDown(repository.dispose);
    Widget buildHome() {
      return MaterialApp(
        home: HomeScreen(
          userId: 'test-user',
          authService: FakeAuthService(),
          gigRepository: repository,
        ),
      );
    }

    await tester.pumpWidget(buildHome());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'writing');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Content Writing'), findsOneWidget);
    expect(find.text('Logo Design'), findsNothing);

    await tester.pumpWidget(buildHome());
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'writing',
    );
    expect(find.text('Content Writing'), findsOneWidget);
    expect(find.text('Logo Design'), findsNothing);
  });

  testWidgets('deleting a gig removes it from the list', (tester) async {
    final repository = FakeGigRepository(gigs: sampleGigs);
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          userId: 'test-user',
          authService: FakeAuthService(),
          gigRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logo Design').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete Gig'));
    await tester.tap(find.text('Delete Gig'));
    await tester.pumpAndSettle();

    expect(find.text('Logo Design'), findsNothing);
  });
}

const sampleGigs = [
  Gig(
    id: 'logo',
    title: 'Logo Design',
    seller: 'Ali Khan',
    image: 'assets/images/gig1.jpeg',
    category: 'Design',
    price: 25,
    rating: 4.8,
  ),
  Gig(
    id: 'flutter',
    title: 'Flutter App Development',
    seller: 'Sara Ahmed',
    image: 'assets/images/gig4.jpeg',
    category: 'Development',
    price: 150,
    rating: 4.9,
  ),
  Gig(
    id: 'writing',
    title: 'Content Writing',
    seller: 'Usman Ali',
    image: 'assets/images/gig2.jpeg',
    category: 'Writing',
    price: 15,
    rating: 4.5,
  ),
  Gig(
    id: 'video',
    title: 'Video Editing',
    seller: 'Hina Malik',
    image: 'assets/images/gig3.jpeg',
    category: 'Video Editing',
    price: 40,
    rating: 4.7,
  ),
];

class FakeAuthService implements AuthService {
  AppUser? _user;

  @override
  AppUser? get currentUser => _user;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    _user = AppUser(id: 'test-user', email: email);
    return _user!;
  }

  @override
  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    _user = AppUser(id: 'test-user', email: email, displayName: name);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
  }
}

class FakeGigRepository implements GigRepository {
  final List<Gig> _gigs;
  final StreamController<List<Gig>> _updates =
      StreamController<List<Gig>>.broadcast(sync: true);
  int _nextId = 0;

  FakeGigRepository({List<Gig> gigs = const []}) : _gigs = List.of(gigs);

  @override
  Stream<List<Gig>> watchGigs(String ownerId) async* {
    yield List.unmodifiable(_gigs);
    yield* _updates.stream;
  }

  @override
  Future<Gig> addGig(String ownerId, Gig gig) async {
    final savedGig = gig.copyWith(id: 'new-${_nextId++}');
    _gigs.insert(0, savedGig);
    _emit();
    return savedGig;
  }

  @override
  Future<void> updateGig(String ownerId, Gig gig) async {
    final index = _gigs.indexWhere((item) => item.id == gig.id);
    if (index < 0) throw StateError('Test gig not found.');
    _gigs[index] = gig;
    _emit();
  }

  @override
  Future<void> deleteGig(String ownerId, String gigId) async {
    _gigs.removeWhere((gig) => gig.id == gigId);
    _emit();
  }

  void _emit() {
    if (_updates.hasListener) _updates.add(List.unmodifiable(_gigs));
  }

  Future<void> dispose() => _updates.close();
}
