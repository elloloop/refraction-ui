import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  const cases = <String, (String, String)>{
    'nothing': ('', ''),
    'HTML': ('<!-- c --><b>hi</b><br/>', 'hi'),
    'a less-than sign': ('a < b', 'a < b'),
    'a code block': ('```dart\nfinal a;\n```', 'final a;'),
    'two prices': (r'$5 and $10', r'$5 and $10'),
    'maths': (r'**Area** is $\pi r^{2}$', 'Area is pi r squared'),
    'display maths': (r'$$x^{3} + a_{1}$$', 'x cubed + a sub 1'),
    'fractions': (r'\frac{1}{2} \frac{a}{b}', 'one half a over b'),
    'roots and powers': (
      r'\sqrt{x} y^{n}',
      'square root of x y to the power of n',
    ),
    'words and operators': (
      r'\alpha \times \beta \neq \infty',
      'alpha times beta not equal to infinity',
    ),
    'text commands': (r'\text{speed} \unknown {kept}', 'speed kept'),
    'marks': ('`x` ~~y~~ _z_ *w* __v__', 'x y z w v'),
    'links and images': ('[link](u) ![alt](a.png)', 'link alt'),
    'blocks': (
      '# Title\n\n> quote\n- item\n1. one',
      'Title\n\nquote\nitem\none',
    ),
    'a table': ('| a | b |\n|---|---|\n| 1 | 2 |', 'a b\n\n1 2'),
    'blank lines': ('a\n\n\n\nb', 'a\n\nb'),
  };

  for (final MapEntry(key: name, value: (input, spoken)) in cases.entries) {
    test('reads $name', () {
      expect(sanitizeForSpeech(input), spoken);
    });
  }
}
