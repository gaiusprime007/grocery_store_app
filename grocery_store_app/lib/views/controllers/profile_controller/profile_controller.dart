import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  // Formkegs
  final editProfileFormKey = GlobalKey<FormState>();

  final editFName = TextEditingController();
  final editLName = TextEditingController();
  final editEmail = TextEditingController();
  final editPhone = TextEditingController();
  final editAddress= TextEditingController();
  

  // TextEditingCOntrollers

  // Image handling controllers
  final selectedImage = Rxn<File>();
  final RxBool isUploadingPhoto = false.obs;
  final RxBool isEditable = false.obs;
}
