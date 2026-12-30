import 'dart:io';

import 'package:absensi/app/data/helper/const.dart';
import 'package:absensi/app/modules/home/views/dialog_update_app.dart';
import 'package:absensi/app/modules/login/controllers/login_controller.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

final auth = Get.put(LoginController());

defaultSnackBar(context, message) {
  var snackBar = SnackBar(
    content: Text(message),
    // backgroundColor:
    //     status == "E" ? Colors.redAccent[700] : Colors.greenAccent[700],
    duration: const Duration(milliseconds: 2000),
  );

  // Find the ScaffoldMessenger in the widget tree
  // and use it to show a SnackBar.
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

showToast(message) {
  Fluttertoast.showToast(
    msg: message,
    // backgroundColor: Colors.grey[700],
    textColor: Colors.white,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    webBgColor: ' #979B999',
    timeInSecForIosWeb: 2,
    webPosition: 'center',
  );
}

dialogMsg(title, msg) {
  Get.defaultDialog(
    title: title,
    middleText: msg,
    confirmTextColor: Colors.white,
    textConfirm: 'Tutup',
    onConfirm: () => Get.back(),
    barrierDismissible: false,
  );
}

void dialogMsgScsUpd(code, msg) {
  Get.defaultDialog(
    title: code,
    middleText: msg,
    confirmTextColor: Colors.white,
    textConfirm: 'Tutup',
    onConfirm: () {
      Get.back();
      Get.back();
    },
    barrierDismissible: false,
  );
}

void dialogMsgCncl(code, msg) {
  Get.defaultDialog(
    title: code,
    middleText: msg,
    confirmTextColor: Colors.white,
    textCancel: 'Tutup',
    onCancel: () {
      homeC.selectedMenu(0);
      Future.delayed(const Duration(milliseconds: 300));
      Get.back();
    },
    barrierDismissible: false,
  );
}

void dialogMsgAbsen(code, msg) {
  Get.defaultDialog(
    title: code,
    middleText: msg,
    confirmTextColor: Colors.white,
    onConfirm: () {
      // Get.to(() => HomeView());
      homeC.selectedMenu(0);
      Future.delayed(const Duration(milliseconds: 300));
      Get.back();
      // Get.back();
      // Get.back();
      // Get.back();
    },
    barrierDismissible: false,
  );
}

void succesDialog({
  required BuildContext context,
  required String pageAbsen,
  required String desc,
  required DialogType type,
  required String title,
  required Function()? btnOkOnPress,
  required bool isDark,
}) {
  AwesomeDialog(
    context: context,
    animType: AnimType.scale,
    headerAnimationLoop: false,
    dialogType: type,
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
    title: title,
    desc: desc,
    dialogBackgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    btnOkOnPress: btnOkOnPress,
    btnOkIcon: Icons.check_circle,
    onDismissCallback: (type) {
      debugPrint('Dialog Dissmiss from callback $type');
    },
  ).show();
}

warningDialog(context, title, desc, bool isDark) {
  AwesomeDialog(
    context: context,
    animType: AnimType.scale,
    headerAnimationLoop: false,
    dialogType: DialogType.warning,
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
    title: title,
    desc: desc,
    dialogBackgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    btnOkOnPress: () {},
    btnOkIcon: Icons.cancel,
    btnOkText: 'Close',
    btnOkColor: Colors.yellowAccent[700],
    onDismissCallback: (type) {
      debugPrint('Dialog Dissmiss from callback $type');
    },
  ).show();
}

failedDialog(context, title, desc) {
  AwesomeDialog(
    context: context,
    animType: AnimType.scale,
    headerAnimationLoop: false,
    dialogType: DialogType.error,
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
    title: title,
    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        desc,
        textAlign: TextAlign.left,
        style: const TextStyle(fontSize: 13, height: 1.5),
      ),
    ),
    // desc: desc,
    btnOkOnPress: () {},
    btnOkIcon: Icons.cancel,
    btnOkText: 'Tutup',
    btnOkColor: Colors.redAccent[700],
    onDismissCallback: (type) {
      debugPrint('Dialog Dissmiss from callback $type');
    },
  ).show();
}

