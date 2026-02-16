import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

const mainColor = Color(0xFF1E88E5);
const bgColor = Color(0xFFF4F6F9);
const winColor = Color(0xFF4CAF50);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CompareScreen(),
    );
  }
}

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {

  final price1 = TextEditingController();
  final qty1 = TextEditingController();
  final price2 = TextEditingController();
  final qty2 = TextEditingController();
  final price3 = TextEditingController();
  final qty3 = TextEditingController();

  final portion1 = TextEditingController();
  final portion2 = TextEditingController();
  final portion3 = TextEditingController();

  final servings1 = TextEditingController();
  final servings2 = TextEditingController();
  final servings3 = TextEditingController();

  bool portionMode1 = false;
  bool portionMode2 = false;
  bool portionMode3 = false;

  String unit1 = 'جرام';
  String unit2 = 'جرام';
  String unit3 = 'جرام';

  bool showThird = false;
  int? winnerIndex;
  String result = '';

  double totalQty(bool portionMode, TextEditingController qty,
      TextEditingController portion, TextEditingController servings) {
    if (!portionMode) {
      return double.tryParse(qty.text) ?? 0;
    } else {
      final p = double.tryParse(portion.text) ?? 0;
      final s = double.tryParse(servings.text) ?? 0;
      return p * s;
    }
  }

  void compare() {
    winnerIndex = null;

    if (unit1 != unit2 || (showThird && unit1 != unit3)) {
      setState(() => result = 'الوحدات مختلفة ⚠️');
      return;
    }

    final p1 = double.tryParse(price1.text) ?? 0;
    final p2 = double.tryParse(price2.text) ?? 0;
    final q1 = totalQty(portionMode1, qty1, portion1, servings1);
    final q2 = totalQty(portionMode2, qty2, portion2, servings2);

    if (p1 == 0 || p2 == 0 || q1 == 0 || q2 == 0) {
      setState(() => result = 'أدخل القيم صح 😅');
      return;
    }

    List<double> values = [p1 / q1, p2 / q2];

    if (showThird) {
      final p3 = double.tryParse(price3.text) ?? 0;
      final q3 = totalQty(portionMode3, qty3, portion3, servings3);
      if (p3 > 0 && q3 > 0) values.add(p3 / q3);
    }

    double best = values.reduce((a, b) => a < b ? a : b);
    winnerIndex = values.indexOf(best);

    setState(() {
      result = 'المقاس رقم ${winnerIndex! + 1} هو الأوفر 🔥';
    });
  }

  Widget card(
      int index,
      TextEditingController price,
      TextEditingController qty,
      TextEditingController portion,
      TextEditingController servings,
      bool portionMode,
      Function(bool) onMode,
      String unit,
      Function(String?) onUnit) {

    bool win = winnerIndex == index;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: win ? winColor.withOpacity(.15) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: win ? winColor : Colors.transparent, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
          )
        ],
      ),
      child: Column(
        children: [

          Text('المقاس ${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold,fontSize:18)),

          SwitchListTile(
            value: portionMode,
            onChanged: onMode,
            title: const Text('إدخال بالحصة'),
            dense: true,
          ),

          TextField(
            controller: price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'السعر',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),

          const SizedBox(height:6),

          if (!portionMode)
            TextField(
              controller: qty,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الكمية',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            )
          else ...[
            TextField(
              controller: portion,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'وزن الحصة',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height:6),
            TextField(
              controller: servings,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'عدد الحصص',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],

          const SizedBox(height:6),

          DropdownButtonFormField<String>(
            value: unit,
            items: const [
              DropdownMenuItem(value: 'جرام', child: Text('جرام')),
              DropdownMenuItem(value: 'مل', child: Text('مل')),
              DropdownMenuItem(value: 'عدد', child: Text('عدد')),
            ],
            onChanged: onUnit,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> buildCards() {
    List<Widget> list = [
      card(0,price1,qty1,portion1,servings1,portionMode1,
          (v)=>setState(()=>portionMode1=v),unit1,(v)=>setState(()=>unit1=v!)),
      card(1,price2,qty2,portion2,servings2,portionMode2,
          (v)=>setState(()=>portionMode2=v),unit2,(v)=>setState(()=>unit2=v!)),
    ];

    if(showThird){
      list.add(
        card(2,price3,qty3,portion3,servings3,portionMode3,
            (v)=>setState(()=>portionMode3=v),unit3,(v)=>setState(()=>unit3=v!))
      );
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('وزّنها'),
        centerTitle: true,
        backgroundColor: mainColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [

            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.only(bottom: 120),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 420,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: .85,
                ),
                itemCount: buildCards().length,
                itemBuilder: (context, index) {
                  return buildCards()[index];
                },
              ),
            ),

            TextButton(
              onPressed: ()=>setState(()=>showThird=!showThird),
              child: Text(showThird?'إخفاء المقاس الثالث':'إضافة مقاس ثالث'),
            ),

            const SizedBox(height:8),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: compare,
                style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14))),
                child: const Text('وزّنها',
                    style: TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
