class Warehouse {
  final int id;
  final String name;
  Warehouse({required this.id, required this.name});
  factory Warehouse.fromJson(Map j) =>
      Warehouse(id: int.tryParse(j['id'].toString()) ?? 0, name: j['name'] ?? '');
}