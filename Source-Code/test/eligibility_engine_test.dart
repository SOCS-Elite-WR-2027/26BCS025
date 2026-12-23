import 'package:campus_place/models/eligibility_rule.dart';
import 'package:campus_place/models/student_profile.dart';
import 'package:campus_place/services/eligibility_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = EligibilityEngine();
  final now = DateTime(2026, 12, 21);

  group('EligibilityEngine', () {
    const sampleRule = EligibilityRule(
      allowedDegrees: ['B.Tech', 'B.E.'],
      allowedDepartments: ['CSE', 'IT'],
      graduationYears: [2027],
      minCgpa: 7.5,
      maxBacklogs: 0,
    );

    test('returns needsVerification when profile is null', () {
      final result = engine.evaluate(profile: null, rule: sampleRule);
      expect(result.status, EligibilityStatus.needsVerification);
      expect(result.reasons, isNotEmpty);
    });

    test('returns eligible on exact boundary values', () {
      final profile = StudentProfile(
        degree: 'B.Tech',
        department: 'CSE',
        graduationYear: 2027,
        cgpa: 7.5,
        backlogs: 0,
        updatedAt: now,
      );
      final result = engine.evaluate(profile: profile, rule: sampleRule);
      expect(result.status, EligibilityStatus.eligible);
    });

    test('returns notEligible when CGPA is below threshold or backlog exceeds', () {
      final lowCgpa = StudentProfile(
        degree: 'B.Tech',
        department: 'CSE',
        graduationYear: 2027,
        cgpa: 7.49,
        backlogs: 0,
        updatedAt: now,
      );
      expect(
        engine.evaluate(profile: lowCgpa, rule: sampleRule).status,
        EligibilityStatus.notEligible,
      );

      final extraBacklogs = StudentProfile(
        degree: 'B.Tech',
        department: 'CSE',
        graduationYear: 2027,
        cgpa: 8.2,
        backlogs: 1,
        updatedAt: now,
      );
      expect(
        engine.evaluate(profile: extraBacklogs, rule: sampleRule).status,
        EligibilityStatus.notEligible,
      );
    });

    test('never converts percentage to CGPA or vice versa', () {
      final percentageOnly = StudentProfile(
        degree: 'B.Tech',
        department: 'CSE',
        graduationYear: 2027,
        percentage: 88.0,
        backlogs: 0,
        updatedAt: now,
      );
      final result = engine.evaluate(profile: percentageOnly, rule: sampleRule);
      expect(result.status, EligibilityStatus.needsVerification);
      expect(
        result.reasons.join(' ').toLowerCase(),
        contains('not converted'),
      );
    });
  });
}
