# FreelanceHub

## Assignment 4 setup

1. In Firebase Console, enable **Email/Password** under Authentication and create a Cloud Firestore database.
2. Select your Firebase project with `firebase use --add`, then deploy the per-user rules with `firebase deploy --only firestore:rules`.
3. Keep `lib/firebase_options.dart` configured for the Firebase apps you run, then use `flutter pub get` and `flutter run`.
4. Create an account, post a gig, edit or delete it, and restart the app to verify that the Firestore data remains.
5. Use the search field to filter stored gigs; the last search is restored from SharedPreferences.

## Chosen project feature

- Freelancers can select a cover image for a gig while posting or editing it.
- The image is stored with that gig and shown in the list and details.
- Image selection is optional; gigs without an uploaded image use the default placeholder.
- Images are limited to 512 KB to fit safely within a Firestore document.
- This feature fits a freelance marketplace because visual examples help clients assess services.
