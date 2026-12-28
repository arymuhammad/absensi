import 'dart:io';
import 'dart:math' as math;

import 'package:absensi/app/data/helper/const.dart';
import 'package:absensi/app/data/helper/helper_ui.dart';
import 'package:absensi/app/modules/approval/widget/bottom_search_live.dart';
import 'package:absensi/app/modules/shared/elevated_button.dart';
import 'package:absensi/app/services/service_api.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:expansion_tile_group/expansion_tile_group.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:signature/signature.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/helper/app_colors.dart';
import '../../../data/helper/custom_dialog.dart';
import '../../../data/helper/custom_fab_location.dart';
import '../../../data/helper/format_waktu.dart';
import '../../../data/helper/loading_platform.dart';
import '../../../data/model/login_model.dart';
import '../../home/controllers/home_controller.dart';
import '../../login/controllers/login_controller.dart';
import '../../leave/controllers/leave_controller.dart';
import '../../shared/container_main_color.dart';

class RequestLeaveView extends GetView<LeaveController> {
  RequestLeaveView({super.key});

  final auth = Get.find<LoginController>();
  final leaveC = Get.find<LeaveController>();
  final homeC = Get.find<HomeController>();
  final levelUser = ['1', '17', '18', '39'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Ambil inset langsung dari FlutterView
    final view = View.of(context);
    final viewMedia = MediaQueryData.fromView(view);

    final keyboardHeight = viewMedia.viewInsets.bottom;
    final keyboardOpen = keyboardHeight > 0;

    final bottomPadding =
        keyboardOpen ? 8.0 : 68.0 + viewMedia.padding.bottom + 26.0;

    return Scaffold(
      body: Stack(
        children: [
          CustomMaterialIndicator(
            onRefresh: () async {
              final userData = auth.logUser.value;

              var param = {
                "type": "get_pending_req_leave",
                "accept": leaveC.selectedStatus.value,
                "kode_cabang": userData.kodeCabang!,
                "id_user": userData.id!,
                "level": userData.level!,
                "parent_id": userData.parentId!,
              };
              // print(param);
              await leaveC.getLeaveReq(param);
              showToast('Page Refreshed');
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
              final keyword = homeC.search.value.toLowerCase();

              final filteredList =
                  leaveC.listLeaveReq.where((leave) {
                    return (leave.nama ?? '').toLowerCase().contains(keyword) ||
                        (leave.idUser ?? '').toLowerCase().contains(keyword) ||
                        (leave.namaCabang ?? '').toLowerCase().contains(
                          keyword,
                        ) ||
                        (leave.jenisCuti ?? '').toLowerCase().contains(keyword);
                  }).toList();

              if (leaveC.isLoading.value) {
                return Center(child: platFormDevice());
              }

              if (filteredList.isEmpty) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: 10,
                    right: 10,
                    bottom: bottomPadding,
                  ),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color:
                        isDark
                            ? const Color(0xFF1E293B).withValues(alpha: 0.78)
                            : Colors.white.withValues(alpha: 0.82),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.2,
                        ),
                        const Icon(Icons.inbox, size: 50, color: Colors.grey),
                        const SizedBox(height: 10),
                        const Center(child: Text('No leave request')),
                      ],
                    ),
                  ),
                );
              }

              return Padding(
                padding: EdgeInsets.only(
                  left: 10,
                  right: 10,
                  bottom: bottomPadding,
                ),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color:
                      isDark
                          ? const Color(0xFF1E293B).withValues(alpha: 0.78)
                          : Colors.white.withValues(alpha: 0.82),
                  elevation: 4,
                  child: ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 8, right: 8),
                        child: ExpansionTileGroup(
                          toggleType: ToggleType.expandOnlyCurrent,
                          spaceBetweenItem: 5,
                          children: List.generate(filteredList.length, (i) {
                            final userData = auth.logUser.value;
                            final leave = filteredList[i];

                            final DateTime created = DateTime.parse(
                              leave.tglBuat!,
                            );
                            final DateTime now = DateTime.now();

                            /// Tambah 1 bulan kalender, menyesuaikan jumlah hari dalam bulan.
                            final DateTime nextMonth = DateTime(
                              created.year,
                              created.month + 1,
                              1,
                            );

                            final int lastDay =
                                DateTime(
                                  nextMonth.year,
                                  nextMonth.month + 1,
                                  0,
                                ).day;

                            final DateTime oneMonthLater = DateTime(
                              nextMonth.year,
                              nextMonth.month,
                              created.day > lastDay ? lastDay : created.day,
                            );

                            // Tambah 10 hari.
                            final DateTime expiredAt = oneMonthLater.add(
                              const Duration(days: 10),
                            );

                            final bool isExpired = !now.isBefore(expiredAt);

                            final String itemStatus = leave.status ?? 'pending';

                            // Hanya status pending yang bisa berubah menjadi expired.
                            final String status =
                                itemStatus == 'pending' && isExpired
                                    ? 'expired'
                                    : itemStatus;

                            final color = getStatusColor(status);

                            return ExpansionTileItem(
                              key: Key(
                                'leave_tile_$i',
                              ), // key unik per item penting!
                              controlAffinity: ListTileControlAffinity.trailing,
                              tilePadding: const EdgeInsets.fromLTRB(
                                8,
                                2,
                                8,
                                2,
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                8,
                                2,
                                8,
                                2,
                              ),
                              isHasBottomBorder: true,
                              isHasTopBorder: true,
                              isHasLeftBorder: true,
                              isHasRightBorder: true,
                              borderRadius: BorderRadius.circular(5),
                              backgroundColor:
                                  isDark
                                      ? Theme.of(context).cardColor
                                      : Colors.white,
                              title: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        leave.nama!.capitalize!.length > 20
                                            ? '${leave.nama!.capitalize!.substring(0, 17)}...'
                                            : leave.nama!.capitalize!,
                                        style: titleTextStyle.copyWith(
                                          fontSize: 16,
                                        ),
                                      ),
                                      const Text(' - '),
                                      Text(
                                        leave.idUser!,
                                        style: subtitleTextStyle.copyWith(
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    leave.namaLevel!.capitalize!,
                                    style: subtitleTextStyle.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    leave.namaCabang?.capitalize ?? '-',
                                    style: subtitleTextStyle.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),

                                  const SizedBox(height: 6),
                                  Text(
                                    leave.jenisCuti!,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color:
                                          isDark ? Colors.grey : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: .1),
                                  borderRadius: BorderRadius.circular(20),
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
                              children: [
                                const SizedBox(height: 15),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text:
                                            'Saya yang bertanda tangan dibawah ini:\n',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Nama    : ',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${leave.nama?.capitalize ?? '-'}\n',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Jabatan : ',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${leave.namaLevel?.capitalize ?? '-'}\n\n',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            'Hendak mengajukan ${leave.jenisCuti == 'Replacement Off' ? '' : 'Permohonan Cuti '}',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: leave.jenisCuti,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '\nuntuk jangka waktu ',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${DateTime.parse(leave.tgl2!).difference(DateTime.parse(leave.tgl1!)).inDays + 1} hari,',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' terhitung dari ',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: FormatWaktu.formatIndo(
                                          tanggal: DateTime.parse(leave.tgl1!),
                                        ),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' sampai ',
                                        style: TextStyle(
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: FormatWaktu.formatIndo(
                                          tanggal: DateTime.parse(leave.tgl2!),
                                        ),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color:
                                              isDark
                                                  ? Colors.grey
                                                  : Colors.black,
                                        ),
                                      ),
                                    ],
                                    style: const TextStyle(
                                      color: Colors.black,
                                    ), // default style
                                  ),
                                ),

                                const SizedBox(height: 10),
                                Visibility(
                                  visible: leave.jenisCuti != 'Replacement Off',
                                  child: Column(
                                    children: [
                                      const Text(
                                        'Alasan cuti:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(leave.alasan!),
                                      const SizedBox(height: 10),
                                    ],
                                  ),
                                ),
                                Text(
                                  leave.jenisCuti == 'Replacement Off' ? 'Alamat:' : 'Alamat selama cuti:',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(leave.alamat!),
                                const SizedBox(height: 10),
                                const Text(
                                  'Telp:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(leave.telp!),
                                const SizedBox(height: 10),
                                const Text(
                                  'File terlampir',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                leave.attachFile == null ||
                                        leave.attachFile!.trim().isEmpty
                                    ? const Text('-')
                                    : InkWell(
                                      onTap: () {
                                        final files = parseLampiran(
                                          leave.attachFile,
                                        );
                                        if (files.isEmpty) {
                                          showToast("Tidak ada lampiran");
                                          return;
                                        }
                                        showDialog(
                                          context: context,
                                          builder:
                                              (_) => Dialog(
                                                backgroundColor: Colors.black,
                                                insetPadding: EdgeInsets.zero,
                                                child: Stack(
                                                  children: [
                                                    PageView.builder(
                                                      itemCount: files.length,
                                                      itemBuilder: (
                                                        context,
                                                        index,
                                                      ) {
                                                        // print(
                                                        //   '${ServiceApi().baseUrl}${files[index]}',
                                                        // );
                                                        return PhotoView(
                                                          imageProvider:
                                                              NetworkImage(
                                                                '${ServiceApi().baseUrl}${files[index]}',
                                                              ),
                                                          backgroundDecoration:
                                                              const BoxDecoration(
                                                                color:
                                                                    Colors
                                                                        .black,
                                                              ),
                                                          errorBuilder: (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) {
                                                            return const Center(
                                                              child: Text(
                                                                'Gagal memuat lampiran',
                                                                style: TextStyle(
                                                                  color:
                                                                      Colors
                                                                          .white,
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ),

                                                    Positioned(
                                                      top: 35,
                                                      right: 20,
                                                      child: CircleAvatar(
                                                        backgroundColor:
                                                            Colors.black54,
                                                        child: IconButton(
                                                          icon: const Icon(
                                                            Icons.close,
                                                            color: Colors.white,
                                                          ),
                                                          onPressed:
                                                              () => Get.back(),
                                                        ),
                                                      ),
                                                    ),

                                                    if (files.length > 1)
                                                      Positioned(
                                                        bottom: 20,
                                                        left: 0,
                                                        right: 0,
                                                        child: Center(
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      12,
                                                                  vertical: 6,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  Colors
                                                                      .black54,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    20,
                                                                  ),
                                                            ),
                                                            child: Text(
                                                              'Geser untuk melihat ${files.length} lampiran',
                                                              style: const TextStyle(
                                                                color:
                                                                    Colors
                                                                        .white,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                        );
                                      },
                                      child: Text(
                                        leave.attachFile!.contains(',')
                                            ? 'Show ${leave.attachFile!.split(',').length} Files'
                                            : 'Show File',
                                        style: const TextStyle(
                                          color: Colors.blue,
                                        ),
                                      ),
                                    ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Diajukan pada',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  FormatWaktu.formatIndoWithTimeStamp(
                                    tanggal: DateTime.parse(leave.tglBuat!),
                                  ),
                                ),
                                const SizedBox(height: 10),

                                if (status == "pending")
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      CsElevatedButton(
                                        label: 'Reject',
                                        color: red!,
                                        fontsize: 15,
                                        onPressed: () {
                                          // final userData = auth.logUser.value;
                                          promptDialog(
                                            context: context,
                                            title: 'Confirm',
                                            desc: 'Reject this request?',
                                            btnOkOnPress: () async {
                                              var param = {
                                                "type": "reject",
                                                "uid": leave.uid!,
                                                "level": userData.level,
                                                "acc_name": userData.nama,
                                                "sign": "reject",
                                                "date": leave.tgl1,
                                                "alasan_cuti":
                                                    leave.alasan ?? '',
                                              };
                                              await ServiceApi().reqLeave(
                                                param,
                                              );
                                              var reload = {
                                                "type": "get_pending_req_leave",
                                                "accept":
                                                    leaveC.selectedStatus.value,
                                                "kode_cabang":
                                                    userData.kodeCabang!,
                                                "id_user": userData.id!,
                                                "level": userData.level!,
                                                "parent_id": userData.parentId!,
                                              };
                                              leaveC.isLoading.value = true;
                                              leaveC.getLeaveReq(reload);
                                            },
                                            isDark: isDark,
                                          );
                                        },
                                        size: const Size(double.infinity, 30),
                                      ),
                                      const SizedBox(width: 5),
                                      CsElevatedButton(
                                        label: 'Approve',
                                        color:
                                            AppColors.contentColorGreenAccent,
                                        fontsize: 15,
                                        onPressed: () {
                                          final userData = auth.logUser.value;
                                          signDialog(
                                            context,
                                            userData,
                                            leave.uid!,
                                            leave.tgl1!,
                                            leave.alasan ?? '',
                                            isDark,
                                          );
                                        },
                                        size: const Size(double.infinity, 30),
                                      ),
                                    ],
                                  ),
                                if (status == "approved" &&
                                    levelUser.contains(userData.level))
                                  CsElevatedButton(
                                    label: 'Cancel Leave',
                                    color: AppColors.contentColorRed,
                                    fontsize: 15,
                                    onPressed: () async {
                                      final userData = auth.logUser.value;
                                      await leaveC.rejectLeave(
                                        context,
                                        userData,
                                        leave.uid!,
                                        leave.tgl1!,
                                        isDark,
                                      );

                                      final pesan = Uri.encodeComponent('''
                🔔 *NOTIFIKASI CUTI*
                
                Halo, ${leave.nama} 👋
                
                Pengajuan cuti Anda memiliki pembaruan:
                
                ━━━━━━━━━━━━━━━━━━
                📋 *Status* : DIBATALKAN
                📅 *Tanggal* : ${FormatWaktu.formatIndo(tanggal: DateTime.parse(leave.tgl1!))}
                🏷️ *Jenis* : ${leave.jenisCuti}
                ━━━━━━━━━━━━━━━━━━
                
                Pengajuan tersebut telah dibatalkan oleh HR.
                
                Jika ada pertanyaan, silakan hubungi HR.
                
                Terima kasih 🙏
                
                🏢 *URBAN&CO Spot*
                ''');

                                      final url = Uri.parse(
                                        'https://api.whatsapp.com/send'
                                        '?phone=${leave.telp}'
                                        '&text=$pesan',
                                      );

                                      await launchUrl(
                                        url,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    },
                                    size: const Size(double.infinity, 30),
                                  ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButtonLocation: const RaisedFabLocation(offsetY: 70),

      floatingActionButton: Builder(
        builder:
            (context) => ContainerMainColor(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              radius: 30,
              child: FloatingActionButton(
                backgroundColor: Colors.transparent,
                onPressed: () {
                  final userData = auth.logUser.value;
                  bottomSearchLive(context, isDark, userData, leaveC);
                },
                child: Icon(
                  Icons.manage_search_outlined,
                  color: isDark ? Colors.blue : Colors.white,
                ),
              ),
            ),
      ),
    );
  }

  void signDialog(
    BuildContext context,
    Data? userData,
    String uid,
    String date,
    String alasan,
    bool isDark,
  ) {
    Get.bottomSheet(
      Container(
        height: 250,
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color: Colors.white),
        child: Column(
          children: [
            Signature(
              controller: leaveC.ctrSign,
              height: 150,
              backgroundColor: Colors.grey[300]!,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white10,
                  ),
                  onPressed: () => leaveC.ctrSign.clear(),
                  child: const Text(
                    'Hapus',
                    style: TextStyle(color: AppColors.itemsBackground),
                  ),
                ),
                const SizedBox(width: 5),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.itemsBackground,
                  ),
                  onPressed: () async {
                    if (leaveC.ctrSign.value.isEmpty) {
                      showToast("Harap buat tanda tangan dahulu");
                    } else {
                      leaveC.approveLeave(
                        context,
                        userData,
                        uid,
                        date,
                        alasan,
                        isDark,
                      );
                    }
                  },
                  child: const Text('Approve'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
