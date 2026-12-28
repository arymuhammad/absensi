import 'dart:io';
import 'package:absensi/app/data/helper/db_result.dart';
import 'package:absensi/app/data/helper/time_service.dart';
// import 'package:absensi/app/data/model/absen_model.dart';
import 'package:absensi/app/data/model/login_model.dart';
import 'package:absensi/app/modules/absen/controllers/absen_controller.dart';
import 'package:absensi/app/modules/home/controllers/home_controller.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../data/helper/custom_dialog.dart';
import '../../../../data/helper/db_helper.dart';
import '../../../../services/service_api.dart';

Future<DbResult> checkOut(
  Data dataUser,
  double latitude,
  double longitude,
  bool isDark,
) async {
  final absC = Get.find<AbsenController>();
  final homeC = Get.find<HomeController>();

  bool checkoutSucceeded = false;
  bool isLoadingShown = false;

  try {
    final DateTime now = await getSecureTime();
    final String today = DateFormat('yyyy-MM-dd').format(now);
    final String nowTime = DateFormat('HH:mm').format(now);
    final String nowFull = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    final String previous = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 1)));

    final targetDate = absC.isBeforeCheckoutLimitNow ? previous : today;

    final online = await absC.isOnline();

    // =======================
    // 🔁 CEK DATA ABSEN
    // =======================
    if (online) {
      if (absC.isBeforeCheckoutLimitNow) {
        await absC.cekDataAbsen("pulang", dataUser.id!, previous);
      } else {
        await absC.cekDataAbsen("masuk", dataUser.id!, today);
      }

      if (absC.cekAbsen.value.total == "0") {
        _resetState(absC);
        Get.back();
        // failedDialog(
        //   Get.context,
        //   "Warning",
        //   "Check in data not found\nPlease check in first",
        // );
        absC.getLoc(dataUser);
        return DbResult(success: false, message: "Check in data not found");
      }
    } else {
      // =======================
      // ⚠️ OFFLINE → CEK LOCAL
      // =======================
      final localCheck = await SQLHelper.instance.getAbsenToday(
        dataUser.id!,
        targetDate,
      );

      if (localCheck.isEmpty || localCheck.first.jamAbsenMasuk == null) {
        _resetState(absC);
        Get.back();
        // failedDialog(
        //   Get.context,
        //   "Warning",
        //   "Check in data not found (offline)",
        // );
        absC.getLoc(dataUser);
        return DbResult(success: false, message: "Check in data not found");
      }
    }

    // =======================
    // 📷 FOTO
    // =======================
    await absC.uploadFotoAbsen(isVisit: false);
    // Get.back();

    if (absC.image == null) {
      _resetState(absC);
      // failedDialog(Get.context, "Warning", "Check out was cancelled");
      absC.getLoc(dataUser);
      return DbResult(success: false, message: "Check out was cancelled");
    }

    // =======================
    // 📦 LOCAL DB
    // =======================
    final localDataAbs = await SQLHelper.instance.getAbsenToday(
      dataUser.id!,
      targetDate,
    );

    loadingDialog("Sending data...", "", isDark);
    isLoadingShown = true;

    final data = {
      "status": "update",
      "id": dataUser.id,
      "tanggal_masuk": absC.isBeforeCheckoutLimitNow ? previous : today,
      "tanggal_pulang": today,
      "nama": dataUser.nama,
      "jam_absen_pulang": nowTime,
      "foto_pulang": File(absC.image!.path),
      "lat_pulang": latitude.toString(),
      "long_pulang": longitude.toString(),
      "device_info2": absC.devInfo.value,
    };

    if (localDataAbs.isNotEmpty) {
      final res = await SQLHelper.instance.updateDataAbsen(
        {
          "tanggal_pulang": today,
          "jam_absen_pulang": nowTime,
          "foto_pulang": absC.image!.path,
          "lat_pulang": latitude.toString(),
          "long_pulang": longitude.toString(),
          "device_info2": absC.devInfo.value,
          "status_sync": "PENDING", // 🔥 WAJIB
        },
        dataUser.id!,
        targetDate,
      );

      absC.updateSyncStatusRealtime(
        idUser: dataUser.id!,
        tanggalMasuk: targetDate,
        status: "PENDING",
      );

      // Get.back();
      if (!res.success) {
        // showToast(res.message);
        return DbResult(success: false, message: res.message);

        // atau triggerSync()
      } else {
        // showToast("Update succeed");
        // =======================
        // 🚀 SERVER / SYNC
        // =======================
        // Sync akan handle online/offline sendiri
        absC.triggerSync(isVisit: false);
      }
    } else {
      if (!online) {
        // failedDialog(Get.context, "Warning", "Data not available offline");
        return DbResult(success: false, message: "Data not available offline");
      }

      // ✅ gunakan hasil cek awal (jangan panggil lagi)
      if (absC.cekAbsen.value.total == "0") {
        // failedDialog(Get.context, "Warning", "Check in not found");
        // homeC.selectedMenu(2);
        absC.getLoc(dataUser);
        return DbResult(success: false, message: "Check in not found");
      }

      // ✅ langsung submit ke server
      final res = await ServiceApi().submitAbsen(data, false);
      if (res == null || res['success'] != true) {
        return DbResult(success: false, message: "Checkout failed");
      }

      final response = await ServiceApi().getAbsen({
        "mode": "single",
        "id_user": dataUser.id,
        "tanggal_masuk": targetDate,
      });

      if (response.isEmpty) {
        return DbResult(
          success: false,
          message: "Failed to reload attendance data",
        );
      }

      // if (response.isNotEmpty) {
      response.first.statusSync = "SUCCESS";

      final insertRes = await SQLHelper.instance.insertDataAbsen(
        response.first,
      );

      if (!insertRes.success && insertRes.message != "Duplicate data") {
        return insertRes;
      }
      // }

      // ✅ penting: recreate local data biar konsisten
      // await SQLHelper.instance.insertDataAbsen(
      //   Absen(
      //     idUser: dataUser.id,
      //     tanggalMasuk: targetDate,
      //     tanggalPulang: today,
      //     nama: dataUser.nama,
      //     jamAbsenPulang: nowTime,
      //     fotoPulang: absC.image!.path,
      //     latPulang: latitude.toString(),
      //     longPulang: longitude.toString(),
      //     devInfo2: absC.devInfo.value,
      //     statusSync: "SUCCESS",
      //   ),
      // );

      absC.updateSyncStatusRealtime(
        idUser: dataUser.id!,
        tanggalMasuk: targetDate,
        status: "SUCCESS",
      );

      // checkoutSucceeded = true;
    }

    // =======================
    // 🚀 SERVER / SYNC
    // =======================
    // if (online) {
    //   try {
    //     await ServiceApi().submitAbsen(data, false);
    //     await SQLHelper.instance.updateStatusAbsen(
    //       dataUser.id!,
    //       absC.isBeforeCheckoutLimitNow ? previous : today,
    //       "SUCCESS",
    //     );
    //   } catch (_) {
    //     absC.triggerSync(isVisit: false); // fallback kalau API gagal
    //   }
    // } else {
    //   absC.triggerSync(isVisit: false); // offline → pending sync
    // }

    // =======================
    // 🔥 XMOR (OPTIONAL ONLINE)
    // =======================
    try {
      if (online) {
        absC.sendDataToXmor(
          dataUser.id!,
          "clock_out",
          nowFull,
          absC.cekAbsen.value.idShift ?? "",
          latitude.toString(),
          longitude.toString(),
          absC.lokasi.value,
          dataUser.namaCabang!,
          dataUser.kodeCabang!,
          absC.devInfo.value,
        );
      }
    } catch (_) {}

    // =======================
    // 🔄 REFRESH
    // =======================
    absC.getAbsenToday({
      "mode": "single",
      "id_user": dataUser.id,
      "tanggal_masuk": targetDate,
    });

    absC.getLimitAbsen({
      "mode": "limit",
      "id_user": dataUser.id,
      "tanggal1": absC.initDate1,
      "tanggal2": absC.initDate2,
    });

    homeC.getSummAttPerMonth(dataUser.id!);
    // =======================
    // ✅ CHECKOUT LOGIS BERHASIL
    // =======================
    checkoutSucceeded = true;
    // absC.startTimer(10);
    // absC.resend();
    return DbResult(success: true, message: "Check out success");
  } finally {
    // 🔥 TUTUP LOADING DI SINI
    if (isLoadingShown && (Get.isDialogOpen ?? false)) {
      Get.back();
    }

    if (checkoutSucceeded) {
      await absC.resetAbsenToday(dataUser);
      succesDialog(
        context: Get.context!,
        pageAbsen: "Y",
        desc:
            "Please do not close the application during the attendance data synchronization process.",
        type: DialogType.warning,
        title: 'Warning',
        btnOkOnPress: () {
          homeC.selectedMenu(0);
          Future.delayed(const Duration(milliseconds: 300));
          Get.back();
        },
        isDark: isDark,
      );
      absC.cekAbsen.value.total = "0";
    }
    _resetState(absC);
  }
}

// =======================
// 🧹 RESET UI STATE
// =======================
void _resetState(AbsenController absC) {
  absC.stsAbsenSelected.value = "";
  absC.selectedShift.value = "";
  absC.selectedCabang.value = "";
  absC.lat.value = "";
  absC.long.value = "";
  absC.isQrValidated.value = false;
}
