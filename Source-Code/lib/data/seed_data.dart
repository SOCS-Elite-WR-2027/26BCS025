import 'package:campusplace/models/application.dart';
import 'package:campusplace/models/drive.dart';
import 'package:campusplace/models/enums.dart';
import 'package:campusplace/models/experience.dart';
import 'package:campusplace/models/prep_note.dart';
import 'package:campusplace/models/student_profile.dart';

class SeedData {
  static StudentProfile profile() => const StudentProfile(
        name: 'Aarav Sharma',
        branch: 'CSE',
        cgpa: 8.4,
        graduationYear: 2027,
        backlogs: 0,
        themeMode: ThemeModeChoice.system,
      );

  static List<Drive> drives({DateTime? now}) {
    final base = now ?? DateTime.now();
    DateTime day(int n) => DateTime(base.year, base.month, base.day + n, 10, 0);

    return [
      Drive(
        id: 'd-infosys',
        company: 'Infosys',
        role: 'Systems Engineer',
        packageLakh: 4.5,
        location: 'Bengaluru / Pune',
        registrationDeadline: day(3),
        driveDate: day(9),
        minCgpa: 7.0,
        allowedBranches: const ['CSE', 'IT', 'ECE', 'EEE', 'ME'],
        maxBacklogs: 0,
        description:
            'Mass recruiter drive covering aptitude, coding and HR rounds. Onboarding in Q3.',
        rounds: [
          DriveRound(
              name: 'Aptitude & Reasoning',
              type: RoundType.online,
              date: day(9)),
          DriveRound(
              name: 'Coding Assessment',
              type: RoundType.technical,
              date: day(12)),
          DriveRound(name: 'HR Interview', type: RoundType.hr, date: day(15)),
        ],
      ),
      Drive(
        id: 'd-zoho',
        company: 'Zoho',
        role: 'Member Technical Staff',
        packageLakh: 6.2,
        location: 'Chennai',
        registrationDeadline: day(5),
        driveDate: day(14),
        minCgpa: 7.5,
        allowedBranches: const ['CSE', 'IT', 'ECE'],
        maxBacklogs: 0,
        description:
            'Product company hiring for backend and full-stack teams. Strong focus on DSA and SQL.',
        rounds: [
          DriveRound(name: 'Online Coding', type: RoundType.online, date: day(14)),
          DriveRound(
              name: 'Technical Interview',
              type: RoundType.technical,
              date: day(18),
              notes: 'DSA, DBMS and project discussion'),
          DriveRound(name: 'HR Discussion', type: RoundType.hr, date: day(20)),
        ],
      ),
      Drive(
        id: 'd-tcs',
        company: 'TCS',
        role: 'Digital Associate',
        packageLakh: 4.0,
        location: 'Pan India',
        registrationDeadline: day(7),
        driveDate: day(16),
        minCgpa: 6.5,
        allowedBranches: const ['CSE', 'IT', 'ECE', 'EEE', 'ME', 'Civil'],
        maxBacklogs: 1,
        description:
            'TCS Digital with a higher pay band for candidates clearing the online assessment.',
        rounds: [
          DriveRound(name: 'Online Assessment', type: RoundType.online, date: day(16)),
          DriveRound(
              name: 'Technical & HR',
              type: RoundType.technical,
              date: day(21)),
        ],
      ),
      Drive(
        id: 'd-hcl',
        company: 'HCLTech',
        role: 'Software Engineer',
        packageLakh: 5.0,
        location: 'Noida / Chennai',
        registrationDeadline: day(2),
        driveDate: day(6),
        minCgpa: 7.0,
        allowedBranches: const ['CSE', 'IT', 'ECE', 'EEE'],
        maxBacklogs: 0,
        description:
            'Fast-track interviews for final-year students; register before the short window closes.',
        rounds: [
          DriveRound(name: 'Aptitude Test', type: RoundType.written, date: day(6)),
          DriveRound(
              name: 'Technical Interview',
              type: RoundType.technical,
              date: day(8)),
          DriveRound(name: 'HR Round', type: RoundType.hr, date: day(10)),
        ],
      ),
      Drive(
        id: 'd-deloitte',
        company: 'Deloitte',
        role: ' Analyst – Technology',
        packageLakh: 8.5,
        location: 'Hyderabad / Mumbai',
        registrationDeadline: day(11),
        driveDate: day(19),
        minCgpa: 8.0,
        allowedBranches: const ['CSE', 'IT', 'ECE'],
        maxBacklogs: 0,
        description:
            'Consulting and technology track. Case study + technical + HR interviews.',
        rounds: [
          DriveRound(name: 'Online Aptitude', type: RoundType.online, date: day(19)),
          DriveRound(name: 'Group Discussion', type: RoundType.group, date: day(22)),
          DriveRound(
              name: 'Technical + Case',
              type: RoundType.technical,
              date: day(25)),
          DriveRound(name: 'HR Interview', type: RoundType.hr, date: day(27)),
        ],
      ),
      Drive(
        id: 'd-amazon',
        company: 'Amazon',
        role: 'SDE Intern (Convertible)',
        packageLakh: 12.0,
        location: 'Bengaluru / Hyderabad',
        registrationDeadline: day(15),
        driveDate: day(24),
        minCgpa: 8.5,
        allowedBranches: const ['CSE', 'IT'],
        maxBacklogs: 0,
        description:
            'Leadership principles + DSA heavy interview. Prepare arrays, trees and system basics.',
        rounds: [
          DriveRound(name: 'Online Assessment', type: RoundType.online, date: day(24)),
          DriveRound(
              name: 'Technical Round 1',
              type: RoundType.technical,
              date: day(28)),
          DriveRound(
              name: 'Technical Round 2',
              type: RoundType.technical,
              date: day(30)),
          DriveRound(name: 'Bar Raiser', type: RoundType.hr, date: day(32)),
        ],
      ),
      Drive(
        id: 'd-capgemini',
        company: 'Capgemini',
        role: 'Software Engineer',
        packageLakh: 4.25,
        location: 'Pune / Mumbai',
        registrationDeadline: day(-1),
        driveDate: day(4),
        minCgpa: 6.0,
        allowedBranches: const ['CSE', 'IT', 'ECE', 'EEE', 'ME'],
        maxBacklogs: 2,
        isOpen: false,
        description: 'Registration closed. Drive rounds are still scheduled.',
        rounds: [
          DriveRound(name: 'Aptitude', type: RoundType.online, date: day(4)),
          DriveRound(
              name: 'Technical Interview',
              type: RoundType.technical,
              date: day(7)),
        ],
      ),
    ];
  }

