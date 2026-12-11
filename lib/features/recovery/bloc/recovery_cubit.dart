import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:our_memoirs_codebase/core/network/socket_client.dart';

import '../data/recovery_service.dart';
import 'recovery_state.dart';

class RecoveryCubit extends Cubit<RecoveryState> {
  RecoveryCubit() : super(const RecoveryState.initial());

  final RecoveryService _service = RecoveryService();

  Future<void> check() async {
    emit(const RecoveryState.loading());
    try {
      await SocketClient.instance.ensureConnected();

      final recent = await _service.checkRecentTransaction(
        secretKey: AppConfig.merchantSecretKey,
        merchantCode: AppConfig.merchantCode,
      );

      if (isClosed) return;
      if (recent == null) {
        emit(const RecoveryState.none());
      } else {
        emit(
          RecoveryState.found(
            objectId: recent['objectId'].toString(),
            photoCount: (recent['photoCount'] as num).toInt(),
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(const RecoveryState.none());
    }
  }
}
