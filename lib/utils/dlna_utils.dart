import 'package:dlna_dart/dlna.dart';

/// dlna_dart 0.1.4 resolves bare Lebo paths against URLBase itself.
void normalizeLegacyDlnaControlUrls(DLNADevice device) {
  for (final service in device.info.serviceList) {
    final path = service['controlURL'];
    if (path is String && path.startsWith('./_urn:schemas-upnp-org:service:')) {
      service['controlURL'] = path.substring(2);
    }
  }
}