  static List<Application> applications({DateTime? now}) {
    final nowDate = now ?? DateTime.now();
    DateTime past(int n) => nowDate.subtract(Duration(days: n));
    return [
      Application(
        id: 'a-1',
        driveId: 'd-hcl',
        status: ApplicationStatus.shortlisted,
        appliedOn: past(4),
        notes: 'Aptitude cleared; technical round on Saturday.',
        updatedAt: past(1),
      ),
      Application(
        id: 'a-2',
        driveId: 'd-infosys',
        status: ApplicationStatus.applied,
        appliedOn: past(2),
        notes: 'Registered through campus portal.',
        updatedAt: past(2),
      ),
      Application(
        id: 'a-3',
        driveId: 'd-zoho',
        status: ApplicationStatus.saved,
        appliedOn: past(1),
        notes: 'Revise SQL joins before applying.',
        updatedAt: past(1),
      ),
    ];
  }

  static List<Experience> experiences() => const [
        Experience(
          id: 'e-1',
          company: 'Zoho',
          role: 'Member Technical Staff',
          round: 'Technical Interview',
          difficulty: 'Medium',
          outcome: 'Selected',
          body:
              'Started with a short intro, then two DSA problems: longest substring without repeating characters and a BFS on a grid. Followed up with normalization up to 3NF and a discussion on my final-year project. Be ready to explain every line on your resume.',
          author: 'Riya Menon (2025 batch)',
          tags: ['DSA', 'SQL', 'DBMS'],
          year: 2025,
          helpfulCount: 42,
        ),
        Experience(
          id: 'e-2',
          company: 'Infosys',
          role: 'Systems Engineer',
          round: 'Online Assessment',
          difficulty: 'Easy',
          outcome: 'Selected',
          body:
              '65 minutes: 20 aptitude questions, 4 coding problems in any language, and 10 verbal questions. Quantitative questions were straightforward; the coding section had one dynamic programming question. Practice timed mocks on the official pattern.',
          author: 'Karthik R (2025 batch)',
          tags: ['Aptitude', 'Coding', 'Timed Mock'],
          year: 2025,
          helpfulCount: 31,
        ),
        Experience(
          id: 'e-3',
          company: 'Deloitte',
          role: 'Analyst – Technology',
          round: 'Group Discussion + Case',
          difficulty: 'Hard',
          outcome: 'Selected',
          body:
              'GD topic was AI in campus hiring. Keep points crisp and invite quieter members to speak. The case round asked for a quick root-cause analysis of a retail supply-chain delay; a structured framework mattered more than the exact answer.',
          author: 'Sneha Iyer (2024 batch)',
          tags: ['GD', 'Case Study', 'Communication'],
          year: 2024,
          helpfulCount: 27,
        ),
        Experience(
          id: 'e-4',
          company: 'Amazon',
          role: 'SDE Intern',
          round: 'Technical Round 1',
          difficulty: 'Hard',
          outcome: 'Selected',
          body:
              'Two coding rounds: merge overlapping intervals and design a small LRU cache. The interviewer pushed on time/space complexity and edge cases. Two leadership-principle examples from college projects were asked at the end using the STAR format.',
          author: 'Arjun Nair (2025 batch)',
          tags: ['DSA', 'STAR', 'Leadership Principles'],
          year: 2025,
          helpfulCount: 58,
        ),
      ];

