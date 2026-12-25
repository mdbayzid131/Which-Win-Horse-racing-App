import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:which_win/app/routes/app_pages.dart';
import 'package:which_win/data/models/race_details_model.dart';
import '../controllers/race_analysis_controller.dart';

class RaceAnalysisView extends GetView<RaceAnalysisController> {
  const RaceAnalysisView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2DD4BF)),
              ),
            );
          }

          final details = controller.raceDetails.value;
          if (details == null) {
            return Center(
              child: Text(
                'failed_load_analysis'.tr,
                style: const TextStyle(color: Colors.white38),
              ),
            );
          }

          final entries = List<RaceEntry>.from(details.entries ?? []);
          entries.sort((a, b) => (a.rank ?? 999).compareTo(b.rank ?? 999));

          final sortedResults = List<RaceResult>.from(details.results ?? []);
          sortedResults.sort((a, b) => (a.position ?? 999).compareTo(b.position ?? 999));

          final hasResults = sortedResults.isNotEmpty;
          final winnerResult = hasResults
              ? (sortedResults.firstWhereOrNull((r) => r.position == 1) ?? sortedResults.first)
              : null;

          final winnerEntry = winnerResult != null
              ? entries.firstWhereOrNull(
                  (e) =>
                      (winnerResult.horse?.id != null && e.horseId == winnerResult.horse?.id) ||
                      (winnerResult.horse?.name != null &&
                          e.horse?.name?.toLowerCase() == winnerResult.horse?.name?.toLowerCase()),
                )
              : null;

          final winnerName = winnerResult?.horse?.name ?? 'Result Pending';
          final winnerJockeyName =
              winnerResult?.jockey?.name ?? winnerEntry?.jockey?.name ?? winnerEntry?.jockeyName;
          final winnerSp = winnerResult?.sp;
          final winnerTime = winnerResult?.time;

          final country = details.country ?? 'Unknown';
          final flagCode = _getFlagCode(country);
          final dateStr = details.date != null ? details.date!.split('T').first : '';

          final topPick = entries.isNotEmpty ? entries[0] : null;
          final secondPick = entries.length > 1 ? entries[1] : null;

          final topPickScore = topPick?.normalizedScore ?? 0.0;
          final topPickName = topPick?.horse?.name ?? 'Top Pick';
          final secondPickName = secondPick?.horse?.name ?? 'Contender 2';

          final topPickHit = hasResults &&
              topPick?.horse?.name != null &&
              winnerResult?.horse?.name?.toLowerCase() == topPick?.horse?.name?.toLowerCase();

          final topHorseObj = topPick?.horse;
          final secondHorseObj = secondPick?.horse;

          final topWins = topHorseObj?.wins ?? 0;
          final topTotal = topHorseObj?.totalRaces ?? 0;
          final topSeconds = topHorseObj?.seconds ?? 0;
          final topOthers = (topTotal - topWins - topSeconds).clamp(0, 9999);

          final secondWins = secondHorseObj?.wins ?? 0;
          final secondTotal = secondHorseObj?.totalRaces ?? 0;
          final secondSeconds = secondHorseObj?.seconds ?? 0;
          final secondOthers = (secondTotal - secondWins - secondSeconds).clamp(0, 9999);

          final showComparison = topPick != null &&
              secondPick != null &&
              (topTotal > 0 || secondTotal > 0);

          return SingleChildScrollView(
            child: Column(
              children: [
                // Top Header Section
                Stack(
                  children: [
                    Container(
                      height: 340.h,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/images/race_analysis_header.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.black.withValues(alpha: 0.92),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.arrow_back_ios_new,
                                    color: Colors.white,
                                    size: 20.sp,
                                  ),
                                  onPressed: () => Get.back(),
                                ),
                                const Spacer(),
                                Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: const BoxDecoration(
                                    color: Colors.white12,
                                    shape: BoxShape.circle,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20.r),
                                    child: Image.network(
                                      'https://flagcdn.com/w80/$flagCode.png',
                                      width: 24.w,
                                      height: 24.w,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey[900],
                                        child: const Icon(Icons.flag, color: Colors.white24),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  country,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                SizedBox(width: 40.w),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              details.location ?? '',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '$dateStr • ${details.time ?? ''}',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B5E20).withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                details.status ?? 'FINISHED',
                                style: TextStyle(
                                  color: const Color(0xFF81C784),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              padding: EdgeInsets.all(18.w),
                              decoration: BoxDecoration(
                                color: hasResults
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFF1E293B),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                hasResults
                                    ? Icons.emoji_events_rounded
                                    : Icons.hourglass_bottom_rounded,
                                color: Colors.white,
                                size: 36.sp,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              winnerName,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (winnerJockeyName != null && winnerJockeyName.isNotEmpty)
                              Text(
                                '${'jockey'.tr}$winnerJockeyName',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13.sp,
                                ),
                              ),
                            if (hasResults &&
                                ((winnerSp != null && winnerSp.isNotEmpty) ||
                                    (winnerTime != null && winnerTime.isNotEmpty)))
                              Padding(
                                padding: EdgeInsets.only(top: 6.h),
                                child: Text(
                                  [
                                    if (winnerSp != null && winnerSp.isNotEmpty) 'SP: $winnerSp',
                                    if (winnerTime != null && winnerTime.isNotEmpty) winnerTime,
                                  ].join('  •  '),
                                  style: TextStyle(
                                    color: const Color(0xFFFBBF24),
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Official Podium (1st / 2nd / 3rd) or Top Contenders
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasResults ? 'Official Podium' : 'Top AI Contenders',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: hasResults
                            ? List.generate(3, (i) {
                                final res = i < sortedResults.length ? sortedResults[i] : null;
                                final entry = res != null
                                    ? entries.firstWhereOrNull(
                                        (e) =>
                                            (res.horse?.id != null &&
                                                e.horseId == res.horse?.id) ||
                                            (res.horse?.name != null &&
                                                e.horse?.name?.toLowerCase() ==
                                                    res.horse?.name?.toLowerCase()),
                                      )
                                    : null;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(right: i < 2 ? 8.w : 0),
                                    child: _buildPodiumCard(
                                      placeIndex: i,
                                      horseName: res?.horse?.name ?? '—',
                                      jockeyName:
                                          res?.jockey?.name ?? entry?.jockey?.name ?? entry?.jockeyName ?? '',
                                      badgeText: (res?.sp != null && res!.sp!.isNotEmpty)
                                          ? 'SP ${res.sp}'
                                          : (res?.btn ?? ''),
                                    ),
                                  ),
                                );
                              })
                            : List.generate(3, (i) {
                                final entry = i < entries.length ? entries[i] : null;
                                final score = entry?.normalizedScore ?? 0.0;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(right: i < 2 ? 8.w : 0),
                                    child: _buildPodiumCard(
                                      placeIndex: i,
                                      horseName: entry?.horse?.name ?? '—',
                                      jockeyName: entry?.jockey?.name ?? entry?.jockeyName ?? '',
                                      badgeText: score > 0 ? '${score.toInt()}%' : '',
                                    ),
                                  ),
                                );
                              }),
                      ),
                      SizedBox(height: 18.h),

                      // AI Top Pick & Confidence Summary
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F1419),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'which_win_tahmini'.tr,
                                    style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    topPick != null ? topPickName : 'Pending',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (topPickHit)
                                    Padding(
                                      padding: EdgeInsets.only(top: 4.h),
                                      child: Text(
                                        'Winner Matched ✓',
                                        style: TextStyle(
                                          color: const Color(0xFF2DD4BF),
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFF003D33),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    topPickScore > 0
                                        ? '${topPickScore.toInt()}%'
                                        : '${details.riskRate ?? 65}%',
                                    style: TextStyle(
                                      color: const Color(0xFF2DD4BF),
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'guven_seviyesi'.tr,
                                    style: TextStyle(color: Colors.white54, fontSize: 9.sp),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 18.h),
                      Row(
                        children: [
                          _buildActionButton(
                            'racing_details'.tr,
                            true,
                            onTap: () => Get.toNamed(
                              AppRoutes.RACE_DETAILS,
                              arguments: controller.race.value,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Bottom Contender Career Comparison (only shown when career data exists)
                if (showComparison)
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1419),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'yapay_zeka_tahmini'.tr,
                          style: TextStyle(color: Colors.white38, fontSize: 12.sp),
                        ),
                        SizedBox(height: 16.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Expanded(
                              child: Text(
                                topPickName,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _tableHeaderStyle(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                secondPickName,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _tableHeaderStyle(),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        _buildAnalysisRow('$topWins', 'galip'.tr, '$secondWins'),
                        _buildAnalysisRow('$topSeconds', 'berabere'.tr, '$secondSeconds'),
                        _buildAnalysisRow('$topOthers', 'maglup'.tr, '$secondOthers'),
                      ],
                    ),
                  ),
                SizedBox(height: 32.h),
              ],
            ),
          );
        }),
      ),
    );
  }

  String _getFlagCode(String countryName) {
    final c = countryName.trim().toLowerCase();
    const map = <String, String>{
      'united kingdom': 'gb', 'uk': 'gb', 'great britain': 'gb', 'gb': 'gb', 'eng': 'gb',
      'france': 'fr', 'fr': 'fr',
      'turkey': 'tr', 'tr': 'tr', 'tur': 'tr', 'türkiye': 'tr',
      'united states': 'us', 'usa': 'us', 'us': 'us',
      'ireland': 'ie', 'ire': 'ie', 'ie': 'ie', 'eire': 'ie',
      'australia': 'au', 'aus': 'au', 'au': 'au',
      'germany': 'de', 'ger': 'de', 'deu': 'de',
      'hong kong': 'hk', 'hk': 'hk',
      'japan': 'jp', 'jpn': 'jp',
      'south korea': 'kr', 'kor': 'kr',
      'sweden': 'se', 'swe': 'se',
      'south africa': 'za', 'rsa': 'za',
      'united arab emirates': 'ae', 'uae': 'ae',
      'argentina': 'ar', 'arg': 'ar',
      'canada': 'ca', 'can': 'ca',
      'india': 'in', 'ind': 'in',
      'italy': 'it', 'ity': 'it',
      'spain': 'es', 'spa': 'es',
      'brazil': 'br', 'br': 'br',
      'singapore': 'sg', 'sin': 'sg',
      'saudi arabia': 'sa', 'sau': 'sa',
      'uruguay': 'uy', 'uru': 'uy',
    };
    if (map.containsKey(c)) return map[c]!;
    for (final entry in map.entries) {
      if (c.contains(entry.key)) return entry.value;
    }
    return 'gb';
  }

  TextStyle _tableHeaderStyle() => TextStyle(
        color: Colors.white,
        fontSize: 15.sp,
        fontWeight: FontWeight.bold,
      );

  Widget _buildPodiumCard({
    required int placeIndex,
    required String horseName,
    required String jockeyName,
    required String badgeText,
  }) {
    final labels = ['1st', '2nd', '3rd'];
    final colors = [
      const Color(0xFFF59E0B), // Gold
      const Color(0xFF94A3B8), // Silver
      const Color(0xFFD97706), // Bronze
    ];
    final accent = colors[placeIndex.clamp(0, 2)];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1419),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: placeIndex == 0 ? accent : Colors.white12,
          width: placeIndex == 0 ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              labels[placeIndex.clamp(0, 2)],
              style: TextStyle(
                color: accent,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            horseName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (jockeyName.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              jockeyName,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white54, fontSize: 10.sp),
            ),
          ],
          if (badgeText.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              badgeText,
              style: TextStyle(
                color: const Color(0xFF2DD4BF),
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String text,
    bool isSelected, {
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: const Color(0xFF003D33),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: const Color(0xFF2DD4BF),
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisRow(String left, String label, String right) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            left,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: Colors.white38, fontSize: 14.sp),
          ),
          Text(
            right,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
