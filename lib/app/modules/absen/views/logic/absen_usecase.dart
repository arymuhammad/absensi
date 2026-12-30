import 'package:absensi/app/data/helper/custom_dialog.dart';
import 'package:absensi/app/data/helper/db_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/helper/db_helper.dart';
import '../../../../data/model/login_model.dart';
import '../../controllers/absen_controller.dart';
import '../widget/check_in.dart';
import '../widget/check_out.dart';
import '../widget/visit_in.dart';
import '../widget/visit_out.dart';

class AbsenUseCase {
  Future<DbResult> handleAction({
    required BuildContext context,
    required Data data,
    required AbsenController controller,
    required bool isDark,
  }) async {
    try {
      await controller.initTime();

      if (controller.isTimeUntrusted.value) {
        return DbResult.error("Jam tidak valid!");
      }

      final sts = controller.stsAbsenSelected.value;
      if (sts.isEmpty) {
        return DbResult.error("Please select check in / out first");
      }

      /// ================= VISIT =================
      if (data.visit == "1") {
        final visitType = controller.optVisitSelected.value;

        if (visitType.isEmpty) {
          return DbResult.error("Please select RND / Visit first");
        }

        if (visitType == "Research and Development" &&
            controller.rndLoc.text.isEmpty) {
          return DbResult.error("Please fill in the location");
        }

        // Validasi dokumen user
        final validation = await _validateUserDocuments(
          // ignore: use_build_context_synchronously
          context: context,
          data: data,
          controller: controller,
          isDark: isDark,
          action: sts,
        );

        if (validation != null) {
          return validation;
        }

        if (sts == "Check In") {
          final result = await visitIn(
            dataUser: data,
            controller: controller,
            latitude: controller.latFromGps.value,
            longitude: controller.longFromGps.value,
            isDark: isDark,
          );
          if (!result.success) {
            return result;
          }
        } else {
          final result = await visitOut(
            dataUser: data,
            controller: controller,
            latitude: controller.latFromGps.value,
            longitude: controller.longFromGps.value,
            isDark: isDark,
          );
          if (!result.success) {
            return result;
          }
        }
      }
      /// ================= ABSEN =================
      else {
        if (sts == "Check In" && controller.selectedShift.isEmpty) {
          return DbResult.error("Please select absence shift first");
        }

        final validation = await _validateUserDocuments(
          // ignore: use_build_context_synchronously
          context: context,
          data: data,
          controller: controller,
          isDark: isDark,
          action: sts,
        );

        if (validation != null) {
          return validation;
        }

        if (sts == "Check In") {
          final result = await checkIn(
            data,
            controller.latFromGps.value,
            controller.longFromGps.value,
            isDark,
          );
          if (!result.success) {
            return result;
          }
        } else {
          final result = await checkOut(
            data,
            controller.latFromGps.value,
            controller.longFromGps.value,
            isDark,
          );
          if (!result.success) {
            return result;
          }
        }
      }

      return DbResult.success();
    } catch (e, stackTrace) {
      debugPrint('[ACTION ERROR] $e');
      debugPrint('[ACTION STACK] $stackTrace');

      return DbResult.error("Terjadi kesalahan: ${e.toString()}");
    }
  }
}

Future<DbResult?> _validateUserDocuments({
  required BuildContext context,
  required Data data,
  required AbsenController controller,
  required bool isDark,
  required String action,
}) async {
  // HO000 tidak membutuhkan validasi dokumen.
  if (data.kodeCabang == "HO000") {
    return null;
  }

  // Tampilkan loading.
  loadingDialog('reviewing user documents', '', isDark);

  DbResult? result;

  try {
    final online = await controller.isOnline();

    if (online) {
      // Pengecekan melalui backend Go.
      final response = await controller.checkDokumen(data.id ?? '');

      if (response == null) {
        result = DbResult.error("Gagal memeriksa dokumen user.");
      } else {
        result = DbResult(success: response.success, message: response.message);
      }
    } else {
      // Pengecekan langsung melalui SQLite.
      result = await SQLHelper.instance.checkUserDoc(data.id ?? '');
      // print('OFFLINE');
    }
  } catch (e) {
    result = DbResult.error("Gagal memeriksa dokumen user: $e");
  } finally {
    // Tutup loading setelah API selesai.
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  // Dokumen lengkap, proses boleh dilanjutkan.
  if (result.success) {
    return null;
  }

  // Format daftar dokumen yang belum lengkap.
  final dokumen = result.message
      .replaceFirst('Dokumen belum lengkap:', '')
      .trim()
      .split('\n')
      .where((e) => e.trim().isNotEmpty)
      .map((e) => '• ${e.trim()}')
      .join('\n');

  // Tampilkan pesan error.
  failedDialog(
    // ignore: use_build_context_synchronously
    context,
    'ERROR',
    '$action belum dapat dilanjutkan.\n'
        'Mohon lengkapi dokumen berikut:\n'
        '$dokumen',
  );

  return DbResult.error(result.message);
}
