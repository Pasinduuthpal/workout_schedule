import 'package:hive/hive.dart';

part 'weight_entry.g.dart';

@HiveType(typeId: 1)
class WeightEntry {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final double weight;

  @HiveField(2)
  final String? note;

  WeightEntry({required this.date, required this.weight, this.note});

  Map<String, dynamic> toJson() {
    return {'date': date.toIso8601String(), 'weight': weight, 'note': note};
  }

  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry(
      date: DateTime.parse(json['date']),
      weight: json['weight'].toDouble(),
      note: json['note'],
    );
  }
}
