import 'package:flamingo/data/repositories/user_repository.dart';
import 'package:get/get.dart';



class InitialBindings extends Bindings{
  @override
  void dependencies() {
    Get.put<UserRepository>(
    UserRepository(),
    permanent: true,
  );
  }
  
}