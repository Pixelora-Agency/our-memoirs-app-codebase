class PrinterConfig {
  final String? preferredPrinterName;
  final int copies;

  const PrinterConfig({this.preferredPrinterName, this.copies = 1});

  PrinterConfig copyWith({
    Object? preferredPrinterName = _sentinel,
    int? copies,
  }) {
    return PrinterConfig(
      preferredPrinterName: identical(preferredPrinterName, _sentinel)
          ? this.preferredPrinterName
          : preferredPrinterName as String?,
      copies: copies ?? this.copies,
    );
  }
}

const Object _sentinel = Object();
