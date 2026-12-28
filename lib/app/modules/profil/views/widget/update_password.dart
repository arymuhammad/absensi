import 'package:absensi/app/data/helper/app_colors.dart';
import 'package:absensi/app/services/service_api.dart';
import 'package:absensi/app/modules/add_pegawai/controllers/add_pegawai_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/helper/const.dart';
import '../../../shared/input_decoration.dart';

class UpdatePassword extends GetView {
  UpdatePassword({super.key});
  final pegawaiC = Get.find<AddPegawaiController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Update Password',
          style: titleTextStyle.copyWith(fontSize: 18),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        // iconTheme: const IconThemeData(color: Colors.black,),
        // centerTitle: true,
      ),
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // GLOBAL BACKGROUND
          Image.asset(
            isDark ? 'assets/image/bg-ctn-drk.png' : 'assets/image/bg-ctn.png',
            fit: BoxFit.cover,
          ),

          // BLUE HEADER
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 400,
            child: Image.asset(
              isDark ? 'assets/image/bg-hd-drk.png' : 'assets/image/bg-hd.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ListView(
              children: [
                const SizedBox(height: 20),
                Text(
                  'Found a user that matches the phone number ${Get.arguments["no_telp"]}',
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.contentColorWhite,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ClipOval(
                      child: Container(
                        height: 100,
                        width: 100,
                        decoration: const BoxDecoration(color: Colors.grey),
                        child:
                            Get.arguments["foto"] == ""
                                ? Image.network(
                                  "https://ui-avatars.com/api/?name=${Get.arguments["nama"]}",
                                  fit: BoxFit.cover,
                                )
                                : Image.network(
                                  "${ServiceApi().goBaseUrl}${Get.arguments["foto"]}",
                                  fit: BoxFit.cover,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Username : ${Get.arguments["username"]}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                Obx(
                  () => TextField(
                    obscureText: pegawaiC.isPassHide.value,
                    controller: pegawaiC.pass,
                    decoration: inputDecoration(
                      label: 'Type new password',
                      prefixIcon: Icons.lock_outline,
                      isDark: isDark,
                      context: context,
                      suffixIcon: InkWell(
                        onTap: () {
                          pegawaiC.isPassHide.value =
                              !pegawaiC.isPassHide.value;
                        },
                        child: Icon(
                          pegawaiC.isPassHide.value
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 80),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.mainGradient(
                        context: context,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueAccent.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        await pegawaiC.updatePassword(
                          context,
                          Get.arguments["id_user"],
                          Get.arguments["username"],
                          isDark,
                        );
                        //  Restart.restartApp();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        minimumSize: Size(Get.size.width / 2, 50),
                      ),
                      child: const Text(
                        'UPDATE',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.mainTextColor1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
