import '../models/eligibility_rule.dart';
import '../models/placement_drive.dart';
import '../models/prep_note.dart';
import '../models/senior_experience.dart';

/// Clearly labelled fictional demo data for offline CampusPlace usage.
class SeedDataService {
  const SeedDataService._();

  static List<PlacementDrive> sampleDrives(DateTime reference) {
    return [
      PlacementDrive(
        id: 'sample-drive-01',
        companyId: 'sample-comp-01',
        companyName: 'Northstar Systems (Sample)',
        role: 'Graduate Software Engineer',
        location: 'Bengaluru',
        packageSummary: '8.5 LPA (Sample)',
        applicationUrl: 'https://example.com/campusplace/northstar',
        deadlineAt: reference.add(const Duration(days: 3)),
        driveAt: reference.add(const Duration(days: 7)),
        venue: 'Main Auditorium (Sample)',
        sourceType: DriveSourceType.demo,
        verifiedAt: reference,
        plannedRounds: const ['Aptitude', 'Coding', 'Technical', 'HR'],
        eligibilityRule: const EligibilityRule(
          allowedDegrees: ['B.Tech', 'B.E.'],
          allowedDepartments: ['CSE', 'IT', 'ECE'],
          graduationYears: [2027],
          minCgpa: 7.0,
          maxBacklogs: 0,
        ),
      ),
      PlacementDrive(
        id: 'sample-drive-02',
        companyId: 'sample-comp-02',
        companyName: 'CivicGrid Analytics (Sample)',
        role: 'Associate Data Analyst',
        location: 'Hyderabad',
        packageSummary: '7.2 LPA (Sample)',
        applicationUrl: 'https://example.com/campusplace/civicgrid',
        deadlineAt: reference.add(const Duration(days: 6)),
        driveAt: reference.add(const Duration(days: 12)),
        venue: 'Placement Block B (Sample)',
        sourceType: DriveSourceType.demo,
        verifiedAt: reference,
        plannedRounds: const ['Aptitude', 'Technical', 'HR'],
        eligibilityRule: const EligibilityRule(
          allowedDegrees: ['B.Tech', 'B.E.', 'MCA'],
          allowedDepartments: ['CSE', 'IT', 'ECE', 'EEE'],
          graduationYears: [2027],
          minPercentage: 65.0,
          maxBacklogs: 1,
        ),
      ),
      PlacementDrive(
        id: 'sample-drive-03',
        companyId: 'sample-comp-03',
        companyName: 'Kaveri Embedded Labs (Sample)',
        role: 'Firmware & IoT Engineer',
        location: 'Chennai',
        packageSummary: '6.8 LPA (Sample)',
        applicationUrl: 'https://example.com/campusplace/kaveri',
        deadlineAt: reference.add(const Duration(days: 10)),
        driveAt: reference.add(const Duration(days: 16)),
        venue: 'ECE Seminar Hall (Sample)',
        sourceType: DriveSourceType.demo,
        verifiedAt: reference.subtract(const Duration(days: 18)), // Stale demo
        plannedRounds: const ['Aptitude', 'Technical', 'HR'],
        eligibilityRule: const EligibilityRule(
          allowedDegrees: ['B.Tech', 'B.E.'],
          allowedDepartments: ['ECE', 'EEE', 'CSE'],
          graduationYears: [2027],
          minCgpa: 6.5,
          maxBacklogs: 0,
        ),
      ),
      PlacementDrive(
        id: 'sample-drive-04',
        companyId: 'sample-comp-04',
        companyName: 'Meridian FinTech (Sample)',
        role: 'Backend Platform Trainee',
        location: 'Pune',
        packageSummary: '11.0 LPA (Sample)',
        applicationUrl: 'https://example.com/campusplace/meridian',
        deadlineAt: reference.add(const Duration(days: 2)),
        driveAt: reference.add(const Duration(days: 5)),
        venue: 'Online + Seminar Room 2 (Sample)',
        sourceType: DriveSourceType.demo,
        verifiedAt: reference,
        plannedRounds: const ['Coding', 'Group Discussion', 'Technical', 'HR'],
        eligibilityRule: const EligibilityRule(
          allowedDegrees: ['B.Tech', 'B.E.'],
          allowedDepartments: ['CSE', 'IT'],
          graduationYears: [2027],
          minCgpa: 8.0,
          maxBacklogs: 0,
        ),
      ),
      PlacementDrive(
        id: 'sample-drive-05',
        companyId: 'sample-comp-05',
        companyName: 'Aurora Cloud Ops (Sample - Expired)',
        role: 'Junior Site Reliability Engineer',
        location: 'Noida',
        packageSummary: '6.5 LPA (Sample)',
        applicationUrl: 'https://example.com/campusplace/aurora',
        deadlineAt: reference.subtract(const Duration(days: 4)),
        driveAt: reference.subtract(const Duration(days: 1)),
        venue: 'Placement Cell Room 1 (Sample)',
        sourceType: DriveSourceType.demo,
        verifiedAt: reference.subtract(const Duration(days: 10)),
        isArchived: true,
        plannedRounds: const ['Aptitude', 'Technical', 'HR'],
        eligibilityRule: const EligibilityRule(
          allowedDegrees: ['B.Tech', 'B.E.', 'MCA'],
          allowedDepartments: ['CSE', 'IT', 'ECE'],
          graduationYears: [2027],
          minCgpa: 6.5,
          maxBacklogs: 1,
        ),
      ),
    ];
  }

