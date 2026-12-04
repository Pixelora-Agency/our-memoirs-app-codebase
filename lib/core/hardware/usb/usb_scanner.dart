import 'dart:ffi';

import 'package:dart_libusb/dart_libusb.dart';
import 'package:ffi/ffi.dart';

import 'libusb_loader.dart';

class UsbDeviceInfo {
  final int vendorId;
  final int productId;
  final int busNumber;
  final int deviceAddress;

  const UsbDeviceInfo({
    required this.vendorId,
    required this.productId,
    required this.busNumber,
    required this.deviceAddress,
  });

  String get vidHex =>
      '0x${vendorId.toRadixString(16).padLeft(4, '0').toUpperCase()}';

  String get pidHex =>
      '0x${productId.toRadixString(16).padLeft(4, '0').toUpperCase()}';

  @override
  String toString() =>
      'UsbDeviceInfo(VID: $vidHex, PID: $pidHex, Bus: $busNumber, Addr: $deviceAddress)';
}

class UsbScanner {
  UsbScanner({Libusb? libusb}) : _libusb = libusb ?? LibusbLoader.instance;

  final Libusb _libusb;

  List<UsbDeviceInfo> scanConnectedDevice({int? vendorId, int? productId}) {
    final ctxPtr = calloc<Pointer<libusb_context>>();
    final listPtr = calloc<Pointer<Pointer<libusb_device>>>();
    final descPtr = calloc<libusb_device_descriptor>();

    Pointer<libusb_context>? ctx;
    Pointer<Pointer<libusb_device>>? deviceList;

    try {
      final initCode = _libusb.libusb_init(ctxPtr);
      if (initCode != 0) {
        throw Exception('Failed init libusb (code: $initCode)');
      }
      ctx = ctxPtr.value;
      final deviceCount = _libusb.libusb_get_device_list(ctx, listPtr);
      if (deviceCount < 0) {
        throw Exception('Failed to read list USB Device (code:$deviceCount)');
      }
      deviceList = listPtr.value;

      final devices = <UsbDeviceInfo>[];
      for (var i = 0; i < deviceCount; i++) {
        final dev = deviceList[i];
        final descCode = _libusb.libusb_get_device_descriptor(dev, descPtr);
        if (descCode != 0) continue;

        final desc = descPtr.ref;
        if (vendorId != null && desc.idVendor != vendorId) continue;
        if (productId != null && desc.idProduct != productId) continue;

        devices.add(
          UsbDeviceInfo(
            vendorId: desc.idVendor,
            productId: desc.idProduct,
            busNumber: _libusb.libusb_get_bus_number(dev),
            deviceAddress: _libusb.libusb_get_device_address(dev),
          ),
        );
      }
      return devices;
    } finally {
      if (deviceList != null && deviceList != nullptr) {
        _libusb.libusb_free_device_list(deviceList, 1);
      }
      if (ctx != null && ctx != nullptr) {
        _libusb.libusb_exit(ctx);
      }
      calloc.free(descPtr);
      calloc.free(listPtr);
      calloc.free(ctxPtr);
    }
  }
}
