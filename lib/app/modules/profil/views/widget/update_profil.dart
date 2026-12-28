import 'dart:io';
import 'package:absensi/app/data/helper/app_colors.dart';
import 'package:absensi/app/data/model/login_model.dart';
import 'package:absensi/app/modules/add_pegawai/controllers/add_pegawai_controller.dart';
import 'package:absensi/app/modules/shared/container_main_color.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:datetime_picker_formfield/datetime_picker_formfield.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../data/helper/const.dart';
import '../../../../data/helper/custom_dialog.dart';
import '../../../../services/service_api.dart';
import '../../../shared/input_decoration.dart';
import 'profile_attachment_tile.dart';

class UpdateProfil extends GetView {
  UpdateProfil({super.key, this.userData});
  final Data? userData;
  final ctr = Get.find<AddPegawaiController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Ambil inset langsung dari FlutterView
    final view = View.of(context);
    final viewMedia = MediaQueryData.fromView(view);

    final keyboardHeight = viewMedia.viewInsets.bottom;
    final keyboardOpen = keyboardHeight > 0;

    final bottomPadding =
        keyboardOpen ? 8.0 : 68.0 + viewMedia.padding.bottom + 28.0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Profile', style: titleTextStyle.copyWith(fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0.0,
      ),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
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
          Padding(
            padding: const EdgeInsets.only(top: 100, left: 15, right: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Your Account',
                  style: subtitleTextStyle.copyWith(
                    fontSize: 18,
                    color: AppColors.contentColorWhite,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: bottomPadding),
                    child: Card(
                      color:
                          isDark
                              ? const Color(0xFF1E293B).withOpacity(0.78)
                              : Colors.white.withOpacity(0.82),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Profile",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Divider(height: 12),
                              Obx(
                                () => Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: 44,
                                            child: DropdownButtonFormField(
                                              value:
                                                  ctr.brandCabang.value == ""
                                                      ? null
                                                      : ctr.brandCabang.value,
                                              onChanged: (data) {
                                                ctr.store.clear();
                                                ctr.selectedCabang.value = "";
                                                ctr.cabangName.value = "";
                                                ctr.brandCabang.value = data!;
                                              },
                                              items:
                                                  ctr.listBrand
                                                      .map(
                                                        (e) => DropdownMenuItem(
                                                          value:
                                                              e.brandCabang!
                                                                  .toString(),
                                                          child: Text(
                                                            e.brandCabang!,
                                                          ),
                                                        ),
                                                      )
                                                      .toList(),
                                              decoration: inputDecoration(
                                                label: 'Brand',
                                                isDark: isDark,
                                                context: context,
                                              ),
                                              dropdownColor:
                                                  isDark
                                                      ? Colors.black
                                                      : Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            height: 44,
                                            child: FutureBuilder(
                                              future: ctr.getCabang(),
                                              builder: (context, snapshot) {
                                                if (snapshot.hasData) {
                                                  var dataCabang =
                                                      snapshot.data;
                                                  List<String> allStore =
                                                      <String>[];
                                                  dataCabang!.map((data) {
                                                    allStore.add(
                                                      data.namaCabang!,
                                                    );
                                                  }).toList();
                                                  return TypeAheadFormField<
                                                    String
                                                  >(
                                                    autoFlipDirection: true,
                                                    textFieldConfiguration:
                                                        TextFieldConfiguration(
                                                          controller: ctr.store,
                                                          decoration:
                                                              inputDecoration(
                                                                label: 'Branch',
                                                                isDark: isDark,
                                                                context:
                                                                    context,
                                                              ),
                                                        ),
                                                    suggestionsCallback: (
                                                      pattern,
                                                    ) {
                                                      return allStore.where(
                                                        (option) => option
                                                            .toLowerCase()
                                                            .contains(
                                                              pattern
                                                                  .toLowerCase(),
                                                            ),
                                                      );
                                                    },
                                                    itemBuilder: (
                                                      context,
                                                      suggestion,
                                                    ) {
                                                      return ListTile(
                                                        tileColor:
                                                            isDark
                                                                ? Colors.black
                                                                : Colors.white,
                                                        title: Text(suggestion),
                                                      );
                                                    },
                                                    onSuggestionSelected: (
                                                      suggestion,
                                                    ) {
                                                      ctr.store.text =
                                                          suggestion;
                                                      for (
                                                        int i = 0;
                                                        i < dataCabang.length;
                                                        i++
                                                      ) {
                                                        if (dataCabang[i]
                                                                .namaCabang ==
                                                            suggestion) {
                                                          ctr
                                                                  .selectedCabang
                                                                  .value =
                                                              dataCabang[i]
                                                                  .kodeCabang!;
                                                          ctr.cabangName.value =
                                                              dataCabang[i]
                                                                  .namaCabang!;
                                                          ctr.lat.value =
                                                              dataCabang[i]
                                                                  .lat!;
                                                          ctr.long.value =
                                                              dataCabang[i]
                                                                  .long!;
                                                          ctr.cvrArea.value =
                                                              dataCabang[i]
                                                                  .cvrArea!;
                                                        }
                                                      }
                                                    },
                                                  );
                                                } else if (snapshot.hasError) {
                                                  return Text(
                                                    '${snapshot.error}',
                                                  );
                                                }
                                                return const Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Center(
                                                      child:
                                                          CupertinoActivityIndicator(),
                                                    ),
                                                    SizedBox(width: 5),
                                                    Text('Loading...'),
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    InkWell(
                                      onTap: () => ctr.uploadImageProfile(),
                                      child: ClipRect(
                                        child: GetBuilder<AddPegawaiController>(
                                          builder: (c) {
                                            if (c.image != null ||
                                                c.webImage.isNotEmpty) {
                                              return kIsWeb
                                                  ? Container(
                                                    height: 100,
                                                    width: 100,
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[300],
                                                    ),
                                                    child: Image.memory(
                                                      c.webImage,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  )
                                                  : Stack(
                                                    children: [
                                                      Container(
                                                        height: 100,
                                                        width: 100,
                                                        decoration:
                                                            BoxDecoration(
                                                              color:
                                                                  Colors
                                                                      .grey[300],
                                                            ),
                                                        child: Image.file(
                                                          File(c.image!.path),
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                      const Positioned(
                                                        right: 0,
                                                        bottom: 0,
                                                        child: Icon(
                                                          Icons
                                                              .camera_alt_rounded,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                            } else {
                                              return Stack(
                                                children: [
                                                  Container(
                                                    height: 95,
                                                    width: 95,
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[300],
                                                    ),
                                                    child:
                                                        userData!.foto != ""
                                                            ? Image.network(
                                                              "${ServiceApi().goBaseUrl}${userData!.foto}",
                                                              fit: BoxFit.cover,
                                                            )
                                                            : Image.network(
                                                              "https://ui-avatars.com/api/?name=${userData!.nama}",
                                                              fit: BoxFit.cover,
                                                            ),
                                                  ),
                                                  const Positioned(
                                                    right: 0,
                                                    bottom: 0,
                                                    child: Icon(
                                                      Icons.camera_alt_rounded,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 44,
                                child: TextField(
                                  controller: ctr.name,
                                  decoration: inputDecoration(
                                    label: 'Full Name',
                                    isDark: isDark,
                                    context: context,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: SizedBox(
                                      height: 44,
                                      child: TextField(
                                        controller: ctr.telp,
                                        keyboardType: TextInputType.phone,
                                        decoration: inputDecoration(
                                          label: 'Phone No',
                                          // hint: userData?.noTelp ?? '',
                                          isDark: isDark,
                                          context: context,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    flex: 2,
                                    child: SizedBox(
                                      height: 44,
                                      child: DateTimeField(
                                        controller: ctr.joinDate,
                                        style: const TextStyle(fontSize: 15),
                                        decoration: inputDecoration(
                                          label: 'Join Date',
                                          hint: 'Join Date',
                                          isDark: isDark,
                                          context: context,
                                        ),
                                        format: DateFormat("yyyy-MM-dd"),
                                        onShowPicker: (context, currentValue) {
                                          return showDatePicker(
                                            context: context,
                                            firstDate: DateTime(1900),
                                            initialDate:
                                                currentValue ?? DateTime.now(),
                                            lastDate: DateTime(2100),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 44,
                                child: FutureBuilder(
                                  future: ctr.getLevel(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      var dataLevel = snapshot.data;
                                      List<String> allLevel = <String>[];
                                      dataLevel!.map((data) {
                                        allLevel.add(data.namaLevel!);
                                      }).toList();
                                      return TypeAheadFormField<String>(
                                        autoFlipDirection: true,
                                        hideOnEmpty: true,
                                        hideOnLoading: true,
                                        hideOnError: true,
                                        suggestionsBoxDecoration:
                                            SuggestionsBoxDecoration(
                                              elevation: 10,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                        textFieldConfiguration:
                                            TextFieldConfiguration(
                                              controller: ctr.level,
                                              decoration: inputDecoration(
                                                label: 'User Level',
                                                suffixIcon: const Icon(
                                                  Icons
                                                      .highlight_remove_rounded,
                                                ),
                                                onPressed:
                                                    () => ctr.level.clear(),
                                                isDark: isDark,
                                                context: context,
                                              ),
                                            ),
                                        suggestionsCallback: (pattern) {
                                          return allLevel.where(
                                            (option) =>
                                                option.toLowerCase().contains(
                                                  pattern.toLowerCase(),
                                                ),
                                          );
                                        },
                                        itemBuilder: (context, suggestion) {
                                          return ListTile(
                                            tileColor:
                                                isDark
                                                    ? Colors.black
                                                    : Colors.white,
                                            title: Text(suggestion),
                                          );
                                        },
                                        onSuggestionSelected: (suggestion) {
                                          ctr.level.text = suggestion;
                                          for (
                                            int i = 0;
                                            i < dataLevel.length;
                                            i++
                                          ) {
                                            if (dataLevel[i].namaLevel ==
                                                suggestion) {
                                              ctr.selectedLevel.value =
                                                  dataLevel[i].id!;
                                              ctr.levelName.value =
                                                  dataLevel[i].namaLevel!;
                                              ctr.vst.value =
                                                  dataLevel[i].visit!;
                                              ctr.cekStok.value =
                                                  dataLevel[i].cekStok!;
                                            }
                                          }
                                        },
                                      );
                                    } else if (snapshot.hasError) {
                                      return Text('${snapshot.error}');
                                    }
                                    return const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Center(
                                          child: CupertinoActivityIndicator(),
                                        ),
                                        SizedBox(width: 5),
                                        Text('Loading...'),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Emergency Contact",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Divider(height: 12),
                              SizedBox(
                                height: 44,
                                child: TextField(
                                  controller: ctr.emrName,
                                  decoration: inputDecoration(
                                    label: 'Name',
                                    isDark: isDark,
                                    context: context,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 44,
                                child: TextField(
                                  controller: ctr.emrNo,
                                  keyboardType: TextInputType.phone,
                                  decoration: inputDecoration(
                                    label: 'Contact Number',
                                    isDark: isDark,
                                    context: context,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Required Documents",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Divider(height: 12),
                              ProfileAttachmentTile(
                                isDark: isDark,
                                title: "KTP",
                                icon: Icons.badge_outlined,
                                color: AppColors.contentColorBlue,
                                fileName: ctr.ktpFileName,
                                onPressed: () => ctr.pickKtp(),
                                data: userData?.ktp ?? '',
                              ),
                              ProfileAttachmentTile(
                                isDark: isDark,
                                title: "Foto Full Body",
                                icon: Icons.emoji_people,
                                color: AppColors.contentColorOrange,
                                fileName: ctr.ffbFileName,
                                onPressed: () => ctr.pickFfb(),
                                data: userData?.ffb ?? '',
                              ),
                              ProfileAttachmentTile(
                                isDark: isDark,
                                title: "Kartu Keluarga",
                                icon: Icons.groups_outlined,
                                color: AppColors.contentColorCyan,
                                fileName: ctr.kkFileName,
                                onPressed: () => ctr.pickKk(),
                                data: userData?.kk ?? '',
                              ),
                              ProfileAttachmentTile(
                                isDark: isDark,
                                title: "NPWP",
                                icon: Icons.receipt_long_outlined,
                                color: AppColors.contentColorOrange,
                                fileName: ctr.npwpFileName,
                                onPressed: () => ctr.pickNpwp(),
                                data: userData?.npwp ?? '',
                              ),
                              const SizedBox(height: 20),
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Additional Documents",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Divider(height: 12),
                              ProfileAttachmentTile(
                                isDark: isDark,
                                title: "Training certificate",
                                icon: Icons.workspace_premium_outlined,
                                color: AppColors.contentColorPurple,
                                fileName: ctr.sertifikatFileName,
                                onPressed: () => ctr.pickSertPel(),
                                data: userData?.sertifikat ?? '',
                              ),
                              ProfileAttachmentTile(
                                isDark: isDark,
                                title: "Covid Vaccine Certificate",
                                icon: Icons.health_and_safety_outlined,
                                color: AppColors.contentColorGreenAccent,
                                fileName: ctr.vaksinFileName,
                                onPressed: () => ctr.pickSertCovid(),
                                data: userData?.vaksin ?? '',
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                ),
                                child: ContainerMainColor(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  radius: 30,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      backgroundColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      minimumSize: Size(Get.size.width / 2, 50),
                                    ),
                                    onPressed: () async {
                                      ctr.isLoading.value = true;
                                      final result = await ctr.addUpdatePegawai(
                                        context,
                                        "update",
                                        userData!,
                                        isDark,
                                      );
                                      ctr.isLoading.value = false;
                                      if (result == true) {
                                        Get.back(); // balik ke halaman sebelumnya
                                        succesDialog(
                                          context: Get.context!,
                                          pageAbsen: "N",
                                          desc: "Data berhasil diperbarui",
                                          type: DialogType.success,
                                          title: 'SUKSES',
                                          btnOkOnPress: () {
                                            Navigator.pop(
                                              context,
                                            ); // balik ke halaman profile
                                          },
                                          isDark: isDark,
                                        );
                                      }
                                    },
                                    child: Obx(
                                      () =>
                                          ctr.isLoading.value
                                              ? Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const Text('LOADING...   '),
                                                  SizedBox(
                                                    height: 20,
                                                    width: 20,
                                                    child:
                                                        Platform.isAndroid
                                                            ? const CircularProgressIndicator(
                                                              color:
                                                                  AppColors
                                                                      .contentColorWhite,
                                                            )
                                                            : const CupertinoActivityIndicator(),
                                                  ),
                                                ],
                                              )
                                              : const Text(
                                                'UPDATE',
                                                style: TextStyle(
                                                  color:
                                                      AppColors.mainTextColor1,
                                                ),
                                              ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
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
