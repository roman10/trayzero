import 'package:cleartray/infrastructure/sync/lan_discovery.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _wifi = LocalInterfaceAddress(
  address: '192.168.1.20',
  interface: 'wlan0',
  wifi: true,
);
const _androidHotspot = LocalInterfaceAddress(
  address: '10.120.4.1',
  interface: 'ap0',
  broadcast: true,
);
const _iosHotspot = LocalInterfaceAddress(
  address: '172.20.10.1',
  interface: 'bridge100',
  broadcast: true,
);
// Mobile data can use a private address behind carrier NAT.
const _mobileData = LocalInterfaceAddress(
  address: '10.32.7.9',
  interface: 'rmnet_data0',
  excluded: true,
);
const _vpn = LocalInterfaceAddress(
  address: '10.8.0.2',
  interface: 'tun0',
  pointToPoint: true,
  excluded: true,
);

void main() {
  group('pickLocalAddress', () {
    test('takes Wi-Fi over the hotspot, whichever is listed first', () {
      expect(pickLocalAddress([_androidHotspot, _wifi]), '192.168.1.20');
      expect(pickLocalAddress([_wifi, _androidHotspot]), '192.168.1.20');
    });

    test('takes the first Wi-Fi network listed, the active one', () {
      const other = LocalInterfaceAddress(
        address: '10.0.0.5',
        interface: 'wlan1',
        wifi: true,
      );
      expect(pickLocalAddress([other, _wifi]), '10.0.0.5');
    });

    test('falls back to the device’s own hotspot', () {
      expect(pickLocalAddress([_mobileData, _androidHotspot]), '10.120.4.1');
      expect(pickLocalAddress([_vpn, _iosHotspot]), '172.20.10.1');
    });

    test('never takes mobile data or a VPN', () {
      expect(pickLocalAddress([_mobileData, _vpn]), isNull);
      // Even when they look like a local network.
      expect(
        pickLocalAddress([
          const LocalInterfaceAddress(
            address: '10.32.7.9',
            interface: 'rmnet_data0',
            broadcast: true,
            excluded: true,
          ),
        ]),
        isNull,
      );
    });

    test('needs a broadcast address and no point-to-point link', () {
      expect(
        pickLocalAddress([
          const LocalInterfaceAddress(address: '10.1.1.1', interface: 'x0'),
          const LocalInterfaceAddress(
            address: '10.1.1.2',
            interface: 'ppp0',
            broadcast: true,
            pointToPoint: true,
          ),
        ]),
        isNull,
      );
    });

    test('takes only private IPv4 addresses', () {
      expect(
        pickLocalAddress([
          const LocalInterfaceAddress(
            address: '203.0.113.4',
            interface: 'wlan0',
            wifi: true,
          ),
          const LocalInterfaceAddress(
            address: '192.0.0.4',
            interface: 'v4-rmnet',
            broadcast: true,
          ),
          const LocalInterfaceAddress(
            address: '127.0.0.1',
            interface: 'lo',
            broadcast: true,
          ),
          const LocalInterfaceAddress(
            address: 'fe80::1',
            interface: 'wlan0',
            wifi: true,
          ),
          _androidHotspot,
        ]),
        '10.120.4.1',
      );
    });

    test('puts link-local addresses last within each kind', () {
      const linkLocal = LocalInterfaceAddress(
        address: '169.254.3.3',
        interface: 'wlan0',
        wifi: true,
      );
      expect(pickLocalAddress([linkLocal, _androidHotspot]), '169.254.3.3');
      expect(pickLocalAddress([linkLocal, _wifi]), '192.168.1.20');
    });
  });

  group('pickLocalAddresses', () {
    test('lists Wi-Fi and then the hotspot, whichever is listed first', () {
      expect(pickLocalAddresses([_androidHotspot, _mobileData, _wifi]), [
        '192.168.1.20',
        '10.120.4.1',
      ]);
      expect(pickLocalAddresses([_iosHotspot, _wifi]), [
        '192.168.1.20',
        '172.20.10.1',
      ]);
    });

    test('keeps the listed order within each kind, link-local last', () {
      const otherWifi = LocalInterfaceAddress(
        address: '10.0.0.5',
        interface: 'wlan1',
        wifi: true,
      );
      const linkLocal = LocalInterfaceAddress(
        address: '169.254.3.3',
        interface: 'wlan0',
        wifi: true,
      );
      expect(
        pickLocalAddresses([_androidHotspot, linkLocal, otherWifi, _wifi]),
        ['10.0.0.5', '192.168.1.20', '169.254.3.3', '10.120.4.1'],
      );
    });

    test('leaves out mobile data, VPNs and what isn\'t a local address', () {
      expect(
        pickLocalAddresses([
          _mobileData,
          _vpn,
          const LocalInterfaceAddress(
            address: '127.0.0.1',
            interface: 'lo',
            broadcast: true,
          ),
          const LocalInterfaceAddress(
            address: '203.0.113.4',
            interface: 'wlan0',
            wifi: true,
          ),
          const LocalInterfaceAddress(address: '10.1.1.1', interface: 'x0'),
          _androidHotspot,
        ]),
        ['10.120.4.1'],
      );
      expect(pickLocalAddresses([_mobileData, _vpn]), isEmpty);
    });

    test('names an address once', () {
      expect(pickLocalAddresses([_wifi, _wifi]), ['192.168.1.20']);
    });
  });

  group('LanDiscovery.localAddress', () {
    const channel = MethodChannel('app.cleartray/lan_discovery');
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('picks from the addresses a phone lists', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'localAddresses');
        return [
          {'address': '10.32.7.9', 'interface': 'rmnet0', 'excluded': true},
          'not an entry',
          {'interface': 'no address'},
          {
            'address': '172.20.10.1',
            'interface': 'bridge100',
            'wifi': false,
            'broadcast': true,
            'pointToPoint': false,
          },
        ];
      });
      expect(await const LanDiscovery().localAddress(), '172.20.10.1');
    });

    test('lists Wi-Fi and the hotspot of a phone on both', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => [
          {
            'address': '172.20.10.1',
            'interface': 'bridge100',
            'broadcast': true,
          },
          {'address': '192.168.1.20', 'interface': 'en0', 'wifi': true},
        ],
      );
      expect(await const LanDiscovery().localAddresses(), [
        '192.168.1.20',
        '172.20.10.1',
      ]);
      expect(await const LanDiscovery().localAddress(), '192.168.1.20');
    });

    test('asks macOS for its own pick', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'localAddresses') {
          throw MissingPluginException();
        }
        return call.method == 'localAddress' ? '192.168.1.8' : null;
      });
      expect(await const LanDiscovery().localAddress(), '192.168.1.8');
      expect(await const LanDiscovery().localAddresses(), ['192.168.1.8']);
    });
  });
}
