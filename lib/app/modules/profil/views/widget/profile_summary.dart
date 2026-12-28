import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';

import '../../../home/controllers/home_controller.dart';

Widget buildProfileSummary({
  required dynamic listDataUser,
  required bool isDark,
  required HomeController homeC,
  required BuildContext context,
}) {
  return Obx(() {
    final data = homeC.summary.value;
    final loading = homeC.isLoadingSummary.value;
    final error = homeC.isErrorSummary.value;
    final selectedMonth = homeC.selectedSummaryMonth.value;

    final locations = data.locations;

    final allMarkers =
        locations
            .expand((location) => location.markers)
            .where(
              (marker) =>
                  marker.latitude >= -90 &&
                  marker.latitude <= 90 &&
                  marker.longitude >= -180 &&
                  marker.longitude <= 180,
            )
            .toList();

    final mapCenter =
        allMarkers.isNotEmpty
            ? LatLng(allMarkers.first.latitude, allMarkers.first.longitude)
            : const LatLng(-6.200000, 106.816666);

    return RefreshIndicator(
      onRefresh: () => homeC.getSummary(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
        children: [
          /// TITLE
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: Colors.blue),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'MONTHLY SUMMARY',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Refresh Summary',
                onPressed: loading ? null : () => homeC.getSummary(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          const SizedBox(height: 8),

          /// MONTH PICKER
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final picked = await showMonthPicker(
                context: context,
                initialDate: selectedMonth,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                monthPickerDialogSettings: const MonthPickerDialogSettings(
                  headerSettings: PickerHeaderSettings(
                    headerBackgroundColor: Colors.blue,
                    // headerTextColor: Colors.white,
                  ),
                  dialogSettings: PickerDialogSettings(
                    dialogRoundedCornersRadius: 20,
                  ),
                ),
              );

              if (picked != null) {
                await homeC.changeSummaryMonth(
                  DateTime(picked.year, picked.month),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color:
                    isDark
                        ? Colors.white.withValues(alpha: 0.07)
                        : Colors.blue.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Colors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      DateFormat('MMMM yyyy', 'id_ID').format(selectedMonth),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// LOADING
          if (loading && locations.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 45),
              child: Center(child: CircularProgressIndicator()),
            )
          /// ERROR
          else if (error && locations.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    color: Colors.red,
                    size: 35,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Failed to retrieve summary',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => homeC.getSummary(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ],
              ),
            )
          else ...[
            /// TOTAL ACTIVITY
            _summaryStatCard(
              title: 'Total Activity',
              value: data.totalActivity.toString(),
              subtitle: 'Activities this month',
              icon: Icons.fact_check_outlined,
              color: Colors.blue,
              isDark: isDark,
            ),

            const SizedBox(height: 10),

            /// CUTI & IZIN
            Row(
              children: [
                Expanded(
                  child: _summaryStatCard(
                    title: 'Leave',
                    value: '${data.totalCutiHari}',
                    subtitle: 'approved',
                    icon: Icons.work_off_rounded,
                    color: Colors.orange,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryStatCard(
                    title: 'Permits',
                    value: '${data.totalIzin}',
                    subtitle: 'approved',
                    icon: Icons.event_available_outlined,
                    color: Colors.green,
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// MAP TITLE
            Row(
              children: [
                const Icon(Icons.map_outlined, color: Colors.blue),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'ACTIVITY MAP',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Text(
                  '${allMarkers.length} points',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),

            const SizedBox(height: 10),

            /// MAP
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 230,
                child:
                    allMarkers.isEmpty
                        ? Container(
                          color:
                              isDark
                                  ? Colors.blueGrey.shade900
                                  : Colors.grey.shade200,
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_off_outlined,
                                  size: 35,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No location coordinates yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        )
                        : FlutterMap(
                          options: MapOptions(
                            initialCenter: mapCenter,
                            initialZoom: 12,
                            minZoom: 4,
                            maxZoom: 18,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.absensi.urbanco',
                            ),

                            MarkerLayer(
                              markers:
                                  allMarkers.map((marker) {
                                    return Marker(
                                      point: LatLng(
                                        marker.latitude,
                                        marker.longitude,
                                      ),
                                      width: 45,
                                      height: 50,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: Colors.blue,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 2,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.25),
                                                  blurRadius: 5,
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.location_on,
                                              color: Colors.white,
                                              size: 17,
                                            ),
                                          ),
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: const BoxDecoration(
                                              color: Colors.blue,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                            ),

                            const RichAttributionWidget(
                              attributions: [
                                TextSourceAttribution(
                                  '© OpenStreetMap contributors',
                                ),
                              ],
                            ),
                          ],
                        ),
              ),
            ),

            const SizedBox(height: 20),

            /// LOCATION LIST
            const Row(
              children: [
                Icon(Icons.store_outlined, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'ACTIVITY BY LOCATION',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),

            const SizedBox(height: 10),

            if (locations.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'There is no activity this month yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...locations.map((location) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.grey.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.location_on_outlined,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              location.namaCabang,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              location.kodeCabang,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              '${location.markers.length} GPS points',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${location.total}x',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],

          if (loading && locations.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(10),
              child: Center(child: LinearProgressIndicator()),
            ),
        ],
      ),
    );
  });
}

/// SUMMARY STAT CARD
Widget _summaryStatCard({
  required String title,
  required String value,
  required String subtitle,
  required IconData icon,
  required Color color,
  required bool isDark,
}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color:
          isDark
              ? Colors.white.withValues(alpha: 0.05)
              : color.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: color.withValues(alpha: 0.20)),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: color, size: 23),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
