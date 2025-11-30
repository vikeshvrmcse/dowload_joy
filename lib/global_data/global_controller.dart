import 'package:get/get.dart';

class GlobalController extends GetxController{
  var showProgressBar=false.obs;
  void showLoader() {
    showProgressBar.value = true;
  }
  void hideLoader() {
    showProgressBar.value = false;
  }
}