  static List<PrepNote> prepNotes() => const [
        PrepNote(
          id: 'p-1',
          title: 'Revise DSA top 50 patterns',
          category: 'Coding',
          body:
              'Arrays, sliding window, binary search, trees, graphs and basic DP. Write code daily in a 45-minute timed slot.',
          author: 'Seniors’ Playbook',
        ),
        PrepNote(
          id: 'p-2',
          title: 'DBMS & SQL cheat sheet',
          category: 'Core Subjects',
          body:
              'Joins, indexes, normalization, ACID, transactions and common query puzzles. Zoho and Infosys both ask SQL.',
          author: 'Seniors’ Playbook',
        ),
        PrepNote(
          id: 'p-3',
          title: 'Aptitude speed drills',
          category: 'Aptitude',
          body:
              'Percentages, ratios, time & work, probability and logical reasoning. Target 20 questions in 15 minutes.',
          author: 'Seniors’ Playbook',
        ),
        PrepNote(
          id: 'p-4',
          title: 'Prepare 2-minute intro + STAR stories',
          category: 'HR',
          body:
              'One story each for leadership, conflict, ownership and failure. Tie every story to a measurable outcome.',
          author: 'Seniors’ Playbook',
          isCompleted: true,
        ),
        PrepNote(
          id: 'p-5',
          title: 'Resume one-pager review',
          category: 'Profile',
          body:
              'Keep to one page, quantify impact, and remove any technology you cannot defend in an interview.',
          author: 'Seniors’ Playbook',
        ),
        PrepNote(
          id: 'p-6',
          title: 'Update HCL application notes',
          category: 'Personal',
          body: 'Confirm the technical round venue and carry printed resume copies.',
          author: 'Me',
          isPersonal: true,
        ),
      ];
}
