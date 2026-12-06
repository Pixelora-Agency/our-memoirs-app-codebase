import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/socket_client.dart';

import '../../data/payment_service.dart';
import 'payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit() : super(const PaymentState.initial());

  Timer? _timer;
  String? _idOrder;
  PaymentService service = PaymentService();
  SocketClient socket = SocketClient.instance;

  int secondsLeft(DateTime deadline) {
    final diff = deadline.difference(DateTime.now()).inSeconds;
    return diff < 0 ? 0 : diff;
  }

  void startTimer(String idOrder, DateTime time) {
    _timer?.cancel();
    _idOrder = idOrder;
    listenPaymentStatus();
    var remaining = secondsLeft(time);
    if (remaining == 0) {
      emit(const PaymentState.expired());
      return;
    }
    emit(PaymentState.countdown(remainingSeconds: remaining));

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining = secondsLeft(time);
      if (remaining > 0) {
        emit(PaymentState.countdown(remainingSeconds: remaining));
      } else {
        timer.cancel();
        emit(const PaymentState.expired());
      }
    });
  }

  void listenPaymentStatus() {
    socket.off('paymentStatus');
    socket.on('paymentStatus', (data) {
      if (data == true && !isClosed) {
        _stopPaymentSession();
        emit(const PaymentState.success());
      }
    });
  }

  Future<void> cancelPayment() async {
    final id = _idOrder;
    if (id == null) return;
    _stopPaymentSession();
    try {
      final res = await service.cancelPayment(
        secretKey: AppConfig.merchantSecretKey,
        merchantCode: AppConfig.merchantCode,
        objectId: id,
      );
      debugPrint("res $res");
      if (!isClosed) emit(const PaymentState.cancelled());
    } catch (e) {
      debugPrint('Error: ${e.toString()}');
      emit(PaymentState.error(e.toString()));
    }
  }

  void _stopPaymentSession() {
    _timer?.cancel();
  }

  @override
  Future<void> close() {
    _stopPaymentSession();
    return super.close();
  }
}
