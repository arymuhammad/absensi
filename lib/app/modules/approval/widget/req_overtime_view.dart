import 'dart:io';
import 'dart:math' as math;

import 'package:absensi/app/data/helper/calendar_badge.dart';
import 'package:absensi/app/data/helper/const.dart';
import 'package:absensi/app/data/helper/convert_time.dart';
import 'package:absensi/app/modules/approval/widget/bottom_search_overtime.dart';
import 'package:absensi/app/modules/login/controllers/login_controller.dart';
import 'package:absensi/app/modules/shared/elevated_button.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icons_flutter/icons_flutter.dart';

import '../../../data/helper/app_colors.dart';
import '../../../data/helper/custom_fab_location.dart';
import '../../../data/helper/helper_ui.dart';
import '../../../data/helper/loading_platform.dart';
import '../../../services/service_api.dart';
import '../../home/controllers/home_controller.dart';
import '../../overtime/controllers/overtime_controller.dart';
import '../../shared/container_main_color.dart';

class ReqOvertimeView extends StatelessWidget {
  ReqOvertimeView({super.key});
  final ctrl = Get.find<OvertimeController>();
  final auth = Get.find<LoginController>();
  final homeC = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final view = View.of(context);
    final viewMedia = MediaQueryData.fromView(view);

    final keyboardHeight = viewMedia.viewInsets.bottom;
    final keyboardOpen = keyboardHeight > 0;

    final bottomPadding =
        keyboardOpen ? 8.0 : 68.0 + viewMedia.padding.bottom + 26.0;

