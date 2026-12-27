import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_order_state.freezed.dart';

@freezed
class ReviewOrderState with _$ReviewOrderState {
  const factory ReviewOrderState.initial({
    @Default(1) int quantity,
    @Default(35000) int totalPrice,
  }) = _Initial;
  const factory ReviewOrderState.loading() = _Loading;
  const factory ReviewOrderState.loaded({
    required int quantity,
    required int totalPrice,
    @Default(0) int discount,
  }) = _Loaded;
  const factory ReviewOrderState.success({
    required String qrCodeData,
    required String idOrder,
    DateTime? validUntil,
    @Default(false) bool isFree,
  }) = _Success;
  const factory ReviewOrderState.error(String message) = _Error;
}
