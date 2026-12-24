import 'package:campusplace/models/drive.dart';
import 'package:campusplace/models/student_profile.dart';
import 'package:campusplace/utils/eligibility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final drive = Drive(
    id: 'd-test',
    company: 'TestCo',
    role: 'Engineer',
    packageLakh: 8,
    location: 'Pune',
    registrationDeadline: DateTime(2027, 1, 10),
    driveDate: DateTime(2027, 1, 15),
    minCgpa: 7.5,
    allowedBranches: const ['CSE', 'IT'],
    maxBacklogs: 0,
    rounds: const [],
    description: 'Test drive',
  );

  test('eligible when CGPA, branch and backlogs match', () {
    const profile = StudentProfile(
      name: 'Test',
      branch: 'CSE',
      cgpa: 8.2,
      graduationYear: 2027,
      backlogs: 0,
    );
    final result = checkEligibility(drive, profile);
    expect(result.eligible, isTrue);
    expect(result.reasons, isEmpty);
  });

  test('reports all unmet criteria', () {
    const profile = StudentProfile(
      name: 'Test',
      branch: 'ECE',
      cgpa: 7.0,
      graduationYear: 2027,
      backlogs: 2,
    );
    final result = checkEligibility(drive, profile);
    expect(result.eligible, isFalse);
    expect(result.reasons.length, 3);
  });
}
