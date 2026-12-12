import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const RahmahApp());
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(iOS: iosSettings, android: androidSettings);
    await _notifications.initialize(settings);
  }

  static Future<void> scheduleDailyReminder({required int hour, required int minute, required String bodyText}) async {
    await _notifications.cancelAll();
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    const NotificationDetails details = NotificationDetails(
      iOS: DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true),
      android: AndroidNotificationDetails('daily_rahmah_channel', 'نفحات يومية', importance: Importance.max, priority: Priority.high),
    );
    await _notifications.zonedSchedule(
      0,
      'نفحة من رحمة الله 🤍',
      bodyText,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}

class RahmahApp extends StatelessWidget {
  const RahmahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'رحمة الله وعظمته',
      theme: ThemeData(primarySwatch: Colors.teal, scaffoldBackgroundColor: const Color(0xFFF5F7F6)),
      home: const Directionality(textDirection: TextDirection.rtl, child: HomeScreen()),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, List<Map<String, String>>> contentData = {
    'رحمة الله': [
      {'text': 'قال الله تعالى: ﴿قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا ۚ إِنَّهُ هُوَ الْغَفُورُ الرَّحِيمُ﴾', 'source': 'سورة الزمر - آية 53'},
      {'text': 'قال رسول الله ﷺ: "لَمَّا قَضَى اللَّهُ الخَلْقَ كَتَبَ في كِتَابِهِ فَهُوَ عِنْدَهُ فَوْقَ العَرْشِ: إِنَّ رَحْمَتي غَلَبَتْ غَضَبِي".', 'source': 'صحيح البخاري'},
      {'text': 'ما أُغلق بابٌ دونك إلا ليُفتح لك بابٌ أعظم منه رحمةً ولطفاً؛ فالله أرحم بك من أمك وأبيك ومن نفسك التي بين جنبيك.', 'source': 'تأملات'},
    ],
    'عظمة الله وقدرته': [
      {'text': 'قال الله تعالى: ﴿وَمَا قَدَرُوا اللَّهَ حَقَّ قَدْرِهِ وَالْأَرضُ جَمِيعًا قَبْضَتُهُ يَوْمَ الْقِيَامَةِ وَالسَّمَاوَاتُ مَطْوِيَّاتٌ بِيَمِينِهِ ۚ سُبْحَانَهُ وَتَعَالَىٰ عَمَّا يُشْرِكُونَ﴾', 'source': 'سورة الزمر - آية 67'},
      {'text': 'إذا أراد الله أمراً هيّأ أسبابه، وأزال موانعه، وأتمّه على أكمل وجه؛ فسبحان من أمره بين الكاف والنون.', 'source': 'عبارات إيمانية'},
      {'text': 'لا تعجزه دمعةٌ في جوف الليل، ولا أمنيةٌ ظننتها مستحيلة؛ هو الذي يُحيي العظام وهي رميم.', 'source': 'تأملات'},
    ],
    'أحاديث وأدعية': [
      {'text': 'قال رسول الله ﷺ: "لَلَّهُ أَرْحَمُ بِعِبَادِهِ مِنْ هَذِهِ بِوَلَدِهَا" (وأشار إلى امرأة ترضع صبيها).', 'source': 'متفق عليه'},
      {'text': 'اللهم رحمتك أرجو فلا تكلني إلى نفسي طرفة عين، وأصلح لي شأني كله، لا إله إلا أنت.', 'source': 'دعاء مأثور'},
    ],
  };

  String selectedCategory = 'رحمة الله';
  TimeOfDay reminderTime = const TimeOfDay(hour: 9, minute: 0);

  String _getRandomQuote() {
    final allQuotes = contentData.values.expand((list) => list).toList();
    return allQuotes[Random().nextInt(allQuotes.length)]['text']!;
  }

  Future<void> _pickReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: reminderTime, helpText: 'اختر وقت التذكير اليومي', cancelText: 'إلغاء', confirmText: 'حفظ');
    if (picked != null) {
      setState(() => reminderTime = picked);
      await NotificationService.scheduleDailyReminder(hour: picked.hour, minute: picked.minute, bodyText: _getRandomQuote());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم ضبط التذكير اليومي الساعة ${picked.format(context)} ⏰', textAlign: TextAlign.center), backgroundColor: Colors.teal));
      }
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ النص بنجاح 🤍', textAlign: TextAlign.center), duration: Duration(seconds: 2), backgroundColor: Colors.teal));
  }

  @override
  Widget build(BuildContext context) {
    final items = contentData[selectedCategory]!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('نفحات الرحمة والعظمة', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xFF00695C),
        elevation: 0,
        actions: [IconButton(icon: const Icon(Icons.notifications_active_outlined, color: Colors.white), tooltip: 'ضبط الإشعار اليومي', onPressed: _pickReminderTime)],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF00695C),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: contentData.keys.map((category) {
                  final isSelected = category == selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ChoiceChip(
                      label: Text(category, style: TextStyle(color: isSelected ? const Color(0xFF00695C) : Colors.white, fontWeight: FontWeight.bold)),
                      selected: isSelected,
                      selectedColor: Colors.white,
                      backgroundColor: const Color(0xFF004D40),
                      onSelected: (selected) { if (selected) setState(() => selectedCategory = category); },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(item['text']!, style: const TextStyle(fontSize: 18, height: 1.7, color: Color(0xFF263238), fontWeight: FontWeight.w500)),
                        const SizedBox(height: 12),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(item['source']!, style: TextStyle(fontSize: 13, color: Colors.teal.shade700, fontWeight: FontWeight.bold)),
                            IconButton(icon: const Icon(Icons.copy_rounded, color: Colors.teal), tooltip: 'نسخ النص', onPressed: () => _copyToClipboard('${item['text']}\n\n(${item['source']})')),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
