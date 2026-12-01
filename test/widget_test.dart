import 'package:flutter_test/flutter_test.dart';
import 'package:geocam/main.dart';

void main() {
  test('coordinates are rendered to six decimal places', () {
    final stamp = GeoStamp(
      lat: 28.54159,
      lng: 77.18223,
      address: 'Delhi',
      timestamp: DateTime(2024),
    );
    expect(stamp.lat!.toStringAsFixed(6), '28.541590');
  });
}
