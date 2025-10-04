//import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:noise_meter/noise_meter.dart';
import 'dart:async';

class NoiseService {
  final NoiseMeter _noiseMeter = NoiseMeter();
  StreamSubscription<NoiseReading>? _subscription;

  void startListening(
      Function(double dbValue, String anonId, String groupId) onData,
      String groupId) {
    _subscription = _noiseMeter.noise.listen((NoiseReading reading) {
      // 평균 dB 값 사용
      double db = reading.meanDecibel;
      String anonId = generateUUID(); // UUID 생성
      onData(db, anonId, groupId); // 변경된 saveNoiseSample 호출
    });
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }
}

// UUID 생성 함수
String generateUUID() {
  // 실제 UUID 생성 로직을 추가하세요
  return 'anon-${DateTime.now().millisecondsSinceEpoch}';
}
