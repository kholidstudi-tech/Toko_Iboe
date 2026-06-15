// Conditional export: expose the same `MidtransPaymentScreen` API for both
// web and non-web platforms.
export 'midtrans_payment_mobile.dart'
    if (dart.library.html) 'midtrans_payment_web.dart';
