import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:absensi/app/data/helper/shorebird_helper.dart';
import 'package:absensi/app/data/model/notif_model.dart';
import 'package:absensi/app/data/model/summary_absen_model.dart';
import 'package:absensi/app/services/service_api.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xml/xml.dart' as xml;
import '../../../data/helper/custom_dialog.dart';
import '../../../data/helper/greeting_helper.dart';
import '../../../data/model/login_model.dart';
import '../../../data/model/summary_model.dart';
import '../views/dialog_update_app.dart';

class HomeController extends GetxController
    with GetSingleTickerProviderStateMixin {
  var currentPage = 0.obs;
  late TabController tabController;
  // var summAttPerMonth = SummaryAbsenModel().obs;
  // late Rx<Future<SummaryAbsenModel>> futureSummary =
  //     Rx<Future<SummaryAbsenModel>>(Future.value(SummaryAbsenModel()));
  // var summPendApp = NotifModel().obs;
  var hadir = 0.obs;
  var tepatWaktu = 0.obs;
  var telat = 0.obs;
  var pendingPrmCount = 0.obs;
  var pendingOvrCount = 0.obs;
  var pendingAppCount = 0.obs;
  var pendingAdjCount = 0.obs;
  var isLoadingSumm = true.obs;
  var isLoadingAdj = true.obs;
  var isLoadingPending = true.obs;
  var isLoadingOvr = true.obs;
  var isLoadingPrm = true.obs;
  var isErrorPrm = false.obs;
  var isErrorOvr = false.obs;
  var isErrorPending = false.obs;
  var isErrorSumm = false.obs;
  var isErrorAdj = false.obs;
  var isOffline = false.obs;
  var initDate = DateFormat('yyyy-MM-dd').format(
    DateTime.parse(
      DateTime(DateTime.now().year, DateTime.now().month, 1).toString(),
    ),
  );
  var endDate = DateFormat('yyyy-MM-dd').format(
    DateTime.parse(
      DateTime(DateTime.now().year, DateTime.now().month + 1, 0).toString(),
    ),
  );

  var totalNotif = 0.obs;
  final greeting = ''.obs;
  final icon = Rx<Widget>(Lottie.asset('assets/animation/pagi.json'));
  Timer? timer;
  final Dio dio = Dio();
  var downloadedBytes = 0.obs;
  var totalBytes = 0.obs;
  var downloadProgress = 0.0.obs;
  CancelToken cancelToken = CancelToken();
  String currentFilePath = '';
  var isDownloading = false.obs;
  var updateList = [];
  var currVer = "";
  var currPatchVer = "".obs;
  var latestVer = "";

  var speed = ''.obs;
  var eta = ''.obs;

  int lastBytes = 0;
  DateTime lastTime = DateTime.now();
  bool isPaused = false;

  var selectedTab = 0.obs;
  var search = ''.obs;
  var isTabLoading = true.obs;

  bool _tabControllerInitialized = false;

  var selected = 0.obs;

  // ==========================
  // SUMMARY PROFILE
  // ==========================

  final summary = SummaryModel.empty().obs;

  final isLoadingSummary = false.obs;
  final isErrorSummary = false.obs;

  final selectedSummaryMonth =
      DateTime(DateTime.now().year, DateTime.now().month).obs;

  String summaryIdUser = '';
  String summaryVisit = '0';

  @override
  void onInit() {
    super.onInit();
    initData();
  }

  @override
  void onClose() {
    timer?.cancel();

    if (_tabControllerInitialized) {
      tabController.dispose();
    }
    super.onClose();
  }

  Future<void> initData() async {
    final packageInfo = await PackageInfo.fromPlatform();
    currVer = packageInfo.version;

    // tampilkan patch yang sedang dipakai
    currPatchVer.value = await ShorebirdHelper.currentPatchVersion();

    if (!await isOnline()) {
      await _initializeHome();
      return;
    }

    // ==========================
    // PRIORITAS 1 : CEK APK
    // ==========================
    final hasNewApk = await checkApkUpdate();
    final isDark = Theme.of(Get.context!).brightness == Brightness.dark;

    if (hasNewApk) {
      if (Platform.isAndroid) {
        checkForUpdates("onInit", isDark);
      } else {
        launchUrl(
          Uri.parse('https://apps.apple.com/us/app/urbanco-spot/id6476486235'),
        );
      }

      // jangan cek shorebird
      await _initializeHome();
      return;
    }

    // ==========================
    // PRIORITAS 2 : CEK PATCH
    // ==========================
    await checkPatchUpdate();

    // ==========================
    // LOAD DATA HOME
    // ==========================
    await _initializeHome();
  }

  Future<void> _initializeHome() async {
    SharedPreferences pref = await SharedPreferences.getInstance();

    final dataUserLogin = Data.fromJson(
      jsonDecode(pref.getString('userDataLogin')!),
    );

    summaryIdUser = dataUserLogin.id ?? '';
    summaryVisit = dataUserLogin.visit ?? '0';

    // Ambil Summary bulan berjalan.
    await getSummary();

    tabController = TabController(length: 3, vsync: this);
    _tabControllerInitialized = true;

    tabController.animation!.addListener(() {
      final value = tabController.animation!.value.round();

      if (value != currentPage.value) {
        changePage(value);
      }
    });

    // print(
    //   '================================= data user visit ==========================',
    // );
    // print(dataUserLogin.visit);
    // print('=================================');
    // Reset state summary setiap inisialisasi akun.
    if (dataUserLogin.visit == "0") {
      hadir.value = 0;
      tepatWaktu.value = 0;
      telat.value = 0;

      isLoadingSumm.value = true;
      isErrorSumm.value = false;

      await getSummAttPerMonth(dataUserLogin.id ?? '');
      // print('panggil fungsi summ per mont');
    } else {
      isLoadingSumm.value = false;
      isErrorSumm.value = false;
    }

    if ((dataUserLogin.parentId == "3" &&
            (dataUserLogin.level == "19" ||
                dataUserLogin.level == "20" ||
                dataUserLogin.level == "26")) ||
        (dataUserLogin.parentId == "4" &&
            (dataUserLogin.level == "1" || dataUserLogin.level == "43")) ||
        (dataUserLogin.parentId == "5" && dataUserLogin.level == "77") ||
        (dataUserLogin.parentId == "7" && dataUserLogin.level == "23") ||
        (dataUserLogin.parentId == "8" && dataUserLogin.level == "18") ||
        (dataUserLogin.parentId == "9" && dataUserLogin.level == "41") ||
        (dataUserLogin.parentId == "2" && dataUserLogin.level == "10") ||
        (dataUserLogin.parentId == "1")) {
      getPendingApproval(
        idUser: dataUserLogin.id!,
        kodeCabang: dataUserLogin.kodeCabang!,
        level: dataUserLogin.level!,
        parentId: dataUserLogin.parentId!,
      );

      getPendingAdj(
        idUser: dataUserLogin.id!,
        idCabang: dataUserLogin.kodeCabang!,
        level: dataUserLogin.level!,
      );

      getPendingOvr(
        idUser: dataUserLogin.id!,
        kodeCabang: dataUserLogin.kodeCabang!,
        level: dataUserLogin.level!,
        parentId: dataUserLogin.parentId!,
      );

      getPendingPrm(
        idUser: dataUserLogin.id!,
        kodeCabang: dataUserLogin.kodeCabang!,
        level: dataUserLogin.level!,
        parentId: dataUserLogin.parentId!,
      );
    }

    _refresh();

    timer = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
  }

  Future<bool> checkApkUpdate() async {
    try {
      final readDoc = await http
          .get(Uri.parse('http://103.156.15.61/update_apk/updateLog.xml'))
          .timeout(const Duration(seconds: 5));

      if (readDoc.statusCode != 200) return false;

      final document = xml.XmlDocument.parse(readDoc.body);

      final item = document.findElements('items').first;

      latestVer = item.findElements('versi').first.innerText;

      return compareVersion(latestVer, currVer) > 0;
    } catch (_) {
      return false;
    }
  }

  Future<void> checkPatchUpdate() async {
    final status = await ShorebirdHelper.checkStatus();

    if (status == null) return;

    switch (status) {
      case UpdateStatus.outdated:
        Get.defaultDialog(
          title: "Patch tersedia",
          middleText:
              "Patch saat ini : ${currPatchVer.value}\n\n"
              "Patch baru tersedia.\n\n"
              "Apakah ingin mengunduh sekarang?",
          textCancel: "Nanti",
          textConfirm: "Download",
          onConfirm: () async {
            Get.back();

            final success = await ShorebirdHelper.downloadPatch();

            if (success) {
              currPatchVer.value = await ShorebirdHelper.currentPatchVersion();

              dialogMsgScsUpd(
                "Patch berhasil diunduh",
                "Silakan tutup dan buka kembali aplikasi.",
              );
            }
          },
          barrierDismissible: false,
        );
        break;

      case UpdateStatus.restartRequired:
        dialogMsgScsUpd(
          "Restart diperlukan",
          "Patch sudah terpasang.\nSilakan tutup dan buka kembali aplikasi.",
        );
        break;

      case UpdateStatus.upToDate:
        showToast("patch up to date");
        break;
      case UpdateStatus.unavailable:
        showToast("patch unavailable");
        break;
    }
  }

  final navigatorKeys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  selectedMenu(index) {
    selected.value = index;
  }

  NavigatorState? currentNavigator() {
    return navigatorKeys[selected.value].currentState;
  }

  void pushInTab(Widget page) async {
    NavigatorState? nav;

    int retry = 0;

    while (nav == null && retry < 5) {
      await Future.delayed(const Duration(milliseconds: 50));
      nav = currentNavigator();
      retry++;
    }

    if (nav != null) {
      nav.push(MaterialPageRoute(builder: (_) => page));
    } else {
      debugPrint("Navigator tetap null setelah retry");
    }
  }

  void _refresh() async {
    greeting.value = await GreetingHelper.getGreeting();
    icon.value = await GreetingHelper.getIcon();
  }

  void changePage(int newPage) {
    currentPage.value = newPage;
  }

  Stream<String> getTime() async* {
    while (true) {
      await Future<void>.delayed(const Duration(seconds: 1));
      DateTime now = DateTime.now();
      final hour = now.hour.toString().padLeft(2, '0');
      final minute = now.minute.toString().padLeft(2, '0');
      final second = now.second.toString().padLeft(2, '0');

      yield " $hour : $minute : $second";
    }
  }

  Future<bool> isOnline() async {
    final online = await isReallyOnline();
    isOffline.value = !online;
    return online;
  }

  Future<bool> isReallyOnline() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    final hasNetwork = connectivityResult.any(
      (e) => e != ConnectivityResult.none,
    );

    if (!hasNetwork) return false;

    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> getSummAttPerMonth(String idUser) async {
    // print(idUser);
    if (idUser.isEmpty) {
      isErrorSumm.value = true;
      isLoadingSumm.value = false;
      return;
    }

    try {
      isLoadingSumm.value = true;
      isErrorSumm.value = false;

      // debugPrint('SUMMARY: START - $idUser');

      final data = {
        "type": "summ_month",
        "date1": initDate,
        "date2": endDate,
        "id_user": idUser,
      };

      final SummaryAbsenModel res = await ServiceApi()
          .getNotif(data)
          .timeout(const Duration(seconds: 35));

      hadir.value = res.hadir ?? 0;
      tepatWaktu.value = res.tepatWaktu ?? 0;
      telat.value = res.telat ?? 0;

      // debugPrint('SUMMARY: SUCCESS');
    } catch (e, stackTrace) {
      isErrorSumm.value = true;

      // debugPrint('SUMMARY ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      isLoadingSumm.value = false;

      // debugPrint('SUMMARY: FINISHED');
    }
  }

  Future<void> getSummary() async {
    if (summaryIdUser.isEmpty) {
      isErrorSummary.value = true;
      isLoadingSummary.value = false;
      return;
    }

    try {
      isLoadingSummary.value = true;
      isErrorSummary.value = false;

      final month = DateFormat('yyyy-MM').format(selectedSummaryMonth.value);

      final response = await dio
          .post(
            '${ServiceApi().goBaseUrl}summary',
            data: {
              'id_user': summaryIdUser,
              'visit': summaryVisit,
              'month': month,
            },
            options: Options(contentType: Headers.formUrlEncodedContentType),
          )
          .timeout(const Duration(seconds: 35));

      final responseData = Map<String, dynamic>.from(response.data);

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message']?.toString() ?? 'Gagal mengambil Summary',
        );
      }

      final data = Map<String, dynamic>.from(responseData['data']);

      summary.value = SummaryModel.fromJson(data);

      debugPrint('SUMMARY PROFILE BERHASIL: $month');
    } catch (e, stackTrace) {
      isErrorSummary.value = true;

      debugPrint('SUMMARY PROFILE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      isLoadingSummary.value = false;
    }
  }

  Future<void> changeSummaryMonth(DateTime month) async {
    selectedSummaryMonth.value = DateTime(month.year, month.month);

    await getSummary();
  }

  String get summaryMonthLabel {
    return DateFormat('MMMM yyyy', 'id_ID').format(selectedSummaryMonth.value);
  }

  Future<void> getPendingPrm({
    required String idUser,
    required String kodeCabang,
    required String level,
    required String parentId,
  }) async {
    var data = {
      "type": "permission",
      "id_user": idUser,
      "kode_cabang": kodeCabang,
      "level": level,
      "parent_id": parentId,
    };
    try {
      isLoadingPrm.value = true;
      isErrorPrm.value = false;

      NotifModel res = await ServiceApi().getNotif(data);

      pendingPrmCount.value = res.totalPrm ?? 0;
      // print(pendingPrmCount.value);
      totalNotif.value =
          pendingAdjCount.value +
          pendingAppCount.value +
          pendingOvrCount.value +
          pendingPrmCount.value;
    } catch (e) {
      isErrorPrm.value = true;
    } finally {
      isLoadingPrm.value = false;
    }
  }

  Future<void> getPendingOvr({
    required String idUser,
    required String kodeCabang,
    required String level,
    required String parentId,
  }) async {
    var data = {
      "type": "overtime",
      "id_user": idUser,
      "kode_cabang": kodeCabang,
      "level": level,
      "parent_id": parentId,
    };
    try {
      isLoadingOvr.value = true;
      isErrorOvr.value = false;

      NotifModel res = await ServiceApi().getNotif(data);

      pendingOvrCount.value = res.totalOvr ?? 0;
      // print(pendingOvrCount.value);
      totalNotif.value =
          pendingAdjCount.value +
          pendingAppCount.value +
          pendingOvrCount.value +
          pendingPrmCount.value;
    } catch (e) {
      isErrorOvr.value = true;
    } finally {
      isLoadingOvr.value = false;
    }
  }

  Future<void> getPendingApproval({
    required String idUser,
    required String kodeCabang,
    required String level,
    required String parentId,
  }) async {
    var data = {
      "type": "approval",
      "id_user": idUser,
      "kode_cabang": kodeCabang,
      "level": level,
      "parent_id": parentId,
    };
    try {
      isLoadingPending.value = true;
      isErrorPending.value = false;

      NotifModel res = await ServiceApi().getNotif(data);

      pendingAppCount.value = res.totalRequest ?? 0;
      // print(pendingAppCount.value);
      totalNotif.value =
          pendingAdjCount.value +
          pendingAppCount.value +
          pendingOvrCount.value +
          pendingPrmCount.value;
    } catch (e) {
      isErrorPending.value = true;
    } finally {
      isLoadingPending.value = false;
    }
  }

  Future<void> getPendingAdj({
    required String idUser,
    required String idCabang,
    required String level,
  }) async {
    var data = {
      "type": "adjusment",
      "id_user": idUser,
      "kode_cabang": idCabang,
      "level": level,
      "date1": initDate,
      "date2": endDate,
    };
    // print(data);
    try {
      isLoadingAdj.value = true;
      isErrorAdj.value = false;

      NotifModel res = await ServiceApi().getNotif(data);

      pendingAdjCount.value = res.totalNotif ?? 0;
      // print(pendingAdjCount.value);
      totalNotif.value =
          pendingAdjCount.value +
          pendingAppCount.value +
          pendingOvrCount.value +
          pendingPrmCount.value;
    } catch (e) {
      isErrorAdj.value = true;
    } finally {
      isLoadingAdj.value = false;
    }
  }

  Future<void> downloadApk({bool resume = false}) async {
    if (isDownloading.value) return;

    try {
      isDownloading.value = true;
      cancelToken = CancelToken(); // 🔥 reset selalu

      final dir = await getExternalStorageDirectory();
      final filePath = '${dir!.path}/latest.apk';
      currentFilePath = filePath;

      File file = File(filePath);
      int existingLength = 0;

      if (resume && await file.exists()) {
        existingLength = await file.length();
      }

      await dio.download(
        'http://103.156.15.61/update_apk/latest.apk',
        filePath,
        cancelToken: cancelToken,
        options: Options(
          headers:
              existingLength > 0 ? {"Range": "bytes=$existingLength-"} : {},
        ),
        deleteOnError: false,
        onReceiveProgress: (received, total) {
          int fullReceived = received + existingLength;
          int fullTotal = total + existingLength;

          downloadProgress.value = (fullReceived / fullTotal) * 100;
          downloadedBytes.value = fullReceived;
          totalBytes.value = fullTotal;

          calculateSpeed(fullReceived, fullTotal);
        },
      );

      isDownloading.value = false;
      isPaused = false;

      showToast('Download selesai');
      installApk(filePath);
    } catch (e) {
      isDownloading.value = false;

      if (e is DioException) {
        if (CancelToken.isCancel(e)) {
          showToast(isPaused ? 'Download dijeda' : 'Download dibatalkan');
        } else {
          showToast('Download gagal: ${e.message}');
        }
      } else {
        showToast('Error tidak dikenal: $e');
      }
    }
  }

  Future<void> installApk(String path) async {
    final result = await OpenFilex.open(path);

    if (result.type != ResultType.done) {
      showToast('Gagal membuka installer: ${result.message}');
    }
  }

  void cancelDownload(String path) async {
    if (!cancelToken.isCancelled) {
      cancelToken.cancel("User cancelled");

      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
      isDownloading.value = false;
    }
  }

  void resetToken() {
    cancelToken = CancelToken();
  }

  void pauseDownload() {
    if (!cancelToken.isCancelled) {
      isPaused = true; // 🔥 tandain pause
      cancelToken.cancel("Paused");
      isDownloading.value = false;
    }
  }

  void resumeDownload() {
    if (isDownloading.value) return;

    resetToken();
    isPaused = false;

    downloadApk(resume: true);
  }

  void calculateSpeed(int received, int total) {
    final now = DateTime.now();
    final diff = now.difference(lastTime).inMilliseconds;

    if (diff >= 1000) {
      final bytesPerSec = (received - lastBytes) / (diff / 1000);

      final remaining = total - received;
      final etaSec = bytesPerSec > 0 ? remaining / bytesPerSec : 0;

      speed.value = "${(bytesPerSec / 1024).toStringAsFixed(1)} KB/s";
      eta.value = "${etaSec.toStringAsFixed(0)} sec";

      lastBytes = received;
      lastTime = now;
    }
  }

  checkForUpdates(status, bool isDark) async {
    if (status != "onInit") {
      loadingDialog("Checking for updates...", "", isDark);
    }

    try {
      final readDoc = await http
          .get(Uri.parse('http://103.156.15.61/update_apk/updateLog.xml'))
          .timeout(const Duration(seconds: 20));
      final response = await http
          .head(
            Uri.parse(
              // supportedAbi == 'arm64-v8a'
              //     ? 'http://103.156.15.61/update apk/absensiApp.arm64v8a.apk'
              // :
              'http://103.156.15.61/update_apk/latest.apk',
            ),
          )
          .timeout(const Duration(seconds: 20));

      Get.back();
      if (response.statusCode == 200) {
        //parsing readDoc
        final document = xml.XmlDocument.parse(readDoc.body);
        final itemsNode = document.findElements('items').first;
        final updates = itemsNode.findElements('update');
        latestVer = itemsNode.findElements('versi').first.innerText;
        //start looping item on readDoc
        updateList.clear();
        for (final listUpdates in updates) {
          final name = listUpdates.findElements('name').first.innerText;
          final desc = listUpdates.findElements('desc').first.innerText;
          final icon = listUpdates.findElements('icon').first.innerText;
          final color = listUpdates.findElements('color').first.innerText;

          updateList.add({
            'name': name,
            'desc': desc,
            'icon': icon,
            'color': color,
          });
        }
        //end loop item on readDoc
        if (compareVersion(latestVer, currVer) > 0) {
          dialogUpdateApp();
        } else {
          // print(compareVersion(latestVer, currVer) > 0);
          // print(latestVer);
          // print(currVer);
          if (status != "onInit") {
            Get.back(closeOverlays: true);
            succesDialog(
              context: Get.context!,
              pageAbsen: "N",
              desc: "No system updates",
              type: DialogType.info,
              title: 'INFO',
              btnOkOnPress: () => Get.back(),
              isDark: isDark,
            );
          }
        }
      } else {
        showToast("No update available");
        // succesDialog(
        //   context: Get.context!,
        //   pageAbsen: "N",
        //   desc: "No system updates",
        //   type: DialogType.info,
        //   title: 'INFO',
        //   btnOkOnPress: () => Get.back(),
        // );
      }
    } on SocketException catch (e) {
      Get.back(closeOverlays: true);
      Get.defaultDialog(
        title: e.toString(),
        middleText: 'Check your internet connection',
        textConfirm: 'Refresh',
        confirmTextColor: Colors.white,
        onConfirm: () {
          checkForUpdates("", isDark);
          Get.back(closeOverlays: true);
        },
      );
    } on TimeoutException catch (_) {
      Get.back(closeOverlays: true);
      showToast("The connection to the server has timed out.");
    }
  }

  int compareVersion(String v1, String v2) {
    List<String> parts1 = v1.split('.');
    List<String> parts2 = v2.split('.');

    int length =
        (parts1.length > parts2.length) ? parts1.length : parts2.length;

    for (int i = 0; i < length; i++) {
      int p1 = (i < parts1.length) ? int.tryParse(parts1[i]) ?? 0 : 0;
      int p2 = (i < parts2.length) ? int.tryParse(parts2[i]) ?? 0 : 0;

      if (p1 > p2) return 1;
      if (p1 < p2) return -1;
    }
    return 0; // sama
  }
}
