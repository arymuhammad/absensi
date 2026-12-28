import 'dart:io';
import 'dart:ui';

import 'package:absensi/app/data/model/visit_model.dart';
import 'package:absensi/app/modules/absen/controllers/absen_controller.dart';
import 'package:absensi/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icons_flutter/icons_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../data/helper/app_colors.dart';
import '../../../../data/helper/const.dart';
import '../../../../data/helper/custom_dialog.dart';
import '../../../../data/helper/format_waktu.dart';
import '../../../../data/model/absen_model.dart';
import '../../../login/controllers/login_controller.dart';

class SummaryToday extends StatelessWidget {
  SummaryToday({super.key});

  final homeC = Get.find<HomeController>();
  final absenC = Get.find<AbsenController>();
  final logC = Get.find<LoginController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userData = auth.logUser.value;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.12 : 0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  height: userData.visit == "1" ? 170 : 168,
                  decoration: BoxDecoration(
                    color:
                        isDark
                            ? const Color(0xFF1E293B).withOpacity(0.78)
                            : Colors.white.withOpacity(0.82),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color:
                          isDark
                              ? Colors.white.withOpacity(0.10)
                              : Colors.white.withOpacity(0.85),
                      width: 1,
                    ),
                  ),
                  child: Obx(
                    // PERTAHANKAN seluruh isi Obx dan Column yang sekarang
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //
                        absenC.dataAbsen.isNotEmpty ||
                                absenC.dataVisit.isNotEmpty
                            ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Obx(
                                //   () =>
                                Expanded(
                                  flex: 1,
                                  child: _buildTimeCard(
                                    context: context,
                                    title: 'Check In',
                                    angle: -45,
                                    icon: Icons.arrow_circle_left,
                                    iconColor: AppColors.contentColorBlue,
                                    isLoading: absenC.isLoading.value,
                                    data: absenC.dataAbsen,
                                    dataVisit: absenC.dataVisit,
                                    isIn: true,
                                    visit: userData.visit!,
                                    isDark: isDark,
                                  ),
                                ),
                                // ),
                                const SizedBox(width: 10),
                                // Obx(
                                //   () =>
                                Expanded(
                                  flex: 1,
                                  child: _buildTimeCard(
                                    context: context,
                                    title: 'Check Out',
                                    angle: -70,
                                    icon: Icons.arrow_circle_right_rounded,
                                    iconColor: AppColors.contentColorRed,
                                    isLoading: absenC.isLoading.value,
                                    data: absenC.dataAbsen,
                                    dataVisit: absenC.dataVisit,
                                    isIn: false,
                                    visit: userData.visit!,
                                    isDark: isDark,
                                  ),
                                ),
                                // ),
                              ],
                            )
                            : Container(
                              height: 130, // tambahin dikit biar napas
                              width: Get.mediaQuery.size.width,
                              margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),

                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  /// IMAGE KANAN
                                  // Positioned(
                                  //   right: 5,
                                  //   top: 0,
                                  //   bottom: 40, // stop sebelum button
                                  //   child: Image.asset(
                                  //     'assets/image/bg_sts_home.png',
                                  //     width: 85,
                                  //     fit: BoxFit.contain,
                                  //   ),
                                  // ),

                                  /// TEXT
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Today's status",
                                        style: titleTextStyle.copyWith(
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Haven't Checked In yet",
                                        style: titleTextStyle.copyWith(
                                          fontSize: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      GestureDetector(
                                        onTap: () async {
                                          // CLEAR ALL SELECTED / INPUT FORM
                                          //====================================//

                                          absenC.isLoading.value = true;
                                          absenC.lokasi.value = "";
                                          absenC.stsAbsenSelected.value = "";
                                          absenC.optVisitSelected.value = "";
                                          absenC.selectedCabang.value = "";
                                          absenC.selectedCabangVisit.value = "";
                                          absenC.selectedShift.value = "";
                                          absenC.lat.value = "";
                                          absenC.long.value = "";
                                          //====================================//

                                          homeC.selectedMenu(2);

                                          // ðŸ”‘ VALIDASI STATUS ABSEN TERKINI (DB / SERVER)
                                          await absenC.refreshAbsen(userData);

                                          // â›” Jika masih wajib checkout, jangan lanjut ambil lokasi
                                          if (absenC
                                              .mustCheckoutYesterday
                                              .value) {
                                            showToast(
                                              'You must Check Out yesterday first',
                                            );
                                            return;
                                          }

                                          // ðŸ“ BARU ambil lokasi
                                          // loadingDialog(
                                          //   'Finding your location',
                                          //   '',
                                          // );
                                          absenC.selectedAreaCoverage.value =
                                              userData.areaCover!;
                                          await absenC.getLoc(userData);
                                          // Get.back();
                                        },
                                        child: Container(
                                          height: 40,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            gradient: AppColors.mainGradient(
                                              context: context,
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                            ),

                                            // color: AppColors.contentColorGreenAccent
                                            // image: const DecorationImage(
                                            //   image: AssetImage(
                                            //     'assets/image/bg_btn_ci.png',
                                            //   ),
                                            //   fit: BoxFit.cover,
                                            // ),
                                          ),
                                          alignment: Alignment.center,
                                          child: const Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.qr_code_scanner_rounded,
                                                  color: Colors.white,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  'CHECK IN NOW',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Image.asset(
                                    'assets/image/bg_sts_home.png',
                                    width: 90,
                                    fit: BoxFit.contain,
                                  ),

                                  /// âœ… BUTTON FIX DI BOTTOM
                                  // Align(
                                  //   alignment: Alignment.bottomCenter,
                                  //   child: Padding(
                                  //     padding: const EdgeInsets.fromLTRB(
                                  //       12,
                                  //       0,
                                  //       12,
                                  //       0,
                                  //     ),
                                  //     child: GestureDetector(
                                  //       onTap: () async {
                                  //         logC.selectedMenu(2);
                                  //         // ðŸ”‘ VALIDASI STATUS ABSEN TERKINI (DB / SERVER)
                                  //         await absenC.refreshAbsen(userData);

                                  //         // â›” Jika masih wajib checkout, jangan lanjut ambil lokasi
                                  //         if (absenC.mustCheckoutYesterday.value) {
                                  //           showToast(
                                  //             'You must Check Out yesterday first',
                                  //           );
                                  //           return;
                                  //         }

                                  //         // ðŸ“ BARU ambil lokasi
                                  //         // loadingDialog(
                                  //         //   'Finding your location',
                                  //         //   '',
                                  //         // );
                                  //         await absenC.getLoc(userData;
                                  //         // Get.back();
                                  //       },
                                  //       child: Container(
                                  //         height: 40,
                                  //         decoration: BoxDecoration(
                                  //           borderRadius: BorderRadius.circular(10),
                                  //           // color: AppColors.contentColorGreenAccent
                                  //           image: const DecorationImage(
                                  //             image: AssetImage(
                                  //               'assets/image/bg_btn_ci.png',
                                  //             ),
                                  //             fit: BoxFit.cover,
                                  //           ),
                                  //         ),
                                  //         alignment: Alignment.center,
                                  //         child: const Text(
                                  //           'CHECK IN NOW',
                                  //           style: TextStyle(
                                  //             color: Colors.white,
                                  //             fontWeight: FontWeight.bold,
                                  //             fontSize: 16,
                                  //           ),
                                  //         ),
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                ],
                              ),
                            ),

                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Visibility(
                                visible:
                                    userData.visit == "1" &&
                                            absenC.dataVisit.isNotEmpty
                                        ? true
                                        : false,
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Typicons.pin_outline,
                                          color: AppColors.contentColorBlue,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 5),
                                        // Obx(
                                        //   () =>
                                        Text(
                                          absenC.dataVisit.isNotEmpty &&
                                                  absenC
                                                          .dataVisit[0]
                                                          .namaCabang! !=
                                                      ""
                                              ? absenC
                                                  .dataVisit[0]
                                                  .namaCabang!
                                                  .capitalize!
                                              : '-',
                                          style: titleTextStyle.copyWith(
                                            color: Colors.grey,
                                          ),
                                          softWrap: true,
                                        ),
                                        // ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          Typicons.clock,
                                          color: AppColors.contentColorBlue,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 2),
                                        Obx(() {
                                          var diffHours = const Duration();
                                          if (absenC.dataVisit.isNotEmpty &&
                                              absenC.dataVisit[0].jamOut !=
                                                  "") {
                                            diffHours = DateTime.parse(
                                              '${absenC.dataVisit[0].tglVisit!} ${absenC.dataVisit[0].jamOut!}',
                                            ).difference(
                                              DateTime.parse(
                                                '${absenC.dataVisit[0].tglVisit!} ${absenC.dataVisit[0].jamIn!}',
                                              ),
                                            );
                                          } else {
                                            diffHours = const Duration();
                                          }
                                          return absenC.isLoading.value
                                              ? Platform.isAndroid
                                                  ? const SizedBox(
                                                    height: 17,
                                                    width: 17,
                                                    child:
                                                        CircularProgressIndicator(),
                                                  )
                                                  : const SizedBox(
                                                    height: 17,
                                                    width: 17,
                                                    child:
                                                        CupertinoActivityIndicator(),
                                                  )
                                              : Text(
                                                absenC.dataVisit.isNotEmpty &&
                                                        absenC
                                                                .dataVisit[0]
                                                                .jamIn! !=
                                                            ""
                                                    ? ' Total hour ${absenC.dataVisit[0].jamOut != "" ? diffHours.inHours : '0'}j ${absenC.dataVisit[0].jamOut != "" ? diffHours.inMinutes % 60 : '0'}m'
                                                    : '-:-',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.grey,
                                                  // color:
                                                  //     absenC.dataVisit.isNotEmpty &&
                                                  //             absenC
                                                  //                     .dataVisit[0]
                                                  //                     .jamIn! !=
                                                  //                 ""
                                                  //         ? green
                                                  //         : defaultColor,
                                                ),
                                              );
                                        }),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              Visibility(
                                visible: userData.visit != "1",
                                child:
                                    // Obx(
                                    //   () =>
                                    absenC.dataAbsen.isEmpty
                                        ? Container()
                                        : StreamBuilder<Duration>(
                                          stream: absenC.countdownToCheckout(
                                            DateFormat('HH:mm').parse(
                                              absenC
                                                  .dataAbsen[0]
                                                  .jamAbsenMasuk!,
                                            ),
                                          ),
                                          builder: (context, snapshot) {
                                            // â›” JIKA SUDAH CHECK OUT, JANGAN TAMPILKAN APA-APA
                                            final jamPulang =
                                                absenC
                                                    .dataAbsen[0]
                                                    .jamAbsenPulang;
                                            if (jamPulang != null &&
                                                jamPulang.isNotEmpty) {
                                              return const SizedBox(); // atau Text("Checked out")
                                            }

                                            if (snapshot.hasData) {
                                              final remaining = snapshot.data!;

                                              // âœ… WAKTU SUDAH HABIS & BELUM CHECKOUT
                                              if (remaining == Duration.zero) {
                                                return const Row(
                                                  children: [
                                                    Text(
                                                      'It`s time to Check Out',
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        color:
                                                            AppColors
                                                                .contentColorGreenAccent,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontFamily: 'Nunito',
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }

                                              // â³ MASIH COUNTDOWN
                                              return Row(
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .hourglass_bottom_rounded,
                                                    size: 20,
                                                    color: Colors.grey,
                                                  ),
                                                  const SizedBox(width: 2),
                                                  RichText(
                                                    text: TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: absenC
                                                              .formatDuration(
                                                                remaining,
                                                              ),
                                                          style: const TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                AppColors
                                                                    .contentColorRed,
                                                          ),
                                                        ),
                                                        const TextSpan(
                                                          text:
                                                              ' until you check out',
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontFamily:
                                                                'Nunito',
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }

                                            // â±ï¸ LOADING STREAM
                                            return const Row(
                                              children: [
                                                Text(
                                                  'counting time...',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontFamily: 'Nunito',
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                // ),
                              ),
                              const SizedBox(height: 3),
                              Visibility(
                                visible: absenC.dataAbsen.isNotEmpty,
                                child: Row(
                                  children: [
                                    const Icon(CupertinoIcons.clock, size: 19),
                                    const SizedBox(width: 3),
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'working hours: ',
                                            style: TextStyle(
                                              color:
                                                  isDark
                                                      ? Colors.grey
                                                      : AppColors
                                                          .itemsBackground,
                                              fontFamily: 'Nunito',
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                '${absenC.dataAbsen.isNotEmpty ? absenC.dataAbsen[0].jamMasuk : ''} - ${absenC.dataAbsen.isNotEmpty ? absenC.dataAbsen[0].jamPulang : ''}',
                                            style: TextStyle(
                                              color:
                                                  isDark
                                                      ? Colors.grey
                                                      : AppColors
                                                          .itemsBackground,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Nunito',
                                            ),
                                          ),
                                          // TextSpan(
                                          //   text:
                                          //       ' (${absenC.dataAbsen.isNotEmpty ? (absenC.dataAbsen[0].namaShift ?? '-') : ''})',
                                          //   style: TextStyle(
                                          //     color:
                                          //         isDark
                                          //             ? Colors.grey
                                          //             : AppColors.itemsBackground,
                                          //     fontWeight: FontWeight.bold,
                                          //     fontFamily: 'Nunito',
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Widget _buildTimeCard({
  required BuildContext context,
  required String title,
  required double angle,
  required IconData icon,
  required Color iconColor,
  required bool isLoading,
  List<Absen>? data,
  List<Visit>? dataVisit,
  required bool isIn,
  required String visit,
  required bool isDark,
}) {
  // Pilih list yang dipakai: jika data kosong atau null, pakai dataVisit
  // Tentukan data yang akan dipakai berdasarkan nilai visit
  final isVisitOne = (visit == "1");
  final effectiveData =
      isVisitOne
          ? null
          : (data != null && data.isNotEmpty
              ? data
              : null); // pakai data jika visit bukan 1
  final effectiveVisit =
      isVisitOne
          ? (dataVisit != null && dataVisit.isNotEmpty ? dataVisit : null)
          : null; // pakai dataVisit jika visit == "1"

  return Container(
    height: 108,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      // color: Colors.black,
    ),
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Transform.rotate(
                angle: angle,
                child: Icon(icon, size: 28, color: iconColor),
              ),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(3, 0, 3, 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color:
                          isIn
                              ? (effectiveData != null &&
                                      effectiveData[0].jamAbsenMasuk! != ""
                                  ? (FormatWaktu.formatJamMenit(
                                        jamMenit:
                                            effectiveData[0].jamAbsenMasuk!,
                                      ).isBefore(
                                        FormatWaktu.formatJamMenit(
                                          jamMenit: effectiveData[0].jamMasuk!,
                                        ),
                                      )
                                      ? green
                                      : FormatWaktu.formatJamMenit(
                                        jamMenit:
                                            effectiveData[0].jamAbsenMasuk!,
                                      ).isAtSameMomentAs(
                                        FormatWaktu.formatJamMenit(
                                          jamMenit: effectiveData[0].jamMasuk!,
                                        ),
                                      )
                                      ? green
                                      : red)
                                  : isDark
                                  ? const Color(0xFF1E293B).withOpacity(0.20)
                                  : Colors.white.withOpacity(0.01))
                              : (effectiveData != null &&
                                      (effectiveData[0].jamAbsenPulang ?? "")
                                          .isNotEmpty
                                  ? (FormatWaktu.formatJamMenit(
                                        jamMenit:
                                            effectiveData[0].jamAbsenPulang!,
                                      ).isBefore(
                                        FormatWaktu.formatJamMenit(
                                          jamMenit: effectiveData[0].jamPulang!,
                                        ),
                                      )
                                      ? red
                                      : FormatWaktu.formatJamMenit(
                                        jamMenit:
                                            effectiveData[0].jamAbsenPulang!,
                                      ).isAtSameMomentAs(
                                        FormatWaktu.formatJamMenit(
                                          jamMenit: effectiveData[0].jamPulang!,
                                        ),
                                      )
                                      ? green
                                      : yellow)
                                  : isDark
                                  ? const Color(0xFF1E293B).withOpacity(0.20)
                                  : Colors.white.withOpacity(0.01)),
                    ),
                    child: Text(
                      isIn
                          ? (effectiveData != null &&
                                  (effectiveData[0].jamAbsenMasuk ?? "")
                                      .isNotEmpty
                              ? (FormatWaktu.formatJamMenit(
                                    jamMenit: effectiveData[0].jamAbsenMasuk!,
                                  ).isBefore(
                                    FormatWaktu.formatJamMenit(
                                      jamMenit: effectiveData[0].jamMasuk!,
                                    ),
                                  )
                                  ? 'Early'
                                  : FormatWaktu.formatJamMenit(
                                    jamMenit: effectiveData[0].jamAbsenMasuk!,
                                  ).isAtSameMomentAs(
                                    FormatWaktu.formatJamMenit(
                                      jamMenit: effectiveData[0].jamMasuk!,
                                    ),
                                  )
                                  ? 'On Time'
                                  : 'Late')
                              : '')
                          : (effectiveData != null &&
                                  (effectiveData[0].jamAbsenPulang ?? "")
                                      .isNotEmpty
                              ? (FormatWaktu.formatJamMenit(
                                    jamMenit: effectiveData[0].jamAbsenPulang!,
                                  ).isBefore(
                                    FormatWaktu.formatJamMenit(
                                      jamMenit: effectiveData[0].jamPulang!,
                                    ),
                                  )
                                  ? 'Early'
                                  : FormatWaktu.formatJamMenit(
                                    jamMenit: effectiveData[0].jamAbsenPulang!,
                                  ).isAtSameMomentAs(
                                    FormatWaktu.formatJamMenit(
                                      jamMenit: effectiveData[0].jamPulang!,
                                    ),
                                  )
                                  ? 'On Time'
                                  : 'Overtime')
                              : ''),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          isLoading
              ? (Platform.isAndroid
                  ? const SizedBox(
                    height: 17,
                    width: 17,
                    child: CircularProgressIndicator(),
                  )
                  : const SizedBox(
                    height: 17,
                    width: 17,
                    child: CupertinoActivityIndicator(),
                  ))
              : Text(
                isIn
                    ? (effectiveData != null &&
                            (effectiveData[0].jamAbsenMasuk ?? "").isNotEmpty
                        ? effectiveData[0].jamAbsenMasuk!
                        : (effectiveVisit != null &&
                                effectiveVisit[0].visitIn != null &&
                                effectiveVisit[0].visitIn!.isNotEmpty
                            ? effectiveVisit[0].jamIn!
                            : '-:-'))
                    : (effectiveData != null &&
                            (effectiveData[0].jamAbsenPulang ?? "").isNotEmpty
                        ? effectiveData[0].jamAbsenPulang!
                        : (effectiveVisit != null &&
                                effectiveVisit[0].visitOut != null &&
                                effectiveVisit[0].visitOut!.isNotEmpty
                            ? effectiveVisit[0].jamOut!
                            : '-:-')),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
        ],
      ),
    ),
  );
}
