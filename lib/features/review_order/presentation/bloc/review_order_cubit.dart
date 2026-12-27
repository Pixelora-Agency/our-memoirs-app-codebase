import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/socket_client.dart';

import '../../data/submit_invoice_service.dart';
import 'review_order_state.dart';

class ReviewOrderCubit extends Cubit<ReviewOrderState> {
  ReviewOrderCubit() : super(const ReviewOrderState.initial());

  int pricePerItem = 35000;
  int quantity = 1;

  String voucherCode = '';
  int discountPercent = 0;

  final SubmitInvoiceService service = SubmitInvoiceService();
  final SocketClient socketClient = SocketClient.instance;

  // static const Map<String, int> _vouchers = {'PROMO123': 10, 'DISKON50': 50};
  static const List<int> prices = [35000, 65000, 100000, 135000, 160000];

  int get subtotal => prices[quantity - 1];
  int get discount => subtotal * discountPercent ~/ 100;
  int get totalPrice => subtotal - discount;

  void _emitLoaded() {
    if (isClosed) return;
    emit(
      ReviewOrderState.loaded(
        quantity: quantity,
        totalPrice: totalPrice,
        discount: discount,
      ),
    );
  }

  Future<void> fetchOrderData() async {
    if (isClosed) return;
    emit(const ReviewOrderState.loading());

    await Future.delayed(const Duration(seconds: 1));
    if (isClosed) return;

    emit(const ReviewOrderState.initial(quantity: 1, totalPrice: 35000));
  }

  // void onVoucherChanged(String input) {
  //   voucherCode = input.trim().toUpperCase();
  //   discountPercent = _vouchers[voucherCode] ?? 0;
  //   _emitLoaded();
  // }

  void incrementQuantity() {
    if (quantity < 5) {
      quantity++;
      _emitLoaded();
    }
  }

  void decrementQuantity() {
    if (quantity > 1) {
      quantity--;
      _emitLoaded();
    }
  }

  Future<void> submitPayment(String voucher) async {
    if (isClosed) return;
    final alreadyLoading = state.maybeWhen(
      loading: () => true,
      orElse: () => false,
    );
    if (alreadyLoading) return;

    emit(const ReviewOrderState.loading());

    try {
      final currentSocketId = await socketClient.ensureConnected();
      if (isClosed) return;

      if (currentSocketId.isEmpty) {
        emit(const ReviewOrderState.error('Socket Not Connected'));
        _emitLoaded();
        return;
      }

      final res = await service.submitInvoice(
        photoCount: quantity,
        voucher: voucher,
        socketId: currentSocketId,
        merchantCode: AppConfig.merchantCode,
      );
      if (isClosed) return;

      final data = Map<String, dynamic>.from(res as Map);

      final rawResult = data['result'];
      final isFree = rawResult == null;

      final idOrder = (data['objectId'] ?? '').toString();

      if (idOrder.isEmpty) {
        throw Exception('objectId tidak ditemukan dari backend');
      }

      if (!isFree && rawResult is! Map) {
        throw Exception('Format respons QRIS tidak valid');
      }

      final result = isFree
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(rawResult as Map);

      final info = result['additionalInfo'] is Map
          ? Map<String, dynamic>.from(result['additionalInfo'] as Map)
          : <String, dynamic>{};

      final qrCodeData = (result['qrContent'] ?? '').toString();

      if (!isFree && qrCodeData.isEmpty) {
        throw Exception('QR Code tidak ditemukan dari backend');
      }

      final validUntil = DateTime.tryParse(
        (info['validityPeriod'] ?? '').toString(),
      );

      if (isClosed) return;

      emit(
        ReviewOrderState.success(
          qrCodeData: qrCodeData,
          idOrder: idOrder,
          validUntil: validUntil,
          isFree: isFree,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(ReviewOrderState.error(e.toString()));
      _emitLoaded();
    }
  }

  void resetState() {
    _emitLoaded();
  }
}
