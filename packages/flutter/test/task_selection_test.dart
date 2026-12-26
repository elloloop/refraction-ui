import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/task_selection.dart';

void main() {
  const order = ['a', 'b', 'c', 'd'];

  test('one row turns over, and a range goes from it', () {
    final one = const TaskSelection({'d'}).toggled('b');
    expect(one.ids, {'b', 'd'});
    expect(one.anchor, 'b');
    expect(one.toggled('b').ids, {'d'});
  });

  test('a range goes both ways and can be corrected', () {
    final from = const TaskSelection().toggled('b');
    final down = from.extendedTo('d', order);
    expect(down.ids, {'b', 'c', 'd'});
    expect(down.anchor, 'b');
    expect(down.extendedTo('a', order).ids, {'a', 'b', 'c', 'd'});
    // The row at its end is selected: the range is taken out again.
    expect(down.extendedTo('c', order).ids, {'d'});
  });

  test('without a row to go from, a range is one row', () {
    expect(const TaskSelection().extendedTo('c', order).ids, {'c'});
    // Such as one whose group was closed.
    expect(const TaskSelection({}, 'gone').extendedTo('c', order).ids, {'c'});
  });

  test('all rows that can be seen, or none', () {
    const visible = ['a', 'b'];
    const some = TaskSelection({'a', 'hidden'}, 'a');
    expect(some.covers(visible), isNull);
    final all = some.toggledAll(visible);
    expect(all.ids, {'a', 'b', 'hidden'});
    expect(all.covers(visible), isTrue);
    expect(all.toggledAll(visible).ids, isEmpty);
    expect(const TaskSelection().covers(const []), isFalse);
  });
}
