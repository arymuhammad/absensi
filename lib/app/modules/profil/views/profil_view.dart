import 'dart:io';
import 'dart:math' as math;

import 'package:absensi/app/data/helper/const.dart';
import 'package:absensi/app/data/helper/format_waktu.dart';
import 'package:absensi/app/data/model/login_model.dart';
import 'package:absensi/app/modules/absen/controllers/absen_controller.dart';
import 'package:absensi/app/modules/login/controllers/login_controller.dart';
import 'package:absensi/app/modules/profil/views/widget/swipe_flip_card.dart';
import 'package:absensi/app/services/service_api.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/helper/app_colors.dart';
import '../../../data/helper/custom_dialog.dart';
import '../../add_pegawai/controllers/add_pegawai_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../shared/elevated_button.dart';
import '../controllers/profil_controller.dart';
import 'widget/profile_summary.dart';
import 'widget/update_profil.dart';

class ProfilView extends GetView<ProfilController> {
  ProfilView({super.key});

  final auth = Get.find<LoginController>();
  final ctr = Get.find<AddPegawaiController>();
  final absC = Get.find<AbsenController>();
  final homeC = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          /// HEADER BACKGROUND
          Container(
            height: 400,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  isDark
                      ? 'assets/image/bg-hd-drk.png'
                      : 'assets/image/bg-hd.png',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          /// CONTENT AREA
          Obx(() {
            final listDataUser = auth.logUser.value;

            final imgUrl =
                '${ServiceApi().goBaseUrl}${listDataUser.foto ?? ''}';

            return Padding(
              padding: const EdgeInsets.only(
                top: 80,
                left: 22,
                right: 22,
                bottom: 12,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  /// CARD FLIP - BERADA DI BELAKANG AVATAR
                  Positioned(
                    top: 100,
                    left: 0,
                    right: 0,
                    bottom: 68 + MediaQuery.of(context).padding.bottom + 20,
                    child: SwipeFlipCard(
                      front: Card(
                        // margin: EdgeInsets.zero,
                        // clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        color:
                            isDark
                                ? const Color(
                                  0xFF1E293B,
                                ).withValues(alpha: 0.78)
                                : Colors.white.withValues(alpha: 0.82),
                        elevation: 4,
                        child: Column(
                          children: [
                            /// HEADER PROFILE
                            _buildProfileHeader(listDataUser: listDataUser),

                            /// PINDAHKAN Expanded CustomMaterialIndicator
                            /// BESERTA SELURUH ListView PROFILE LU KE SINI
                            ///
                            Expanded(
                              child: CustomMaterialIndicator(
                                onRefresh: () async {
                                  final online = await absC.isOnline();

                                  if (online) {
                                    await ctr.getLastUserData(
                                      dataUser: listDataUser,
                                    );

                                    showToast('Page Refreshed');
                                  } else {
                                    showToast(
                                      'No Internet Connection, try again later ',
                                    );
                                  }
                                },
                                backgroundColor:
                                    isDark ? Colors.black : Colors.white,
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
                                                      : math.min(
                                                        controller.value,
                                                        1.0,
                                                      ),
                                            )
                                            : const CupertinoActivityIndicator(),
                                  );
                                },
                                child: ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  children: [
                                    /// CARD DATA USER
                                    Column(
                                      children: [
                                        ListTile(
                                          title: Row(
                                            children: [
                                              _profileIcon(
                                                Icons.account_circle,
                                                isDark,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                'Username',
                                                style: subtitleTextStyle,
                                              ),
                                            ],
                                          ),
                                          trailing: Text(
                                            listDataUser.username ?? '',
                                            style: titleTextStyle,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                          dense: true,
                                        ),

                                        const Divider(height: 0),

                                        ListTile(
                                          title: Row(
                                            children: [
                                              _profileIcon(Icons.work, isDark),
                                              const SizedBox(width: 5),
                                              Text(
                                                'Employee ID',
                                                style: subtitleTextStyle,
                                              ),
                                            ],
                                          ),
                                          trailing:
                                              (listDataUser.nik ?? '').isEmpty
                                                  ? CsElevatedButton(
                                                    color:
                                                        AppColors
                                                            .itemsBackground,
                                                    fontsize: 12,
                                                    label: 'Generate ID',
                                                    onPressed:
                                                        (listDataUser.createdAt ??
                                                                    '')
                                                                .isEmpty
                                                            ? null
                                                            : () {
                                                              ctr.generateEmpId(
                                                                listDataUser,
                                                              );
                                                            },
                                                  )
                                                  : Text(
                                                    listDataUser.nik ?? '',
                                                    style: titleTextStyle,
                                                  ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                          dense: true,
                                        ),

                                        const Divider(height: 0),

                                        ListTile(
                                          title: Row(
                                            children: [
                                              _profileIcon(Icons.phone, isDark),
                                              const SizedBox(width: 5),
                                              Text(
                                                'Phone No.',
                                                style: subtitleTextStyle,
                                              ),
                                            ],
                                          ),
                                          trailing: Text(
                                            listDataUser.noTelp ?? '',
                                            style: titleTextStyle,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                          dense: true,
                                        ),

                                        const Divider(height: 0),

                                        ListTile(
                                          title: Row(
                                            children: [
                                              _profileIcon(
                                                Icons.location_pin,
                                                isDark,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                'Placement',
                                                style: subtitleTextStyle,
                                              ),
                                            ],
                                          ),
                                          trailing: Text(
                                            (listDataUser.namaCabang ?? '')
                                                    .capitalize ??
                                                '',
                                            style: titleTextStyle.copyWith(
                                              fontSize:
                                                  (listDataUser.namaCabang ??
                                                                  '')
                                                              .length >
                                                          21
                                                      ? 11
                                                      : 15,
                                            ),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                          dense: true,
                                        ),

                                        const Divider(height: 0),

                                        ListTile(
                                          title: Row(
                                            children: [
                                              _profileIcon(
                                                Icons.calendar_month_outlined,
                                                isDark,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                'Registered At',
                                                style: subtitleTextStyle,
                                              ),
                                            ],
                                          ),
                                          trailing: Text(
                                            (listDataUser.createdAt ?? '')
                                                    .isNotEmpty
                                                ? FormatWaktu.formatShortEng(
                                                  tanggal: DateTime.parse(
                                                    listDataUser.createdAt!,
                                                  ),
                                                )
                                                : '-',
                                            style: titleTextStyle,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                          dense: true,
                                        ),
                                      ],
                                    ),

                                    const Divider(),

                                    /// EMPLOYEE DOCUMENTS
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'Employee Documents',
                                          style: titleTextStyle.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),

                                    _buildDocumentTile(
                                      context,
                                      title: 'KTP',
                                      icon: Icons.badge_outlined,
                                      color: AppColors.contentColorBlue,
                                      path: listDataUser.ktp ?? '',
                                      isDark: isDark,
                                    ),

                                    _buildDocumentTile(
                                      context,
                                      title: 'Foto Full Body',
                                      icon: Icons.emoji_people,
                                      color: AppColors.contentColorOrange,
                                      path: listDataUser.ffb ?? '',
                                      isDark: isDark,
                                    ),

                                    _buildDocumentTile(
                                      context,
                                      title: 'Kartu Keluarga',
                                      icon: Icons.groups_outlined,
                                      color: AppColors.contentColorCyan,
                                      path: listDataUser.kk ?? '',
                                      isDark: isDark,
                                    ),

                                    _buildDocumentTile(
                                      context,
                                      title: 'NPWP',
                                      icon: Icons.receipt_long_outlined,
                                      color: AppColors.contentColorOrange,
                                      path: listDataUser.npwp ?? '',
                                      isDark: isDark,
                                    ),

                                    _buildDocumentTile(
                                      context,
                                      title: 'Sertifikat Vaksin',
                                      icon: Icons.health_and_safety_outlined,
                                      color: AppColors.contentColorGreenAccent,
                                      path: listDataUser.vaksin ?? '',
                                      isDark: isDark,
                                    ),

                                    _buildDocumentTile(
                                      context,
                                      title: 'Sertifikat Pelatihan',
                                      icon: Icons.workspace_premium_outlined,
                                      color: AppColors.contentColorPurple,
                                      path: listDataUser.sertifikat ?? '',
                                      isDark: isDark,
                                    ),

                                    const Divider(),

                                    /// EDIT PROFILE
                                    ListTile(
                                      dense: true,
                                      visualDensity: const VisualDensity(
                                        horizontal: 0,
                                        vertical: -1,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 0,
                                          ),
                                      onTap: () {
                                        ctr.store.text =
                                            listDataUser.namaCabang ?? '';
                                        ctr.telp.text =
                                            listDataUser.noTelp ?? '';
                                        ctr.name.text = listDataUser.nama ?? '';
                                        ctr.joinDate.text =
                                            listDataUser.createdAt ?? '';
                                        ctr.emrNo.text =
                                            listDataUser.emrNo ?? '';
                                        ctr.emrName.text =
                                            listDataUser.emrName ?? '';
                                        ctr.level.text =
                                            listDataUser.levelUser ?? '';

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) {
                                              return UpdateProfil(
                                                userData: listDataUser,
                                              );
                                            },
                                          ),
                                        );
                                      },
                                      title: Row(
                                        children: [
                                          _profileIcon(Icons.edit, isDark),
                                          const SizedBox(width: 5),
                                          const Text(
                                            'Edit Profile',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: const Icon(
                                        Icons.keyboard_arrow_right_rounded,
                                      ),
                                    ),

                                    /// LOGOUT
                                    ListTile(
                                      dense: true,
                                      visualDensity: const VisualDensity(
                                        horizontal: 0,
                                        vertical: -1,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 0,
                                          ),
                                      onTap: () {
                                        promptDialog(
                                          context: context,
                                          title: 'LOG OUT',
                                          desc: 'Anda yakin ingin keluar?',
                                          btnOkOnPress: () => auth.logout(),
                                          isDark: isDark,
                                        );
                                      },
                                      title: Row(
                                        children: [
                                          _profileIcon(
                                            Icons.logout,
                                            isDark,
                                            iconColor: Colors.red,
                                          ),
                                          const SizedBox(width: 5),
                                          const Text(
                                            'Logout',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: const Icon(
                                        Icons.keyboard_arrow_right_rounded,
                                      ),
                                    ),

                                    const SizedBox(height: 40),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      back: Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        color:
                            isDark
                                ? const Color(
                                  0xFF1E293B,
                                ).withValues(alpha: 0.90)
                                : Colors.white.withValues(alpha: 0.95),
                        elevation: 4,
                        child: Column(
                          children: [
                            _buildProfileHeader(listDataUser: listDataUser),
                            Expanded(
                              child: buildProfileSummary(
                                listDataUser: listDataUser,
                                isDark: isDark,
                                homeC: homeC,
                                context: context,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  /// AVATAR - SELALU DI LAPISAN PALING ATAS
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        height: 160,
                        width: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? Colors.grey.shade800 : Colors.white,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .25),
                              blurRadius: 25,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: SizedBox(
                            height: 150,
                            width: 150,
                            child:
                                absC.isOffline.value
                                    ? Container(
                                      color: Colors.white,
                                      child: Image.asset(
                                        'assets/image/selfie.png',
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                    : InkWell(
                                      onTap: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return Dialog(
                                              backgroundColor: Colors.black,
                                              insetPadding:
                                                  const EdgeInsets.all(0),
                                              child: GestureDetector(
                                                onTap: () {
                                                  Navigator.of(context).pop();
                                                },
                                                child: PhotoView(
                                                  imageProvider: NetworkImage(
                                                    imgUrl,
                                                  ),
                                                  backgroundDecoration:
                                                      const BoxDecoration(
                                                        color: Colors.black,
                                                      ),
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: Image.network(
                                        (listDataUser.foto ?? '').isNotEmpty
                                            ? imgUrl
                                            : 'https://ui-avatars.com/api/?name=${listDataUser.nama ?? '-'}',
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return Image.asset(
                                            'assets/image/selfie.png',
                                            fit: BoxFit.cover,
                                          );
                                        },
                                      ),
                                    ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// =================================
  /// PROFILE HEADER DI DALAM CARD
  /// =================================
  Widget _buildProfileHeader({required Data listDataUser}) {
    return Padding(
      padding: const EdgeInsets.only(top: 60, bottom: 10),
      child: Column(
        children: [
          Text(
            listDataUser.nama ?? '-',
            style: titleTextStyle.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(listDataUser.id ?? '', style: subtitleTextStyle),
              Text(' - ', style: subtitleTextStyle),
              Text(listDataUser.levelUser ?? '', style: subtitleTextStyle),
            ],
          ),
          if ((listDataUser.idRegion ?? '').isNotEmpty)
            Text(listDataUser.idRegion!, style: subtitleTextStyle),
          const SizedBox(height: 8),
          const Divider(height: 1),
        ],
      ),
    );
  }

  /// =================================
  /// PROFILE ICON
  /// =================================
  Widget _profileIcon(
    IconData icon,
    bool isDark, {
    Color iconColor = Colors.lightBlue,
  }) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: isDark ? Colors.blue.withValues(alpha: 0.15) : Colors.blue[50],
        borderRadius: BorderRadius.circular(5),
      ),
      child: Icon(icon, color: iconColor),
    );
  }

  /// =================================
  /// EMPLOYEE DOCUMENT TILE
  /// =================================
  Widget _buildDocumentTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required String path,
    required bool isDark,
  }) {
    final exist = path.isNotEmpty;

    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(horizontal: 0, vertical: 1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color:
                  isDark
                      ? Colors.blue.withValues(alpha: 0.15)
                      : exist
                      ? color.withValues(alpha: 0.15)
                      : Colors.grey.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Icon(icon, color: exist ? color : Colors.grey),
          ),

          const SizedBox(width: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                exist ? 'Tap to view' : 'Not Uploaded',
                style: subtitleTextStyle.copyWith(
                  fontWeight: FontWeight.normal,
                  fontSize: 13,
                  color: exist ? Colors.lightBlue : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
      trailing: Icon(
        exist ? Icons.open_in_new_rounded : Icons.upload_file_outlined,
        size: 18,
      ),
      onTap:
          !exist
              ? () {
                showToast('Document not available');
              }
              : () {
                _openDocument(context, path);
              },
    );
  }

  /// =================================
  /// OPEN DOCUMENT
  /// =================================
  Future<void> _openDocument(BuildContext context, String path) async {
    final baseUrl = ServiceApi().goBaseUrl;

    final url = Uri.parse(
      '${baseUrl!.endsWith('/') ? baseUrl : '$baseUrl/'}'
      '${path.startsWith('/') ? path.substring(1) : path}',
    );

    final fileName = path.split('/').last.split('?').first;
    final ext = fileName.split('.').last.toLowerCase();

    /// IMAGE PREVIEW
    if (['jpg', 'jpeg', 'png', 'webp'].contains(ext)) {
      await showDialog(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.95),
        barrierDismissible: true,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.zero,
            child: SafeArea(
              child: Stack(
                children: [
                  /// IMAGE VIEWER
                  Positioned.fill(
                    child: PhotoView(
                      imageProvider: NetworkImage(url.toString()),
                      backgroundDecoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                      minScale: PhotoViewComputedScale.contained,
                      initialScale: PhotoViewComputedScale.contained,
                      maxScale: PhotoViewComputedScale.covered * 3,
                      heroAttributes: PhotoViewHeroAttributes(
                        tag: 'document_$fileName',
                      ),
                      loadingBuilder: (context, event) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.broken_image_outlined,
                                color: Colors.white70,
                                size: 55,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Gagal memuat gambar',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  /// TOP BAR
                  Positioned(
                    top: 8,
                    left: 12,
                    right: 12,
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// BOTTOM INFO
                  Positioned(
                    bottom: 18,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.zoom_in,
                              color: Colors.white70,
                              size: 17,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Cubit untuk zoom • Geser untuk melihat',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      return;
    }

    /// OTHER DOCUMENT (PDF, ETC)
    try {
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        showToast('Tidak dapat membuka dokumen');
      }
    } catch (e) {
      showToast('Gagal membuka dokumen');
    }
  }
}
