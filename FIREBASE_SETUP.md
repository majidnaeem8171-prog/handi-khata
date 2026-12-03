# Firebase Cloud Sync Setup Guide for Handi Khata

Handi Khata runs **offline-first** on SQLite by default. To enable multi-phone real-time synchronization across the 5 group members via Firebase Auth & Cloud Firestore:

## 1. Create a Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/) and create a project (e.g., `handi-khata-prod`).
2. Enable **Authentication** (Phone Sign-In or Email/Password for the 5 members).
3. Create a **Cloud Firestore** database in production mode.

## 2. Configure FlutterFire
Run the following commands in the project root (`d:\HANDI vala`):

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/firebase_options.dart` and places `google-services.json` inside `android/app/`.

## 3. Add Firebase Packages to `pubspec.yaml`
```yaml
dependencies:
  firebase_core: ^3.8.0
  firebase_auth: ^5.3.3
  cloud_firestore: ^5.5.0
```

And in `android/settings.gradle`, add the Google Services plugin:
```groovy
id "com.google.gms.google-services" version "4.4.2" apply false
```
And apply it in `android/app/build.gradle`:
```groovy
id "com.google.gms.google-services"
```

## 4. Deploy Security Rules
Deploy `firestore.rules` included in the project root:
```bash
firebase deploy --only firestore:rules
```

Add each of the 5 members' Firebase UIDs under:
`groups/handi_khata_shared_group_5/authorized_users/{uid}` with `{ "isActive": true, "memberId": "member_..." }`.

## 5. Implement `FirestoreSyncAdapter`
Implement `RemoteSyncAdapter` (defined in `lib/data/services/sync_service.dart`) using `FirebaseFirestore.instance` and pass it into `SyncService(repository, remoteAdapter: FirestoreSyncAdapter())` in `lib/main.dart`.
