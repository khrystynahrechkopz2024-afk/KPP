import 'package:flutter_bloc/flutter_bloc.dart';

/// Ігнорує emit() після закриття Cubit (наприклад, коли асинхронний запит
/// завершився вже після виходу користувача з акаунта).
mixin SafeEmit<S> on Cubit<S> {
  @override
  void emit(S state) {
    if (!isClosed) super.emit(state);
  }
}
