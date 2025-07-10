import 'package:hooks_riverpod/hooks_riverpod.dart';

final connectionHelperProvider = StateNotifierProvider<ConnectionHelper, bool>((ref) {
  return ConnectionHelper();
});

class ConnectionHelper extends StateNotifier<bool> {
  ConnectionHelper() : super(true);

  void setConnected(bool value) {
    state = value;
  }
}
