import 'package:paired_store/paired_store.dart' as paired;

export 'package:paired_store/transport.dart'
    show LanAccess, LocalInterfaceAddress, pickLocalAddress, pickLocalAddresses;

/// Finds Trayzero's Wi-Fi hosts by the names that released versions use.
/// Both Info.plist files list the service type too.
class LanDiscovery extends paired.LanDiscovery {
  const LanDiscovery()
    : super(serviceType: '_trayzero-sync._tcp', namePrefix: 'Trayzero-');
}
