import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:get/get.dart';
import 'package:dreamz_tech/core/services/firebase_service.dart';
import 'package:dreamz_tech/core/services/shared_pref_service.dart';
import 'package:dreamz_tech/data/providers/auth_provider.dart';
import 'package:dreamz_tech/modules/auth/auth_controller.dart';

class MockAuthProvider extends Mock implements AuthProvider {}
class MockFirebaseService extends Mock implements FirebaseService {}
class MockSharedPrefService extends Mock implements SharedPrefService {}

void main() {
  late AuthController authController;
  late MockAuthProvider mockAuthProvider;
  late MockFirebaseService mockFirebaseService;
  late MockSharedPrefService mockSharedPrefService;

  setUpAll(() {
    Get.testMode = true; 
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() {
    mockAuthProvider = MockAuthProvider();
    mockFirebaseService = MockFirebaseService();
    mockSharedPrefService = MockSharedPrefService();

    authController = AuthController(
      mockAuthProvider,
      mockFirebaseService,
      mockSharedPrefService,
    );
  });

  group('AuthController Tests', () {
    test('Controller initial values are correct', () {
      expect(authController.isLoading.value, false);
      expect(authController.currentUser.value, '');
      expect(authController.lastLoginTime.value, isNull);
    });

    test('Session check restores user session state correctly', () async {
      final mockDate = DateTime.now().toIso8601String();
      when(() => mockSharedPrefService.getUserSession()).thenAnswer(
        (_) async => {'username': 'testuser', 'loginTime': mockDate},
      );

      authController.onInit();
      
      await Future.delayed(Duration.zero);
      
      expect(authController.currentUser.value, 'testuser');
      expect(authController.lastLoginTime.value, isNotNull);
      verify(() => mockSharedPrefService.getUserSession()).called(1);
    });

    test('Login with empty credentials fails gracefully without API call', () async {
      await authController.login('', '');
      
      expect(authController.isLoading.value, false);
      verifyNever(() => mockAuthProvider.login(any(), any()));
    });

    test('Successful login sets session, updates states, and logs activity', () async {
      when(() => mockAuthProvider.login('user', 'pass')).thenAnswer((_) async => {});
      when(() => mockSharedPrefService.saveUserSession(any(), any())).thenAnswer((_) async => {});
      when(() => mockFirebaseService.logActivity(
        username: any(named: 'username'),
        activityType: any(named: 'activityType'),
        loginTime: any(named: 'loginTime'),
      )).thenAnswer((_) async => {});

      await authController.login('user', 'pass');

      expect(authController.isLoading.value, false);
      expect(authController.currentUser.value, 'user');
      expect(authController.lastLoginTime.value, isNotNull);

      verify(() => mockAuthProvider.login('user', 'pass')).called(1);
      verify(() => mockSharedPrefService.saveUserSession('user', any())).called(1);
      verify(() => mockFirebaseService.logActivity(
        username: 'user',
        activityType: 'Login',
        loginTime: any(named: 'loginTime'),
      )).called(1);
    });

    test('Logout clears session and records Logout activity to Firebase', () async {
      authController.currentUser.value = 'testuser';
      authController.lastLoginTime.value = DateTime.now();

      when(() => mockFirebaseService.logActivity(
        username: any(named: 'username'),
        activityType: any(named: 'activityType'),
        loginTime: any(named: 'loginTime'),
        logoutTime: any(named: 'logoutTime'),
      )).thenAnswer((_) async => {});
      when(() => mockSharedPrefService.clearSession()).thenAnswer((_) async => {});

      await authController.logout();

      expect(authController.currentUser.value, '');
      expect(authController.lastLoginTime.value, isNull);

      verify(() => mockFirebaseService.logActivity(
        username: 'testuser',
        activityType: 'Logout',
        loginTime: any(named: 'loginTime'),
        logoutTime: any(named: 'logoutTime'),
      )).called(1);
      
      verify(() => mockSharedPrefService.clearSession()).called(1);
    });
  });
}
