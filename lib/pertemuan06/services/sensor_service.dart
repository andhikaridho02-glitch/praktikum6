import 'package:sensors_plus/sensors_plus.dart';

/// Service untuk menangani sensor hardware (Akselerometer & Giroskop).
class SensorService {
  /// Stream data akselerometer termasuk gravitasi bumi (m/s²)
  Stream<AccelerometerEvent> get accelerometerEvents {
    return SensorsPlatform.instance.accelerometerEventStream();
  }

  /// Stream data akselerometer pengguna tanpa komponen gravitasi
  Stream<UserAccelerometerEvent> get userAccelerometerEvents {
    return SensorsPlatform.instance.userAccelerometerEventStream();
  }

  /// Stream data giroskop (kecepatan sudut rotasi rad/s)
  Stream<GyroscopeEvent> get gyroscopeEvents {
    return SensorsPlatform.instance.gyroscopeEventStream();
  }
}