  static List<SeniorExperience> sampleExperiences(DateTime reference) {
    return [
      SeniorExperience(
        id: 'sample-exp-01',
        companyName: 'Northstar Systems (Sample)',
        role: 'Graduate Software Engineer',
        year: 2026,
        roundName: 'Technical Interview',
        summary:
            'Sample entry: Focused on arrays, SQL joins, REST error handling, and explaining one final-year project clearly.',
        preparationTips:
            'Review core DBMS normalization, write clean edge-case checks, and practice explaining architecture trade-offs aloud.',
        authorName: 'Sample Senior (Consent Given)',
        authorConsent: true,
        sourceType: ResourceSourceType.sample,
        createdAt: reference,
      ),
      SeniorExperience(
        id: 'sample-exp-02',
        companyName: 'Meridian FinTech (Sample)',
        role: 'Backend Platform Trainee',
        year: 2026,
        roundName: 'Coding & System Basics',
        summary:
            'Sample entry: Two medium coding problems (sliding window + hash map) followed by concurrency and transaction isolation questions.',
        preparationTips:
            'Practice time/space complexity explanations and revisit ACID properties and database indexing.',
        authorName: null,
        authorConsent: false,
        sourceType: ResourceSourceType.sample,
        createdAt: reference.subtract(const Duration(days: 5)),
      ),
      SeniorExperience(
        id: 'sample-exp-03',
        companyName: 'CivicGrid Analytics (Sample)',
        role: 'Associate Data Analyst',
        year: 2025,
        roundName: 'Group Discussion & HR',
        summary:
            'Sample entry: Case study on interpreting noisy survey metrics plus behavioral questions on teamwork conflicts.',
        preparationTips:
            'Structure answers using Situation-Task-Action-Result and keep SQL aggregation queries sharp.',
        authorName: 'Sample Alumnus (Consent Given)',
        authorConsent: true,
        sourceType: ResourceSourceType.sample,
        createdAt: reference.subtract(const Duration(days: 12)),
      ),
    ];
  }

  static List<PrepNote> samplePrepNotes(DateTime reference) {
    return [
      PrepNote(
        id: 'sample-note-01',
        companyName: null,
        category: 'General',
        title: 'DBMS & SQL Quick Revision (Sample)',
        content:
            'Sample note:\n• Normal forms (1NF, 2NF, 3NF, BCNF)\n• Clustered vs non-clustered indexes\n• ACID properties & isolation levels\n• INNER vs LEFT JOIN, GROUP BY vs HAVING, window functions.',
        sourceType: ResourceSourceType.sample,
        updatedAt: reference,
      ),
      PrepNote(
        id: 'sample-note-02',
        companyName: 'Northstar Systems (Sample)',
        category: 'Company-Specific',
        title: 'Northstar DSA & Project Deep-Dive Checklist (Sample)',
        content:
            'Sample note:\n• Expect 1 array/string and 1 tree/graph problem\n• Prepare a 2-minute summary of your capstone project, challenges faced, and testing strategy\n• Review HTTP status codes and basic OOP design.',
        sourceType: ResourceSourceType.sample,
        updatedAt: reference.subtract(const Duration(days: 2)),
      ),
      PrepNote(
        id: 'sample-note-03',
        companyName: null,
        category: 'General',
        title: 'HR & Behavioral Prompts Starter (Sample)',
        content:
            'Sample unverified checklist:\n• Tell me about a technical setback and how you debugged it.\n• Why this role and what did you learn from team projects?\n• Always ask 1–2 thoughtful questions about onboarding or engineering practices.',
        sourceType: ResourceSourceType.unverified,
        updatedAt: reference.subtract(const Duration(days: 4)),
      ),
    ];
  }
}
