class BillingMath {
  static int remaining(int totalBill, int paidAmount) => (totalBill - paidAmount).clamp(0, totalBill);
  static int nextPaidAmount(int currentPaid, int amount) => currentPaid + amount;
  static String paymentStatus(int totalBill, int paidAmount) {
    if (paidAmount <= 0) return 'unpaid';
    if (paidAmount < totalBill) return 'partial';
    return 'paid';
  }
}
