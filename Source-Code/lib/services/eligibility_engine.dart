import '../models/eligibility_rule.dart';
import '../models/student_profile.dart';

/// Pure deterministic eligibility evaluator.
///
/// Compares [StudentProfile] against [EligibilityRule] and returns
/// [EligibilityStatus.eligible], [EligibilityStatus.notEligible], or
/// [EligibilityStatus.needsVerification] with human-readable reasons.
/// Never converts or assumes equivalence between CGPA and percentage.
class EligibilityEngine {
  const EligibilityEngine();

  EligibilityResult evaluate({
    required StudentProfile? profile,
    required EligibilityRule rule,
  }) {
    final reasons = <String>[];
    var hasMissingVerification = false;

    if (profile == null) {
      return const EligibilityResult(
        status: EligibilityStatus.needsVerification,
        reasons: ['Student profile has not been filled in yet.'],
      );
    }

    if (rule.allowedDegrees.isNotEmpty) {
      final degree = profile.degree?.trim();
      if (degree == null || degree.isEmpty) {
        hasMissingVerification = true;
        reasons.add('Degree is missing; required: ${rule.allowedDegrees.join(", ")}.');
      } else if (!rule.allowedDegrees
          .any((d) => d.toLowerCase() == degree.toLowerCase())) {
        return EligibilityResult(
          status: EligibilityStatus.notEligible,
          reasons: [
            'Degree "$degree" is outside allowed degrees (${rule.allowedDegrees.join(", ")}).',
          ],
        );
      }
    }

    if (rule.allowedDepartments.isNotEmpty) {
      final dept = profile.department?.trim();
      if (dept == null || dept.isEmpty) {
        hasMissingVerification = true;
        reasons.add('Department is missing; eligible branches: ${rule.allowedDepartments.join(", ")}.');
      } else if (!rule.allowedDepartments
          .any((d) => d.toLowerCase() == dept.toLowerCase())) {
        return EligibilityResult(
          status: EligibilityStatus.notEligible,
          reasons: [
            'Department "$dept" is not listed in eligible branches (${rule.allowedDepartments.join(", ")}).',
          ],
        );
      }
    }

    if (rule.graduationYears.isNotEmpty) {
      final year = profile.graduationYear;
      if (year == null) {
        hasMissingVerification = true;
        reasons.add('Graduation year is missing; required: ${rule.graduationYears.join(", ")}.');
      } else if (!rule.graduationYears.contains(year)) {
        return EligibilityResult(
          status: EligibilityStatus.notEligible,
          reasons: [
            'Graduation year $year does not match required ${rule.graduationYears.join(", ")}.',
          ],
        );
      }
    }

    if (rule.minCgpa != null) {
      final cgpa = profile.cgpa;
      if (cgpa == null) {
        hasMissingVerification = true;
        reasons.add(
          'CGPA is required (min ${rule.minCgpa!.toStringAsFixed(2)}); percentage is not converted to CGPA.',
        );
      } else if (cgpa < rule.minCgpa!) {
        return EligibilityResult(
          status: EligibilityStatus.notEligible,
          reasons: [
            'CGPA ${cgpa.toStringAsFixed(2)} is below minimum ${rule.minCgpa!.toStringAsFixed(2)}.',
          ],
        );
      }
    }

    if (rule.minPercentage != null) {
      final pct = profile.percentage;
      if (pct == null) {
        hasMissingVerification = true;
        reasons.add(
          'Percentage is required (min ${rule.minPercentage!.toStringAsFixed(1)}%); CGPA is not converted to percentage.',
        );
      } else if (pct < rule.minPercentage!) {
        return EligibilityResult(
          status: EligibilityStatus.notEligible,
          reasons: [
            'Percentage ${pct.toStringAsFixed(1)}% is below minimum ${rule.minPercentage!.toStringAsFixed(1)}%.',
          ],
        );
      }
    }

    if (rule.maxBacklogs != null) {
      final backlogs = profile.backlogs;
      if (backlogs == null) {
        hasMissingVerification = true;
        reasons.add('Active backlog count is missing (max allowed: ${rule.maxBacklogs}).');
      } else if (backlogs > rule.maxBacklogs!) {
        return EligibilityResult(
          status: EligibilityStatus.notEligible,
          reasons: [
            'Backlogs ($backlogs) exceed maximum allowed (${rule.maxBacklogs}).',
          ],
        );
      }
    }

    if (hasMissingVerification) {
      return EligibilityResult(
        status: EligibilityStatus.needsVerification,
        reasons: reasons,
      );
    }

    return const EligibilityResult(
      status: EligibilityStatus.eligible,
      reasons: ['Meets all configured eligibility criteria for this drive.'],
    );
  }
}
