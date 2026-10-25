import 'dart:ui';
import 'package:appforge/appforge.dart';

/// Complete English and Arabic dictionaries for the AutoForge digital cockpit.
///
/// Features automotive terminology, unit labels, warning alerts,
/// and bidirectional (BiDi) isolated phrases for safe in-car reading.
class AutoForgeTranslations extends AppTranslations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en': {
          'app_name': 'AutoForge Cockpit',
          'app_subtitle': 'Open-Source Automotive Infotainment',
          
          // Navigation dock
          'nav_cluster': 'Cluster',
          'nav_navigation': 'Navigation',
          'nav_climate': 'Climate',
          'nav_media': 'Media',
          'nav_diagnostics': 'Diagnostics',
          'nav_settings': 'Settings',

          // Cluster & Telemetry
          'speed_unit': 'km/h',
          'speed_mph': 'mph',
          'rpm_unit': 'RPM x1000',
          'power_unit': 'kW',
          'power_output': 'Power Output',
          'regen_braking': 'Regen',
          'battery': 'Battery',
          'range_est': 'Est. Range',
          'range_km': 'km',
          'gear_p': 'PARK',
          'gear_r': 'REV',
          'gear_n': 'NEUT',
          'gear_d': 'DRIVE',
          'gear_s': 'SPORT',
          'ready': 'READY',
          'adas_active': 'Lane Assist Active',
          'adas_standby': 'Lane Assist Standby',
          'cruise_control': 'Cruise 110 km/h',
          
          // Controls & Simulation
          'sim_drive': 'Simulate Drive',
          'sim_stop': 'Stop Drive',
          'accel_pedal': 'Throttle',
          'brake_pedal': 'Brake',
          'lights': 'Headlights',
          'hazards': 'Hazards',
          'autopilot': 'Autopilot',

          // Climate HVAC
          'climate_title': 'Dual-Zone Climate Control',
          'driver_temp': 'Driver',
          'passenger_temp': 'Passenger',
          'fan_speed': 'Fan Speed',
          'ac_auto': 'AUTO A/C',
          'defrost_front': 'Front Defrost',
          'defrost_rear': 'Rear Defrost',
          'seat_warmer': 'Seat Heating',
          'air_recirc': 'Air Recirculation',

          // Media
          'media_title': 'Now Playing',
          'artist': 'M83',
          'track_name': 'Midnight City',
          'album': 'Hurry Up, We\'re Dreaming',
          'volume': 'Volume',
          'source_bluetooth': 'Bluetooth Audio',
          'audio_preset': 'Dolby Atmos Surround',

          // Navigation
          'nav_search_placeholder': 'Search destination, charging stations...',
          'nav_calculating': 'Calculating optimal EV route...',
          'nav_destination': 'Silicon Oasis, Highway 44',
          'nav_next_turn': 'In 800m, take Exit 14 towards Downtown',
          'nav_distance_left': '18.4 km',
          'nav_eta': 'ETA 11:42 AM',
          'nav_eta_min': '14 min remaining',

          // Diagnostics & Vehicle State
          'diag_title': 'Vehicle Telemetry & TPMS',
          'tpms_title': 'Tire Pressure Monitor (PSI)',
          'tpms_front_left': 'Front Left',
          'tpms_front_right': 'Front Right',
          'tpms_rear_left': 'Rear Left',
          'tpms_rear_right': 'Rear Right',
          'tpms_status_ok': 'Optimal',
          'tpms_status_low': 'Low Pressure',
          'motor_temp': 'Motor Temp',
          'inverter_temp': 'Inverter Temp',
          'battery_health': 'Battery Health',
          'lifetime_odometer': 'Lifetime Odometer',
          'save_profile': 'Save Driver Profile',
          'test_tpms_alert': 'Trigger Low Pressure Warning',
          'tpms_alert_title': 'Tire Pressure Alert',
          'tpms_alert_body': 'Front Left tire pressure has dropped to 24 PSI. Please stop safely.',
          'profile_saved': 'Driver profile saved securely to AppStorage.',
          'drive_mode': 'Drive Mode',
          'mode_sport': 'Sport Mode',
          'mode_comfort': 'Comfort Mode',
          'mode_eco': 'Eco Range',
        },

        'ar': {
          'app_name': 'قمرة أوتوفورج',
          'app_subtitle': 'نظام الترفيه والمعلومات للمركبات مفتوح المصدر',
          
          // Navigation dock
          'nav_cluster': 'لوحة العدادات',
          'nav_navigation': 'الملاحة',
          'nav_climate': 'المناخ',
          'nav_media': 'الوسائط',
          'nav_diagnostics': 'فحص المركبة',
          'nav_settings': 'الإعدادات',

          // Cluster & Telemetry
          'speed_unit': 'كم/س',
          'speed_mph': 'ميل/س',
          'rpm_unit': 'دورة/د ×١٠٠٠',
          'power_unit': 'ك.واط',
          'power_output': 'خرج الطاقة',
          'regen_braking': 'شحن كبحي',
          'battery': 'البطارية',
          'range_est': 'المدى التقديري',
          'range_km': 'كم',
          'gear_p': 'وقوف',
          'gear_r': 'رجوع',
          'gear_n': 'حياد',
          'gear_d': 'قيادة',
          'gear_s': 'رياضي',
          'ready': 'جاهز للانطلاق',
          'adas_active': 'مساعد المسار مفعّل',
          'adas_standby': 'مساعد المسار في وضع الاستعداد',
          'cruise_control': 'تثبيت السرعة ١١٠ كم/س',
          
          // Controls & Simulation
          'sim_drive': 'محاكاة القيادة',
          'sim_stop': 'إيقاف القيادة',
          'accel_pedal': 'تسارع',
          'brake_pedal': 'فرامل',
          'lights': 'المصابيح',
          'hazards': 'أضواء التحذير',
          'autopilot': 'القيادة الذاتية',

          // Climate HVAC
          'climate_title': 'التحكم في المناخ ثنائي النطاق',
          'driver_temp': 'السائق',
          'passenger_temp': 'الراكب',
          'fan_speed': 'سرعة المروحة',
          'ac_auto': 'تكييف تلقائي',
          'defrost_front': 'إزالة صقيع الزجاج الأمامي',
          'defrost_rear': 'إزالة صقيع الزجاج الخلفي',
          'seat_warmer': 'تدفئة المقاعد',
          'air_recirc': 'إعادة تدوير الهواء',

          // Media
          'media_title': 'المشغل الصوتي',
          'artist': 'إم ٨٣',
          'track_name': 'مدينة منتصف الليل',
          'album': 'أسرع، نحن نحلم',
          'volume': 'مستوى الصوت',
          'source_bluetooth': 'صوت عبر البلوتوث',
          'audio_preset': 'محيطي دولبي أتموس',

          // Navigation
          'nav_search_placeholder': 'ابحث عن وجهة أو محطات الشحن السريع...',
          'nav_calculating': 'جارٍ حساب المسار الأمثل للمركبة الكهربائية...',
          'nav_destination': 'واحة دبي للسيليكون، طريق ٤٤',
          'nav_next_turn': 'بعد ٨٠٠ متر، اسلك المخرج ١٤ باتجاه وسط المدينة',
          'nav_distance_left': '١٨.٤ كم',
          'nav_eta': 'الوصول المتوقع ١١:٤٢ ص',
          'nav_eta_min': '١٤ دقيقة متبقية',

          // Diagnostics & Vehicle State
          'diag_title': 'فحص المركبة وضغط الإطارات',
          'tpms_title': 'مراقبة ضغط الإطارات (رطل/بوصة²)',
          'tpms_front_left': 'الأمامي الأيسر',
          'tpms_front_right': 'الأمامي الأيمن',
          'tpms_rear_left': 'الخلفي الأيسر',
          'tpms_rear_right': 'الخلفي الأيمن',
          'tpms_status_ok': 'مثالي',
          'tpms_status_low': 'ضغط منخفض',
          'motor_temp': 'حرارة المحرك',
          'inverter_temp': 'حرارة العاكس',
          'battery_health': 'صحة البطارية',
          'lifetime_odometer': 'عداد المسافات الإجمالي',
          'save_profile': 'حفظ ملف السائق',
          'test_tpms_alert': 'تجربة تنبيه انخفاض الضغط',
          'tpms_alert_title': 'تحذير ضغط الإطارات',
          'tpms_alert_body': 'انخفض ضغط الإطار الأمامي الأيسر إلى ٢٤ رطل/بوصة². يُرجى التوقف بأمان.',
          'profile_saved': 'تم حفظ ملف السائق بأمان في AppStorage.',
          'drive_mode': 'وضع القيادة',
          'mode_sport': 'الوضع الرياضي',
          'mode_comfort': 'الوضع المريح',
          'mode_eco': 'الوضع الاقتصادي',
        },
      };

  @override
  List<Locale> get supportedLocales => const [
        Locale('en'),
        Locale('ar'),
      ];
}
