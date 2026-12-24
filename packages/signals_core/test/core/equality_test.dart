import 'package:test/test.dart';
import 'package:signals_core/signals_core.dart';

class _User {
  final int id;
  final String name;

  _User(this.id, this.name);
}

void main() {
  group('SignalEquality is available from signals_core', () {
    test('SignalEquality.deep() skips equal collections', () {
      final items = signal<List<int>>(
        [1, 2, 3],
        options: SignalOptions(equality: SignalEquality.deep()),
      );
      var runs = 0;
      final dispose = effect(() {
        items.value;
        runs++;
      });
      expect(runs, 1);

      items.value = [1, 2, 3];
      expect(runs, 1);

      items.value = [1, 2, 3, 4];
      expect(runs, 2);
      dispose();
    });

    test('SignalEquality.custom() uses the given comparison', () {
      final user = signal(
        _User(1, 'a'),
        options: SignalOptions(
          equality: SignalEquality.custom((_User a, _User b) => a.id == b.id),
        ),
      );
      var runs = 0;
      final dispose = effect(() {
        user.value;
        runs++;
      });

      user.value = _User(1, 'b');
      expect(runs, 1);

      user.value = _User(2, 'b');
      expect(runs, 2);
      dispose();
    });

    test('the equality subclasses can be named directly', () {
      const SignalEquality<int> standard = SignalStandardEquality<int>();
      const SignalEquality<List<int>> identity =
          SignalIdentityEquality<List<int>>();
      const SignalEquality<List<int>> deep = SignalDeepEquality<List<int>>();
      final SignalEquality<int> custom =
          SignalCustomEquality<int>((a, b) => a % 10 == b % 10);

      expect(standard.equals(1, 1), isTrue);
      expect(identity.equals([1], [1]), isFalse);
      expect(deep.equals([1], [1]), isTrue);
      expect(custom.equals(3, 13), isTrue);
    });
  });
}
