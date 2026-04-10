import 'package:nfc_manager/nfc_manager.dart';

void testNfc() {
  // Solo para probar si compila
  const message = NdefMessage([
    NdefRecord(
      tnf: NdefTnf.wellKnown,
      type: [],
      id: [],
      payload: [],
    ),
  ]);
  print(message.records.length);
}
