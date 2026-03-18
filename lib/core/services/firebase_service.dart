import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/logger.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> logActivity({
    required String username,
    required String activityType,
    required DateTime loginTime,
    DateTime? logoutTime,
  }) async {
    try {
      final docData = {
        'username': username,
        'activity_type': activityType,
        'login_time': loginTime.toIso8601String(),
        'logout_time': logoutTime?.toIso8601String(),
        'timestamp': FieldValue.serverTimestamp(),
      };

      AppLogger.i('Logging activity to Firestore: $activityType for $username');
      await _firestore.collection('user_activity_logs').add(docData);
      AppLogger.i('Successfully logged to Firestore');
    } catch (e) {
      AppLogger.e('Error logging activity to Firestore: $e');
    }
  }

  Stream<QuerySnapshot> getActivityLogs() {
    return _firestore
        .collection('user_activity_logs')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
