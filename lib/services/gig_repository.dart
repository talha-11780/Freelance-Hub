import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gig.dart';

abstract interface class GigRepository {
  Stream<List<Gig>> watchGigs(String ownerId);

  Future<Gig> addGig(String ownerId, Gig gig);

  Future<void> updateGig(String ownerId, Gig gig);

  Future<void> deleteGig(String ownerId, String gigId);
}

class FirestoreGigRepository implements GigRepository {
  final FirebaseFirestore _firestore;

  FirestoreGigRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _gigs(String ownerId) {
    return _firestore.collection('users').doc(ownerId).collection('gigs');
  }

  @override
  Stream<List<Gig>> watchGigs(String ownerId) {
    return _gigs(ownerId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((document) => Gig.fromMap(document.data(), id: document.id))
          .toList(),
    );
  }

  @override
  Future<Gig> addGig(String ownerId, Gig gig) async {
    final document = _gigs(ownerId).doc();
    await document.set({
      ...gig.toMap(ownerId: ownerId),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return gig.copyWith(id: document.id);
  }

  @override
  Future<void> updateGig(String ownerId, Gig gig) {
    final id = gig.id;
    if (id == null) {
      throw ArgumentError.value(
        id,
        'gig.id',
        'An ID is required to update a gig.',
      );
    }
    return _gigs(ownerId).doc(id).update(gig.toMap(ownerId: ownerId));
  }

  @override
  Future<void> deleteGig(String ownerId, String gigId) {
    return _gigs(ownerId).doc(gigId).delete();
  }
}
