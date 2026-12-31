import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';

/// Client wrapper for LICENSIA HTTPS Callable Cloud Functions with graceful
/// fallback when running offline or before Firebase Functions are deployed.
class CloudFunctionsService {
  CloudFunctionsService._();

  static final CloudFunctionsService instance = CloudFunctionsService._();

  bool get isReady => Firebase.apps.isNotEmpty;

  FirebaseFunctions get _functions => FirebaseFunctions.instance;

  /// Invokes `calculateAssessmentImprovement` on Cloud Functions to compute
  /// verified improvement analytics from Firestore `results`.
  Future<Map<String, dynamic>?> calculateAssessmentImprovement(
    String uid,
  ) async {
    if (!isReady) return null;
    try {
      final callable =
          _functions.httpsCallable('calculateAssessmentImprovement');
      final response = await callable.call<Map<String, dynamic>>({'uid': uid});
      return Map<String, dynamic>.from(response.data);
    } catch (_) {
      return null;
    }
  }

  /// Invokes `getSmartRecommendations` on Cloud Functions for server-side
  /// lesson and practice recommendations synced across devices.
  Future<Map<String, dynamic>?> fetchCloudRecommendations(String uid) async {
    if (!isReady) return null;
    try {
      final callable = _functions.httpsCallable('getSmartRecommendations');
      final response = await callable.call<Map<String, dynamic>>({'uid': uid});
      return Map<String, dynamic>.from(response.data);
    } catch (_) {
      return null;
    }
  }

  /// Triggers an on-demand daily legal awareness tip digest for the learner.
  Future<Map<String, dynamic>?> requestDailyTipDigest({
    required String languageCode,
  }) async {
    if (!isReady) return null;
    try {
      final callable = _functions.httpsCallable('sendDailyTipDigest');
      final response = await callable.call<Map<String, dynamic>>({
        'language': languageCode,
      });
      return Map<String, dynamic>.from(response.data);
    } catch (_) {
      return null;
    }
  }
}