infoDialog(
  BuildContext context,
  String title,
  String desc,
  String confirmText,
  Function()? btnOkOnPress,
  bool isDark,
) {
  AwesomeDialog(
    context: context,
    animType: AnimType.scale,
    headerAnimationLoop: false,
    dialogType: DialogType.info,
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
    title: title,
    desc: desc,
    dialogBackgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    btnOkOnPress: btnOkOnPress,
    btnOkIcon: Icons.camera_front,
    btnOkText: confirmText,
    btnOkColor: mainColor,
    onDismissCallback: (type) {
      debugPrint('Dialog Dissmiss from callback $type');
    },
  ).show();
}

void promptDialog({
  required BuildContext context,
  required String desc,
  required String title,
  required Function()? btnOkOnPress,
  required bool isDark,
}) {
  AwesomeDialog(
    context: context,
    dialogType: DialogType.question,
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
    // onDismissCallback: (type) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text('Dismissed by $type'),
    //     ),
    //   );
    // },
    headerAnimationLoop: false,
    animType: AnimType.bottomSlide,
    title: title,
    desc: desc,
    dialogBackgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    btnCancelOnPress: () {},
    btnOkOnPress: btnOkOnPress,
    btnCancelColor: Colors.redAccent[700],
    btnCancelIcon: Icons.cancel,
    btnOkColor: Colors.blueAccent[700],
    btnOkIcon: Icons.check_circle_rounded,
  ).show();
}

Future<void> loadingDialog(msg, String? msg2, bool isDark) async {
  Get.defaultDialog(
    title: '',
    onWillPop: () async => false,
    backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    content: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Platform.isAndroid
              ? const CircularProgressIndicator()
              : const CupertinoActivityIndicator(),
          const SizedBox(height: 10),
          Text(msg),
          Text(msg2!),
        ],
      ),
    ),
    barrierDismissible: false,
  );
  await WidgetsBinding.instance.endOfFrame;
}

loadingWithIcon() {
  SmartDialog.showLoading(
    backDismiss: false,
    animationType: SmartAnimationType.scale,
    builder:
        (_) => Stack(
          alignment: Alignment.center,
          children: [
            Image.asset('assets/image/icon.png', height: 50, width: 50),
            // Lottie.asset('assets/image/loader.json', repeat: true)
            RotationTransition(
              alignment: Alignment.center,
              turns: auth.ctrAnimated,
              child: Image.asset(
                'assets/image/circle_loading.png',
                height: 80,
                width: 80,
              ),
            ),
          ],
        ),
  );
}

void closeLoading() {
  while (Get.isDialogOpen ?? false) {
    Get.back();
  }
}

void uploadDialog({
  required bool isDark,
  required int fileCount,
  required double totalSizeMB,
  required List<String> fileNames,
  required RxDouble progress,
}) {
  Get.dialog(
    PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        title: const Text('Uploading Files', textAlign: TextAlign.center),
        content: Obx(() {
          final percent = (progress.value * 100).toStringAsFixed(0);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: CircularProgressIndicator()),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  '$percent%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              LinearProgressIndicator(
                value: progress.value,
                minHeight: 10,
                borderRadius: BorderRadius.circular(10),
              ),

              const SizedBox(height: 20),

              // Informasi upload
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Jumlah file', style: TextStyle(fontSize: 13)),
                  Text(
                    '$fileCount file',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total ukuran', style: TextStyle(fontSize: 13)),
                  Text(
                    '${totalSizeMB.toStringAsFixed(2)} MB',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              const Divider(),

              const SizedBox(height: 8),

              const Text(
                'File yang diupload',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              ...fileNames.map(
                (name) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      name,
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.left,
                      softWrap: true,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    ),
    barrierDismissible: false,
  );
}
