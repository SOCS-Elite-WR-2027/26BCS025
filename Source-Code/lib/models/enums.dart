enum ApplicationStatus {
  saved,
  applied,
  shortlisted,
  interview,
  offer,
  rejected;

  String get label {
    switch (this) {
      case ApplicationStatus.saved:
        return 'Saved';
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationStatus.interview:
        return 'Interview';
      case ApplicationStatus.offer:
        return 'Offer';
      case ApplicationStatus.rejected:
        return 'Rejected';
    }
  }
}

enum ThemeModeChoice { system, light, dark }

extension ThemeModeChoiceLabel on ThemeModeChoice {
  String get label {
    switch (this) {
      case ThemeModeChoice.system:
        return 'System';
      case ThemeModeChoice.light:
        return 'Light';
      case ThemeModeChoice.dark:
        return 'Dark';
    }
  }
}

enum RoundType { online, written, technical, group, hr }

extension RoundTypeLabel on RoundType {
  String get label {
    switch (this) {
      case RoundType.online:
        return 'Online Test';
      case RoundType.written:
        return 'Written Test';
      case RoundType.technical:
        return 'Technical';
      case RoundType.group:
        return 'Group Discussion';
      case RoundType.hr:
        return 'HR Interview';
    }
  }
}
