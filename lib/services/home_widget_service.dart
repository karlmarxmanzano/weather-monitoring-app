import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  static const String androidProviderName = 'WeatherMonitoringWidgetProvider';
  static const String iosWidgetName = 'WeatherMonitoringWidget';

  // Keys used by native widget to read data
  static const kTemp = 'temp';
  static const kHumidity = 'humidity';
  static const kPressure = 'pressure';
  static const kWindSpeed = 'windSpeed';
  static const kRainfall = 'rainfall';
  static const kUpdatedAt = 'updatedAt';

  static Future<void> saveAndUpdate({
    required double temp,
    required double humidity,
    required double pressure,
    required double windSpeed,
    required double rainfall,
    required int updatedAt,
  }) async {
    // Save values for widget
    await HomeWidget.saveWidgetData<double>(kTemp, temp);
    await HomeWidget.saveWidgetData<double>(kHumidity, humidity);
    await HomeWidget.saveWidgetData<double>(kPressure, pressure);
    await HomeWidget.saveWidgetData<double>(kWindSpeed, windSpeed);
    await HomeWidget.saveWidgetData<double>(kRainfall, rainfall);
    await HomeWidget.saveWidgetData<int>(kUpdatedAt, updatedAt);

    // Ask OS to refresh widget UI
    await HomeWidget.updateWidget(
      name: androidProviderName,
      iOSName: iosWidgetName,
    );
  }
}
