import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:charts_flutter/flutter.dart' as charts;

class NoiseChart extends StatelessWidget {
  const NoiseChart({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('noise_samples')
          .orderBy('timestamp', descending: true)
          .limit(20) // 최근 20개 데이터
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs.reversed.toList();
        final data = docs.map((doc) {
          final db = doc['db_value'] as double;
          final time = (doc['timestamp'] as Timestamp).toDate();
          return NoiseData(time, db);
        }).toList();

        final series = [
          charts.Series<NoiseData, DateTime>(
            id: 'Noise',
            colorFn: (_, __) => charts.MaterialPalette.blue.shadeDefault,
            domainFn: (NoiseData noise, _) => noise.time,
            measureFn: (NoiseData noise, _) => noise.db,
            data: data,
          )
        ];

        return charts.TimeSeriesChart(
          series,
          animate: true,
          dateTimeFactory: const charts.LocalDateTimeFactory(),
        );
      },
    );
  }
}

class NoiseData {
  final DateTime time;
  final double db;
  NoiseData(this.time, this.db);
}
