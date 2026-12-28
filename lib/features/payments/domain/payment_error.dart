enum PaymentErrorCode { invalidAmount, cashInsufficient, overpayment, ownerRequired, invalidPin, emptyReason, alreadyVoided, refundNotAllowed, exceedsPaidAmount, notFound, offline, unknown }
class PaymentException implements Exception {
  const PaymentException(this.code, [this.message]);
  final PaymentErrorCode code;
  final String? message;
  String get userMessage => message ?? switch (code) {
    PaymentErrorCode.invalidAmount => 'Nominal pembayaran harus lebih dari nol.',
    PaymentErrorCode.cashInsufficient => 'Uang tunai yang diterima kurang dari tagihan.',
    PaymentErrorCode.overpayment => 'Nominal melebihi sisa tagihan.',
    PaymentErrorCode.ownerRequired => 'Tindakan ini hanya dapat dilakukan OWNER.',
    PaymentErrorCode.invalidPin => 'PIN OWNER tidak valid.',
    PaymentErrorCode.emptyReason => 'Alasan minimal 5 karakter.',
    PaymentErrorCode.alreadyVoided => 'Transaksi sudah dibatalkan.',
    PaymentErrorCode.refundNotAllowed => 'Transaksi refund tidak dapat di-VOID.',
    PaymentErrorCode.exceedsPaidAmount => 'Refund melebihi pembayaran yang diterima.',
    PaymentErrorCode.notFound => 'Data transaksi tidak ditemukan.',
    PaymentErrorCode.offline => 'Offline. Data disimpan untuk sinkronisasi.',
    PaymentErrorCode.unknown => 'Terjadi kesalahan. Silakan coba kembali.',
  };
  @override
  String toString() => userMessage;
}
