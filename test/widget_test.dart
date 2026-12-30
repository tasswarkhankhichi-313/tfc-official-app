import 'package:flutter_test/flutter_test.dart';
import 'package:tfc_official/models/tfc_models.dart';
void main() {
  test('Club details survive JSON round trip', () {
    final club = TfcClub(id: 'test', name: 'BFC', chairmanName: 'Chairman', managerName: 'Manager');
    final restored = TfcClub.fromJson(club.toJson());
    expect(restored.name, 'BFC');
    expect(restored.chairmanName, 'Chairman');
    expect(restored.managerName, 'Manager');
  });
}
