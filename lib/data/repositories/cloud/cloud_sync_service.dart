/// Placeholder for future cloud sync (Firebase Auth + Cloud Firestore).
///
/// The UI only ever talks to the repository interfaces
/// ([TransactionRepository], [BudgetRepository], [GoalRepository]), so cloud
/// sync can be added without touching a single widget:
///
///  1. Add `firebase_core`, `firebase_auth`, `cloud_firestore` to pubspec.
///  2. Implement the repository interfaces against Firestore (or better:
///     keep Drift as the source of truth and have this service push/pull
///     changes in the background — offline-first stays intact).
///  3. Swap the implementation behind the Riverpod providers in
///     `lib/data/providers.dart`.
///
/// Nothing here is wired up yet by design.
abstract interface class CloudSyncService {
  Future<void> signIn();
  Future<void> signOut();

  /// Push local changes since the last sync, pull remote ones.
  Future<void> sync();

  bool get isSignedIn;
}

/// No-op implementation used until Firebase is wired in.
class NoopCloudSyncService implements CloudSyncService {
  @override
  Future<void> signIn() async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sync() async {}

  @override
  bool get isSignedIn => false;
}
