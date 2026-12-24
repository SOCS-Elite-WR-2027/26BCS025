import '../models/drive.dart';
import '../models/student_profile.dart';

class EligibilityResult {
  const EligibilityResult({required this.eligible, required this.reasons});

  final bool eligible;
  final List<String> reasons;
}

EligibilityResult checkEligibility(Drive drive, StudentProfile profile) {
  final reasons = <String>[];

  if (profile.cgpa < drive.minCgpa) {
    reasons.add('Requires ${drive.minCgpa.toStringAsFixed(1)} CGPA (you have ${profile.cgpa.toStringAsFixed(1)})');
  }
  if (!drive.allowedBranches.contains(profile.branch)) {
    reasons.add('Open to ${drive.allowedBranches.join(', ')}');
  }
  if (profile.backlogs > drive.maxBacklogs) {
    reasons.add('Allows up to ${drive.maxBacklogs} backlog(s)');
  }

  return EligibilityResult(eligible: reasons.isEmpty, reasons: reasons);
}
