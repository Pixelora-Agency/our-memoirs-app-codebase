import 'dart:convert';

class DetectedGphotoCamera {
  final String name;
  final String port;

  const DetectedGphotoCamera({required this.name, required this.port});

  @override
  String toString() => '$name ($port)';
}

List<DetectedGphotoCamera> parseAutoDetectOutput(String rawOutput) {
  final results = <DetectedGphotoCamera>[];
  final portRegex = RegExp(r'^(.*?)\s+(usb:\d+,\d+)\s*$');

  for (final rawLine in const LineSplitter().convert(rawOutput)) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('Model') || line.startsWith('---')) continue;

    final match = portRegex.firstMatch(line);
    if (match != null) {
      final name = match.group(1)!.trim();
      final port = match.group(2)!.trim();
      if (name.isNotEmpty && port.isNotEmpty) {
        results.add(DetectedGphotoCamera(name: name, port: port));
      }
    }
  }
  return results;
}
