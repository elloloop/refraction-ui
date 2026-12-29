/// Turns AI text into text a speech engine can read. Mirrors `sanitizer.ts`.
library;

// Applied in order. Each pair is a pattern and what replaces it; `$1` and `$2`
// stand for the captured parts.
final List<(RegExp, String)> _rules = [
  // HTML. A tag starts with a name right after "<": "a < b" is not one.
  (RegExp(r'<!--[\s\S]*?-->'), ''),
  (RegExp(r'<\/?[a-zA-Z][^>]*>'), ''),
  // Code, before the other markdown.
  (RegExp(r'```[\w]*\n?([\s\S]*?)```'), r'$1'),
  (RegExp(r'`([^`]+)`'), r'$1'),
  // LaTeX. No space inside the signs and no digit after the closing one, so
  // that two prices are not taken for a formula.
  (RegExp(r'\$\$([\s\S]*?)\$\$'), r'$1'),
  (RegExp(r'\$(?!\s)([^$]*[^$\s])\$(?!\d)'), r'$1'),
  (RegExp(r'\\frac\{1\}\{2\}'), 'one half'),
  (RegExp(r'\\frac\{1\}\{3\}'), 'one third'),
  (RegExp(r'\\frac\{1\}\{4\}'), 'one quarter'),
  (RegExp(r'\\frac\{([^}]+)\}\{([^}]+)\}'), r'$1 over $2'),
  (RegExp(r'\\sqrt\{([^}]+)\}'), r'square root of $1'),
  (RegExp(r'\^\{2\}'), ' squared'),
  (RegExp(r'\^\{3\}'), ' cubed'),
  (RegExp(r'\^\{([^}]+)\}'), r' to the power of $1'),
  (RegExp(r'_\{([^}]+)\}'), r' sub $1'),
  (RegExp(r'\\alpha'), 'alpha'),
  (RegExp(r'\\beta'), 'beta'),
  (RegExp(r'\\gamma'), 'gamma'),
  (RegExp(r'\\delta'), 'delta'),
  (RegExp(r'\\theta'), 'theta'),
  (RegExp(r'\\lambda'), 'lambda'),
  (RegExp(r'\\mu'), 'mu'),
  (RegExp(r'\\sigma'), 'sigma'),
  (RegExp(r'\\omega'), 'omega'),
  (RegExp(r'\\pi'), 'pi'),
  (RegExp(r'\\phi'), 'phi'),
  (RegExp(r'\\times'), 'times'),
  (RegExp(r'\\div'), 'divided by'),
  (RegExp(r'\\pm'), 'plus or minus'),
  (RegExp(r'\\cdot'), 'dot'),
  (RegExp(r'\\neq'), 'not equal to'),
  (RegExp(r'\\leq'), 'less than or equal to'),
  (RegExp(r'\\geq'), 'greater than or equal to'),
  (RegExp(r'\\approx'), 'approximately'),
  (RegExp(r'\\equiv'), 'equivalent to'),
  (RegExp(r'\\infty'), 'infinity'),
  (RegExp(r'\\partial'), 'partial'),
  (RegExp(r'\\sum'), 'sum'),
  (RegExp(r'\\prod'), 'product'),
  (RegExp(r'\\int'), 'integral'),
  (RegExp(r'\\lim'), 'limit'),
  (RegExp(r'\\sin'), 'sin'),
  (RegExp(r'\\cos'), 'cos'),
  (RegExp(r'\\tan'), 'tan'),
  (RegExp(r'\\log'), 'log'),
  (RegExp(r'\\ln'), 'ln'),
  (RegExp(r'\\text\{([^}]+)\}'), r'$1'),
  (RegExp(r'\\mathrm\{([^}]+)\}'), r'$1'),
  (RegExp(r'\\mathbf\{([^}]+)\}'), r'$1'),
  (RegExp(r'\\mathit\{([^}]+)\}'), r'$1'),
  (RegExp(r'\\left'), ''),
  (RegExp(r'\\right'), ''),
  (RegExp(r'\\big'), ''),
  (RegExp(r'\\Big'), ''),
  (RegExp(r'\\[a-zA-Z]+'), ''),
  (RegExp(r'\{([^}]*)\}'), r'$1'),
  (RegExp(r'[{}]'), ''),
  // Markdown.
  (RegExp(r'!\[([^\]]*)\]\([^)]+\)'), r'$1'),
  (RegExp(r'\[([^\]]+)\]\([^)]+\)'), r'$1'),
  (RegExp(r'\*\*([^*]+)\*\*'), r'$1'),
  (RegExp(r'__([^_]+)__'), r'$1'),
  (RegExp(r'\*([^*]+)\*'), r'$1'),
  (RegExp(r'(?<!\w)_([^_]+)_(?!\w)'), r'$1'),
  (RegExp(r'~~([^~]+)~~'), r'$1'),
  (RegExp(r'^#{1,6}\s+', multiLine: true), ''),
  (RegExp(r'^>\s+', multiLine: true), ''),
  (RegExp(r'^[-*]\s+', multiLine: true), ''),
  (RegExp(r'^\d+\.\s+', multiLine: true), ''),
  (RegExp(r'^[-*_]{3,}\s*$', multiLine: true), ''),
  (RegExp(r'^\|[-:\s|]+\|\s*$', multiLine: true), ''),
  (RegExp(r'\|'), ' '),
  // Spaces and blank lines.
  (RegExp(r' {2,}'), ' '),
  (RegExp(r'\n{3,}'), '\n\n'),
];

final RegExp _group = RegExp(r'\$([12])');

/// Strips markdown, LaTeX and HTML from [text] and says maths in words.
///
/// ```dart
/// sanitizeForSpeech(r'**Area** is $\pi r^{2}$'); // Area is pi r squared
/// ```
String sanitizeForSpeech(String text) {
  var result = text;
  for (final (pattern, replacement) in _rules) {
    result = result.replaceAllMapped(
      pattern,
      (match) => replacement.replaceAllMapped(
        _group,
        (group) => match.group(int.parse(group.group(1)!)) ?? '',
      ),
    );
  }
  return result.split('\n').map((line) => line.trim()).join('\n').trim();
}
