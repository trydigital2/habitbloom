class NameX {
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'HB';
    if (parts.length == 1) {
      final first = parts.first;
      return first
          .substring(0, first.length >= 2 ? 2 : first.length)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
