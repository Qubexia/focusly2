/// Pulls the Paymob transaction id out of the native SDK's result details.
/// The key name differs between SDK versions, so every known spelling is tried.
String? extractPaymobTransactionId(Map<String, dynamic>? details) {
  if (details == null || details.isEmpty) return null;
  for (final key in const [
    'id',
    'transaction_id',
    'transactionId',
    'transactionID',
  ]) {
    final value = details[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return null;
}
