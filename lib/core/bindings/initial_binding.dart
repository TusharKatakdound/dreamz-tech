import 'package:get/get.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';
import '../services/shared_pref_service.dart';
import '../../data/providers/auth_provider.dart';
import '../../modules/auth/auth_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiService(), permanent: true);
    Get.put(FirebaseService(), permanent: true);
    Get.put(SharedPrefService(), permanent: true);
    Get.put(AuthProvider(Get.find<ApiService>()), permanent: true);
    Get.put(
      AuthController(
        Get.find<AuthProvider>(),
        Get.find<FirebaseService>(),
        Get.find<SharedPrefService>(),
      ),
      permanent: true,
    );
  }
}
