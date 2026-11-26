import 'package:get/get.dart';
import 'package:qr_code_scanner/data/repositories/auth_repository.dart';
import 'package:qr_code_scanner/presentation/viewmodels/auth_controller.dart';
import '../../core/network/api_client.dart';
import '../../data/repositories/qr_repository_impl.dart';
import '../../data/services/qr_api_service.dart';
import '../../domain/repositories/qr_repository.dart';
/**
 *  phone view in Admin UI 
 *  class wise top scorer
 *  attendance option in app activate it.
 *  test result should be editable
 *  List of students whoes fees are remaining
 *  Forget password option
 * 
 */
class QrBinding extends Bindings {
  @override
  void dependencies() {
    // API client
    Get.lazyPut(() => ApiClient());

    // API service
    Get.lazyPut(() => QrApiService(Get.find()));
    Get.put<AuthRepository>(AuthRepository(), permanent: true);
    // Get.put<AuthController>(
    //   // AuthController(Get.find<AuthRepository>()),
      
    //   permanent: true,
    // );
    Get.put<AuthController>(
  AuthController(),
  permanent: true,
);
    // Repository: bind abstract type to implementation
    Get.lazyPut<QrRepository>(() => QrRepositoryImpl(Get.find()));

//     Get.lazyPut<StudentRepository>(() => StudentRepository());
// Get.lazyPut<StudentController>(() => StudentController());
  }
}
