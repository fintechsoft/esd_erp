
class Vendor {
  final int id;
  final String name;
  Vendor({required this.id, required this.name});
  factory Vendor.fromJson(Map j) =>
      Vendor(id: int.tryParse(j['id'].toString()) ?? 0, name: j['name'] ?? '');
}