    return Scaffold(
      body: CustomMaterialIndicator(
        onRefresh: () async {
          final userData = auth.logUser.value;
          await ctrl.getListOvertime(
            idUser: userData.id!,
            branchCode: userData.kodeCabang!,
            level: userData.level!,
            type: "",
            date1: ctrl.date1.text,
            date2: ctrl.date2.text,
            status: "pending",
          );
        },
        backgroundColor: Colors.white,
        indicatorBuilder: (context, controller) {
          return Padding(
            padding: const EdgeInsets.all(6.0),
            child:
                Platform.isAndroid
                    ? CircularProgressIndicator(
                      color: AppColors.itemsBackground,
                      value:
                          controller.state.isLoading
                              ? null
                              : math.min(controller.value, 1.0),
                    )
                    : const CupertinoActivityIndicator(),
          );
        },

        child: Obx(() {
          if (ctrl.isLoading.value) {
            return Center(child: platFormDevice());
          }
          final keyword = homeC.search.value.toLowerCase();

          final list =
              ctrl.filteredList.where((leave) {
                return (leave.name ?? '').toLowerCase().contains(keyword) ||
                    (leave.idUser ?? '').toLowerCase().contains(keyword) ||
                    (leave.branchName ?? '').toLowerCase().contains(keyword);
              }).toList();

          if (list.isEmpty) {
            return Padding(
              padding: EdgeInsets.only(
                left: 8,
                right: 8,
                bottom: bottomPadding,
              ),
              child: Card(
                color:
                    isDark
                        ? const Color(0xFF1E293B).withOpacity(0.78)
                        : Colors.white.withOpacity(0.82),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                    const Icon(Icons.inbox, size: 50, color: Colors.grey),
                    const SizedBox(height: 10),
                    const Center(child: Text('No overtime request')),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.only(left: 8, right: 8, bottom: bottomPadding),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              color:
                  isDark
                      ? const Color(0xFF1E293B).withOpacity(0.78)
                      : Colors.white.withOpacity(0.82),
              elevation: 4,
              child: ListView.builder(
                padding: const EdgeInsets.only(left: 6, right: 6),
                itemCount: list.length,
                physics: const AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final item = list[index];
                  // final date = DateTime.parse(item.initDate!);
                  // final status = item.status ?? 'pending';

                  final DateTime created = DateTime.parse(item.createdAt!);
                  final DateTime now = DateTime.now();

                  // Request aktif sampai tanggal 9 bulan berikutnya.
                  // Expired mulai tanggal 10.
                  final DateTime expiredAt = DateTime(
                    created.year,
                    created.month + 1,
                    10,
                  );

                  final bool isExpired = !now.isBefore(expiredAt);

                  final String itemStatus = item.status ?? 'pending';

                  // Hanya status pending yang bisa berubah menjadi expired.
                  final String status =
                      itemStatus == 'pending' && isExpired
                          ? 'expired'
                          : itemStatus;

                  final color = getStatusColor(status);

                  final duration = getDuration(
                    item.initDate ?? '',
                    item.start.to24Hour() ?? '',
                    item.endDate ?? '',
                    item.end.to24Hour() ?? '',
                  );

                  //==================================
                  return TweenAnimationBuilder(
                    duration: Duration(milliseconds: 300 + (index * 50)),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: Card(
                      color:
                          isDark
                              ? const Color(0xFF1E293B).withOpacity(0.78)
                              : Colors.white.withOpacity(0.82),
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// ðŸ”¹ AVATAR
                                Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundColor: color.withOpacity(.2),
                                      backgroundImage:
                                          item.photo != null &&
                                                  item.photo!.isNotEmpty
                                              ? NetworkImage(
                                                '${ServiceApi().baseUrl}${item.photo}',
                                              )
                                              : null,
                                      child:
                                          item.photo == null ||
                                                  item.photo!.isEmpty
                                              ? Text(
                                                item.name![0],
                                                style: TextStyle(
                                                  color: color,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              )
                                              : null,
                                    ),
                                    const SizedBox(height: 5),
                                    calendarBadge(
                                      startDate: DateTime.parse(item.initDate!),
                                      endDate: DateTime.parse(item.endDate!),
                                    ),
                                  ],
                                ),

                                const SizedBox(width: 5),

                                /// ðŸ”¹ CONTENT
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      /// ðŸ”¸ NAME + STATUS
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            item.name?.capitalize ?? '-',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),

                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: color.withOpacity(.1),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              status.toUpperCase(),
                                              style: TextStyle(
                                                color: color,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 5),

                                      /// ðŸ”¸ STORE LOC
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.store_mall_directory_rounded,
                                            size: 14,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            item.branchName?.capitalize ?? '-',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 5),

                                      /// ðŸ”¸ TIME
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.access_time,
                                            size: 14,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text('${item.start.to24Hour()} - ${item.end.to24Hour()}'),
                                        ],
                                      ),

                                      const SizedBox(height: 4),

                                      /// ðŸ”¸ DURATION
                                      Text(
                                        'Durasi: $duration',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.remark?.capitalize ?? '-',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      /// ðŸ”¸ CREATED AT
                                      const Text(
                                        'Diajukan pada',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(timeStamp(item.createdAt!)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            if (status == "pending")
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CsElevatedButton(
                                    color: red!,
                                    fontsize: 15,
                                    label: 'Reject',
                                    onPressed: () {
                                      final userData = auth.logUser.value;
                                      ctrl.reject(
                                        level: userData.level!,
                                        branchCode: userData.kodeCabang!,
                                        idUser: userData.id!,
                                        idOvt: item.id!,
                                        idUsrOvt: item.idUser!,
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 5),
                                  CsElevatedButton(
                                    color: green!,
                                    fontsize: 15,
                                    label: 'Accept',
                                    onPressed: () {
                                      final userData = auth.logUser.value;
                                      ctrl.accept(
                                        level: userData.level!,
                                        idUser: userData.id!,
                                        branchCode: userData.kodeCabang!,
                                        idOvt: item.id!,
                                        idUsrOvt: item.idUser!,
                                      );
                                    },
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }),
      ),
      floatingActionButtonLocation: const RaisedFabLocation(offsetY: 70),

      floatingActionButton: Builder(
        builder:
            (context) => Obx(
              () => AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (ctrl.isFabExpanded.value) ...[
                      // SEARCH FAB
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutBack,
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: child,
                            ),
                          );
                        },
                        child: ContainerMainColor(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          radius: 30,
                          child: FloatingActionButton(
                            heroTag: 'search_overtime',
                            backgroundColor: Colors.transparent,
                            onPressed: () {
                              final userData = auth.logUser.value;

                              bottomSearchOvertime(
                                context,
                                isDark,
                                userData,
                                ctrl,
                              );
                            },
                            child: Icon(
                              Icons.manage_search_outlined,
                              color: isDark ? Colors.blue : Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ADD FAB
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: child,
                            ),
                          );
                        },
                        child: ContainerMainColor(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          radius: 30,
                          child: FloatingActionButton(
                            heroTag: 'export_excel',
                            backgroundColor: Colors.transparent,
                            onPressed: () async {
                              await ctrl.exportOvertimeCsv();
                            },
                            child: Icon(
                              Typicons.export_icon,
                              color: isDark ? Colors.blue : Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],

                    // MAIN FAB
                    ContainerMainColor(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      radius: 30,
                      child: FloatingActionButton(
                        heroTag: 'main_fab',
                        backgroundColor: Colors.transparent,
                        onPressed: () {
                          ctrl.isFabExpanded.toggle();
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 600),
                          transitionBuilder: (child, animation) {
                            return RotationTransition(
                              turns: animation,
                              child: ScaleTransition(
                                scale: animation,
                                child: child,
                              ),
                            );
                          },
                          child: Icon(
                            ctrl.isFabExpanded.value ? Icons.close : Icons.menu,
                            key: ValueKey(ctrl.isFabExpanded.value),
                            color: isDark ? Colors.blue : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}
