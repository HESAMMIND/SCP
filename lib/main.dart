import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const SCPApp());
}

class SCPApp extends StatelessWidget {
  const SCPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SCP',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF101010),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int completed = 0;
  int bestScore = 0;

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      completed = prefs.getInt('completed') ?? 0;
      bestScore = prefs.getInt('bestScore') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SCP',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 25),
            const Text(
              'مرکز آموزش و تحلیل رفتار انسان',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: Color(0xFFD4AF37),
              ),
            ),
            const SizedBox(height: 30),
            progressCard(),
            const SizedBox(height: 15),
            infoCard('تعداد جلسات تکمیل‌شده', '$completed از ۴۳۲'),
            infoCard('بهترین نمره', '$bestScore٪'),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CoursePage(),
                  ),
                );
              },
              child: const Text('ورود به دوره آموزشی'),
            ),
          ],
        ),
      ),
    );
  }

  Widget progressCard() {
    return Card(
      color: const Color(0xFF242424),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Text('پیشرفت کل دوره'),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: completed / 432,
              color: const Color(0xFFD4AF37),
              backgroundColor: Colors.grey,
            ),
            const SizedBox(height: 8),
            Text('${(completed / 432 * 100).toStringAsFixed(1)}٪'),
          ],
        ),
      ),
    );
  }

  Widget infoCard(String title, String value) {
    return Card(
      color: const Color(0xFF242424),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(color: Color(0xFFD4AF37)),
        ),
      ),
    );
  }
}

class CoursePage extends StatelessWidget {
  const CoursePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دوره آموزشی SCP')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Card(
            color: const Color(0xFF242424),
            child: ListTile(
              leading: const Icon(
                Icons.lock_open,
                color: Color(0xFFD4AF37),
              ),
              title: Text('سطح ${index + 1}'),
              subtitle: const Text('۶ ماه آموزشی'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                if (index == 0) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LessonPage(),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class LessonPage extends StatefulWidget {
  const LessonPage({super.key});

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  int? selected;
  bool submitted = false;

  final questions = [
    {
      'q': 'ادراک چیست؟',
      'a': ['تفسیر اطلاعات حسی', 'فقط دیدن اشیا', 'ذخیره اطلاعات'],
      'correct': 0,
    },
    {
      'q': 'کدام مورد بر ادراک اثر می‌گذارد؟',
      'a': ['تجربه قبلی', 'انتظارات', 'هر دو مورد'],
      'correct': 2,
    },
    {
      'q': 'آیا مشاهده با قضاوت یکسان است؟',
      'a': ['بله', 'خیر'],
      'correct': 1,
    },
    {
      'q': 'آیا دو نفر ممکن است یک اتفاق را متفاوت درک کنند؟',
      'a': ['بله', 'خیر'],
      'correct': 0,
    },
    {
      'q': 'بهترین کار قبل از نتیجه‌گیری چیست؟',
      'a': ['قضاوت سریع', 'بررسی شواهد', 'اعتماد به حدس'],
      'correct': 1,
    },
  ];

  Future<void> submitQuiz() async {
    if (selected == null) return;

    int correct = 0;
    for (final question in questions) {
      if (selected == question['correct']) {
        correct++;
      }
    }

    final score = (correct / questions.length * 100).round();
    final prefs = await SharedPreferences.getInstance();

    if (score >= 80) {
      final old = prefs.getInt('completed') ?? 0;
      await prefs.setInt('completed', old < 1 ? 1 : old);

      final best = prefs.getInt('bestScore') ?? 0;
      if (score > best) {
        await prefs.setInt('bestScore', score);
      }
    }

    setState(() {
      submitted = true;
    });

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF242424),
        title: const Text('نتیجه آزمون'),
        content: Text(
          'نمره شما: $score٪\n'
          '${score >= 80 ? 'جلسه با موفقیت تکمیل شد.' : 'برای تکمیل جلسه باید حداقل ۸۰٪ بگیرید.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('باشه'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('جلسه اول: ادراک انسان')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'ذهن انسان چگونه واقعیت را درک می‌کند؟',
            style: TextStyle(
              color: Color(0xFFD4AF37),
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'ادراک فرایندی است که طی آن ذهن اطلاعات حسی را دریافت، سازمان‌دهی و تفسیر می‌کند.\n\n'
            'ما جهان را صرفاً ثبت نمی‌کنیم؛ بلکه تجربه‌های قبلی، انتظارات، توجه و وضعیت هیجانی ما بر برداشت‌مان اثر می‌گذارند.\n\n'
            'برای تحلیل دقیق، چهار مرحله را رعایت کن:\n'
            '۱. مشاهده دقیق اتفاق\n'
            '۲. جداکردن مشاهده از برداشت شخصی\n'
            '۳. ساخت چند فرضیه احتمالی\n'
            '۴. بررسی شواهد برای ارزیابی فرضیه‌ها\n\n'
            'نکته علمی: یک رفتار یا حرکت بدن به‌تنهایی نمی‌تواند دروغ‌گویی یا نیت فرد را ثابت کند.',
            style: TextStyle(fontSize: 16, height: 1.8),
          ),
          const Divider(height: 35),
          const Text(
            'آزمون جلسه اول',
            style: TextStyle(
              color: Color(0xFFD4AF37),
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(questions.length, (index) {
            final q = questions[index];
            final answers = q['a'] as List<String>;

            return Card(
              color: const Color(0xFF242424),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${index + 1}. ${q['q']}'),
                    ...List.generate(answers.length, (i) {
                      return RadioListTile<int>(
                        value: i,
                        groupValue: selected,
                        title: Text(answers[i]),
                        onChanged: submitted
                            ? null
                            : (value) {
                                setState(() {
                                  selected = value;
                                });
                              },
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
          ElevatedButton(
            onPressed: selected == null || submitted ? null : submitQuiz,
            child: const Text('ثبت پاسخ‌ها'),
          ),
        ],
      ),
    );
  }
}
