import 'dart:js' as js;
import 'package:flutter/foundation.dart';

// File ini menangani fungsi Midtrans Snap khusus untuk Flutter Web 
void showMidtransWebPopup(String token, {required Function onSuccess, required Function onClosed}) {
  try {
    // Memanggil object 'snap' dari javascript window, lalu mengeksekusi fungsi 'pay'
    js.context['snap'].callMethod('pay', [
      token,
      js.JsObject.jsify({
        'onSuccess': (result) {
          debugPrint('Pembayaran Berhasil! $result');
          onSuccess();
        },
        'onPending': (result) {
          debugPrint('Pembayaran Pending! $result');
          onSuccess(); // Bisa juga dialihkan ke onClosed / Pending action
        },
        'onError': (result) {
          debugPrint('Pembayaran Error! $result');
          onClosed();
        },
        'onClose': () {
          debugPrint('Popup Pembayaran ditutup tanpa menyelesaikan pembayaran.');
          onClosed();
        }
      })
    ]);
  } catch (e) {
    debugPrint('Gagal membuka Midtrans Popup (Apakah Snap.js & Client Key sudah dipasang?): $e');
    onClosed();
  }
}

