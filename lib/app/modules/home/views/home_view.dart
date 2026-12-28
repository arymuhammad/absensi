import 'package:absensi/app/data/helper/app_colors.dart';
import 'package:absensi/app/data/helper/const.dart';
import 'package:absensi/app/modules/home/views/summary_absen.dart';
import 'package:absensi/app/modules/home/views/summary_absen_area.dart';
import 'package:absensi/app/modules/leave/controllers/leave_controller.dart';
import 'package:absensi/app/modules/shared/rounded_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../absen/controllers/absen_controller.dart';
import '../../adjust_presence/controllers/adjust_presence_controller.dart';
import '../../login/controllers/login_controller.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  HomeView({super.key});
  final auth = Get.find<LoginController>();
  final absenC = Get.find<AbsenController>();
  final adjCtrl = Get.put(AdjustPresenceController());
  final leaveC = Get.put(LeaveController());
  final homeC = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        // fit: StackFit.expand,
        children: [
          // Background image

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 400,
            child: Image.asset(
              isDark ? 'assets/image/bg-hd-drk.png' : 'assets/image/bg-hd.png',
              fit: BoxFit.fill,
            ),
          ),

          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 15.0,
                top: 45.0,
                right: 15.0,
              ),
              child: Obx(() {
                final listDataUser = auth.logUser.value;
                final firstName =
                    (listDataUser.nama ?? '')
                        .trim()
                        .split(RegExp(r'\s+'))
                        .where((e) => e.isNotEmpty)
                        .firstOrNull ??
                    'User';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${homeC.greeting.value}$firstName',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.contentColorWhite,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.waving_hand_rounded,
                              color: Colors.orange,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                // Get.to(
                                //   () => ProfilView(listDataUser: listDataUser!),
                                // );

                                homeC.selected.value = 4;
                              },
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.lightBlue,
                                    width: 1,
                                  ), // border putih tebal 4
                                ),
                                child: RoundedImage(
                                  height: 60,
                                  width: 60,
                                  foto: listDataUser.foto ?? '',
                                  name: listDataUser.nama ?? '-',
                                  headerProfile: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (listDataUser.levelUser ?? '-').capitalize ??
                                      '-',
                                  style: subtitleTextStyle.copyWith(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  (listDataUser.namaCabang ?? '-').capitalize ??
                                      '-',
                                  softWrap: true,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      height: 5,
                                      width: 5,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          100,
                                        ),
                                        color:
                                            !absenC.isOffline.value
                                                ? Colors.green
                                                : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      !absenC.isOffline.value
                                          ? 'Online'
                                          : 'Offline',

                                      softWrap: true,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            !absenC.isOffline.value
                                                ? Colors.green
                                                : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),

                        // ping widget
                      ],
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child:
                          listDataUser.visit == "1"
                              ? SummaryAbsenArea()
                              : SummaryAbsen(),
                    ),
                  ],
                );
              }),
            ),
          ),
          Positioned(
            top: 45,
            right: -5,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = MediaQuery.of(context).size.width;

                // ukuran responsif
                final double iconSize = screenWidth * 0.20; // ±28% layar

                return IgnorePointer(
                  child: Opacity(
                    opacity: 0.95,
                    child: Obx(
                      () => SizedBox(
                        height: iconSize,
                        width: iconSize,
                        child: homeC.icon.value,
                      ),
                    ),
                    //   width: iconSize,
                    //   height: iconSize,
                    //   fit: BoxFit.contain,
                    // ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
