import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/services/github_update_service.dart';

void main() {
  bool newer(String local, String remote) =>
      GithubUpdateService.isVersionGreater(local, remote);

  group('Comparación de versiones del actualizador (CORE-011)', () {
    test('versiones normales', () {
      expect(newer('2.0.1', '2.0.2'), isTrue);
      expect(newer('2.0.2', '2.0.2'), isFalse);
      expect(newer('2.0.2', '2.0.1'), isFalse);
      expect(newer('1.23.1', '2.0.2'), isTrue);
      expect(newer('2.0.9', '2.0.10'), isTrue);
    });

    test('un hotfix X.Y.Z.N es más nuevo que X.Y.Z', () {
      expect(newer('2.0.2', '2.0.2.1'), isTrue);
      expect(newer('2.0.2.1', '2.0.2.2'), isTrue);
      expect(newer('2.0.2.1', '2.0.2.1'), isFalse);
    });

    test('la siguiente versión normal supera a cualquier hotfix', () {
      expect(newer('2.0.2.5', '2.0.3'), isTrue);
      expect(newer('2.0.3', '2.0.2.5'), isFalse);
    });
  });
}
