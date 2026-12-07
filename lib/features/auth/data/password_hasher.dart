import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';

class PasswordHasher {
  String hashPassword(String password) {
    final salt = randomBytes(16);

    final hash = argon2id(
      password.codeUnits,
      salt,
      security: Argon2Security.moderate,
    );

    return hash.encoded();
  }

  bool verifyPassword(String password, String storedHash) {
    return argon2Verify(storedHash, password.codeUnits);
  }
}
