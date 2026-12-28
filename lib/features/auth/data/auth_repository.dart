import '../../../core/models/enums.dart';
import '../../../core/models/user_model.dart';
import '../../../core/security/pin_hasher.dart';
class AuthRepository {
  AuthRepository({required this.currentUser,required this.pinSalt});
  final UserModel? currentUser;
  final String pinSalt;
  bool verifyPin(String pin) {
    final user=currentUser;
    if(user==null||user.role!=UserRole.owner||user.pinHash.isEmpty)return false;
    return PinHasher.verify(pin,user.pinHash,salt:pinSalt);
  }
}
