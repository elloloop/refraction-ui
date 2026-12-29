/// Browser and system named from a user agent, without the string itself.
library;

/// What a report says of the browser.
Map<String, Object> browserSummary(String userAgent) {
  const browsers = <(String, String)>[
    ('Electron', r'Electron/([\d.]+)'),
    ('Edge', r'Edg(?:e|A|iOS)?/([\d.]+)'),
    ('Opera', r'OPR/([\d.]+)'),
    ('Samsung Internet', r'SamsungBrowser/([\d.]+)'),
    ('Firefox', r'(?:Firefox|FxiOS)/([\d.]+)'),
    ('Chrome', r'(?:Chrome|CriOS)/([\d.]+)'),
    ('Safari', r'Version/([\d.]+).*Safari'),
  ];
  const systems = <(String, String)>[
    ('iOS', 'iPhone|iPad|iPod'),
    ('Android', 'Android'),
    ('ChromeOS', 'CrOS'),
    ('Windows', 'Windows'),
    ('macOS', 'Mac OS X|Macintosh'),
    ('Linux', 'Linux'),
  ];
  var name = 'other';
  var version = '';
  for (final (browser, pattern) in browsers) {
    final match = RegExp(pattern).firstMatch(userAgent);
    if (match == null) continue;
    name = browser;
    version = match.group(1)!;
    break;
  }
  var os = 'other';
  for (final (system, pattern) in systems) {
    if (!RegExp(pattern).hasMatch(userAgent)) continue;
    os = system;
    break;
  }
  return <String, Object>{
    'name': name,
    'version': version,
    'os': os,
    'mobile': RegExp('Mobi|iPhone|iPad|Android').hasMatch(userAgent),
  };
}
