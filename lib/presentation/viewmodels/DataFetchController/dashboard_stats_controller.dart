

import 'package:get/get.dart';
import 'package:qr_code_scanner/presentation/viewmodels/DataFetchController/attendance_controller.dart';
import 'package:qr_code_scanner/presentation/viewmodels/DataFetchController/fee_controller.dart';
import 'package:qr_code_scanner/presentation/viewmodels/DataFetchController/test_result_controller.dart';

class DashboardStatsController extends GetxController {
  final attendanceController = Get.put(AttendanceController());
  final testResultController = Get.put(TestResultController());
  final feeController = Get.put(FeesController());

  final isLoading = true.obs;

  final thisWeekAttendanceValue = 0.0.obs;
  final thisWeekAvgScoreValue = 0.0.obs;

  final attendanceChangeValue = '0%'.obs;
  final scoreChangeValue = '0%'.obs;

  final currentFeeStatusValue = 'Unpaid'.obs;
  final feeChangeTextValue = 'Pending'.obs;
  final rankChangeTextValue = '--'.obs;

  @override
  void onInit() {
    super.onInit();

    ever(attendanceController.attendanceDays, (_) {
      calculateStats();
    });

    ever(testResultController.results, (_) {
      calculateStats();
    });

    ever(feeController.fees, (_) {
      calculateStats();
    });

    loadDashboardStats();
  }

  Future<void> loadDashboardStats() async {
  try {
    isLoading.value = true;

    await attendanceController.fetchMonthlyAttendance();

    ever(attendanceController.attendanceDays, (_) {
      thisWeekAttendanceValue.value = thisWeekAttendance;
      attendanceChangeValue.value = attendanceChange;
    });

    calculateStats();

    print('DASHBOARD ATTENDANCE DAYS: ${attendanceController.attendanceDays.length}');
    print('DASHBOARD ATTENDANCE VALUE: ${thisWeekAttendanceValue.value}');
  } finally {
    isLoading.value = false;
  }
}

  void calculateStats() {
  thisWeekAttendanceValue.value = thisWeekAttendance;
  attendanceChangeValue.value = attendanceChange;

  thisWeekAvgScoreValue.value = thisWeekAvgScore;
  scoreChangeValue.value = scoreChange;

  currentFeeStatusValue.value = currentFeeStatus;
  feeChangeTextValue.value = feeChangeText;
  rankChangeTextValue.value = rankChangeText;

  print('CALCULATED ATTENDANCE: ${thisWeekAttendanceValue.value}');
}

  DateTime get startThisWeek {
    final now = DateTime.now();

    return DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
  }

  DateTime get endThisWeek {
    final now = DateTime.now();

    return DateTime(
      now.year,
      now.month,
      now.day,
      23,
      59,
      59,
    );
  }

  DateTime get startLastWeek {
    return startThisWeek.subtract(const Duration(days: 7));
  }

  DateTime get endLastWeek {
    return startThisWeek.subtract(const Duration(seconds: 1));
  }

  double get thisWeekAttendance {
    final weekDays = attendanceController.attendanceDays.where((e) {
      final status = e.status.toLowerCase();

      return e.date.isAfter(
            startThisWeek.subtract(const Duration(seconds: 1)),
          ) &&
          e.date.isBefore(
            endThisWeek.add(const Duration(seconds: 1)),
          ) &&
          (status == 'present' || status == 'absent');
    }).toList();

    if (weekDays.isEmpty) return 0;

    final present = weekDays.where((e) {
      return e.status.toLowerCase() == 'present';
    }).length;

    return (present / weekDays.length) * 100;
  }

  double get lastWeekAttendance {
    final weekDays = attendanceController.attendanceDays.where((e) {
      final status = e.status.toLowerCase();

      return e.date.isAfter(
            startLastWeek.subtract(const Duration(seconds: 1)),
          ) &&
          e.date.isBefore(
            endLastWeek.add(const Duration(seconds: 1)),
          ) &&
          (status == 'present' || status == 'absent');
    }).toList();

    if (weekDays.isEmpty) return 0;

    final present = weekDays.where((e) {
      return e.status.toLowerCase() == 'present';
    }).length;

    return (present / weekDays.length) * 100;
  }

  String get attendanceChange {
    final diff = thisWeekAttendance - lastWeekAttendance;

    if (diff == 0) return '0%';
    if (diff > 0) return '+${diff.toStringAsFixed(0)}%';

    return '${diff.toStringAsFixed(0)}%';
  }

  double get thisWeekAvgScore {
    final weekTests = testResultController.results.where((e) {
      return e.testDate.isAfter(
            startThisWeek.subtract(const Duration(seconds: 1)),
          ) &&
          e.testDate.isBefore(
            endThisWeek.add(const Duration(seconds: 1)),
          );
    }).toList();

    if (weekTests.isEmpty) return 0;

    final totalPercentage = weekTests.fold<double>(
      0,
      (sum, item) => sum + item.percentage,
    );

    return totalPercentage / weekTests.length;
  }

  double get lastWeekAvgScore {
    final weekTests = testResultController.results.where((e) {
      return e.testDate.isAfter(
            startLastWeek.subtract(const Duration(seconds: 1)),
          ) &&
          e.testDate.isBefore(
            endLastWeek.add(const Duration(seconds: 1)),
          );
    }).toList();

    if (weekTests.isEmpty) return 0;

    final totalPercentage = weekTests.fold<double>(
      0,
      (sum, item) => sum + item.percentage,
    );

    return totalPercentage / weekTests.length;
  }

  String get scoreChange {
    final diff = thisWeekAvgScore - lastWeekAvgScore;

    if (diff == 0) return '0%';
    if (diff > 0) return '+${diff.toStringAsFixed(0)}%';

    return '${diff.toStringAsFixed(0)}%';
  }

  String get currentFeeStatus {
    final now = DateTime.now();

    final monthKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final fee = feeController.fees.firstWhereOrNull(
      (e) => e.month == monthKey,
    );

    if (fee?.status.toLowerCase() == 'paid') {
      return 'Paid';
    }

    return 'Unpaid';
  }

  String get feeChangeText {
    final now = DateTime.now();

    final monthKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final fee = feeController.fees.firstWhereOrNull(
      (e) => e.month == monthKey,
    );

    if (fee?.status.toLowerCase() != 'paid') {
      return 'Pending';
    }

    final paidAt = fee?.paidAt;

    if (paidAt == null) return 'Paid';
    if (paidAt.day <= 10) return 'On Time';

    return 'Late';
  }

  int get thisWeekRank {
    final weekTests = testResultController.results.where((e) {
      return e.testDate.isAfter(
            startThisWeek.subtract(const Duration(seconds: 1)),
          ) &&
          e.testDate.isBefore(
            endThisWeek.add(const Duration(seconds: 1)),
          ) &&
          e.rank > 0;
    }).toList();

    if (weekTests.isEmpty) return 0;

    final totalRank = weekTests.fold<int>(
      0,
      (sum, item) => sum + item.rank,
    );

    return (totalRank / weekTests.length).round();
  }

  String get rankChangeText {
    return thisWeekRank == 0 ? '--' : '#$thisWeekRank';
  }
}