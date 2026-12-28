import 'dart:convert';
import 'package:crypto/crypto.dart';
class PinHasher {
  static String hash(String pin, {required String salt}) => sha256.convert(utf8.encode('$salt:$pin')).toString();
  static bool verify(String pin, String expectedHash, {required String salt}) => hash(pin, salt: salt) == expectedHash;
}
