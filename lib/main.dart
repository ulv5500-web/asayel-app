import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const AsayelApp());
}

class AsayelApp extends StatelessWidget {
  const AsayelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أصايل للخياطة وتصميم الأزياء',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6A1B4D)),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class TailorOrder {
  String id;
  String customerName;
  String phone;
  String garmentType;
  String fabricDetails;
  String deliveryDate;
  double totalPrice;
  double paidAmount;
  String status;
  String length;
  String shoulder;
  String chest;
  String waist;
  String hips;
  String sleeve;
  String neck;
  String notes;
  List<List>> sketchStrokes;

  TailorOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.garmentType,
    this.fabricDetails = '',
    required this.deliveryDate,
    this.totalPrice = 0,
    this.paidAmount = 0,
    this.status = 'قيد القص',
    this.length = '',
    this.shoulder = '',
    this.chest = '',
    this.waist = '',
    this.hips = '',
    this.sleeve = '',
    this.neck = '',
    this.notes = '',
    List<List>>? sketchStrokes,
  }) : sketchStrokes = sketchStrokes ?? [];

  double get remainingAmount => totalPrice - paidAmount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'phone': phone,
        'garmentType': garmentType,
        'fabricDetails': fabricDetails,
        'deliveryDate': deliveryDate,
        'totalPrice': totalPrice,
        'paidAmount': paidAmount,
        'status': status,
        'length': length,
        'shoulder': shoulder,
        'chest': chest,
        'waist': waist,
        'hips': hips,
        'sleeve': sleeve,
        'neck': neck,
        'notes': notes,
        'sketchStrokes': sketchStrokes,
      };

  factory TailorOrder.fromJson(Map<String, dynamic> json) {
    List<List>> parsedStrokes = [];
    if (json['sketchStrokes'] != null) {
      for (var stroke in (json['sketchStrokes'] as List)) {
        List> pts = [];
        for (var pt in (stroke as List)) {
          pts.add({
            'x': (pt['x'] ?? 0).toDouble(),
            'y': (pt['y'] ?? 0).toDouble(),
          });
        }
        parsedStrokes.add(pts);
      }
    }
    return TailorOrder(
      id: json['id'],
      customerName: json['customerName'] ?? '',
      phone: json['phone'] ?? '',
      garmentType: json['garmentType'] ?? '',
      fabricDetails: json['fabricDetails'] ?? '',
      deliveryDate: json['deliveryDate'] ?? '',
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
      status: json['status'] ?? 'قيد القص',
      length: json['length'] ?? '',
      shoulder: json['shoulder'] ?? '',
      chest: json['chest'] ?? '',
      waist: json['waist'] ?? '',
      hips: json['hips'] ?? '',
      sleeve: json['sleeve'] ?? '',
      neck: json['neck'] ?? '',
      notes: json['notes'] ?? '',
      sketchStrokes: parsedStrokes,
    );
  }
}

String formatDate(DateTime d) {
  return '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
}

String normalizePhone(String raw) {
  String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('00966')) {
    digits = '966${digits.substring(5)}';
  } else if (digits.startsWith('05')) {
    digits = '966${digits.substring(1)}';
  } else if (digits.startsWith('5') && digits.length == 9) {
    digits = '966$digits';
  }
  return digits;
}

class PatternBlueprintPainter extends CustomPainter {
  final String shoulder;
  final String chest;
  final String waist;
  final String hips;
  final String length;
  final String sleeve;
  final String neck;

  PatternBlueprintPainter({
    required this.shoulder,
    required this.chest,
    required this.waist,
    required this.hips,
    required this.length,
    required this.sleeve,
    required this.neck,
  });

  void _drawLabel(Canvas canvas, String text, Offset pos, Color bgColor) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    final rect = Rect.fromCenter(
      center: pos,
      width: tp.width + 10,
      height: tp.height + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = bgColor,
    );
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  void _drawDimLine(Canvas canvas, Offset p1, Offset p2, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    canvas.drawLine(p1, p2, paint);
    if ((p1.dy - p2.dy).abs() < 1) {
      canvas.drawLine(Offset(p1.dx, p1.dy - 4), Offset(p1.dx, p1.dy + 4), paint);
      canvas.drawLine(Offset(p2.dx, p2.dy - 4), Offset(p2.dx, p2.dy + 4), paint);
    } else {
      canvas.drawLine(Offset(p1.dx - 4, p1.dy), Offset(p1.dx + 4, p1.dy), paint);
      canvas.drawLine(Offset(p2.dx - 4, p2.dy), Offset(p2.dx + 4, p2.dy), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF3F7FA);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final gridPaint = Paint()
      ..color = Colors.blueGrey.withOpacity(0.15)
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 18) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final cx = size.width * 0.45;
    final topY = 28.0;
    final botY = size.height - 24.0;
    final h = botY - topY;

    final bodyPaint = Paint()
      ..color = const Color(0xFF6A1B4D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    final fillPaint = Paint()
      ..color = const Color(0xFF6A1B4D).withOpacity(0.08)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(cx - 22, topY);
    path.quadraticBezierTo(cx, topY + 18, cx + 22, topY);
    path.lineTo(cx + 58, topY + 12);
    path.lineTo(cx + 92, topY + h * 0.48);
    path.lineTo(cx + 76, topY + h * 0.51);
    path.lineTo(cx + 48, topY + h * 0.22);
    path.lineTo(cx + 38, topY + h * 0.40);
    path.lineTo(cx + 56, topY + h * 0.62);
    path.lineTo(cx + 68, botY);
    path.lineTo(cx - 68, botY);
    path.lineTo(cx - 56, topY + h * 0.62);
    path.lineTo(cx - 38, topY + h * 0.40);
    path.lineTo(cx - 48, topY + h * 0.22);
    path.lineTo(cx - 76, topY + h * 0.51);
    path.lineTo(cx - 92, topY + h * 0.48);
    path.lineTo(cx - 58, topY + 12);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, bodyPaint);

    final centerLinePaint = Paint()
      ..color = Colors.grey.shade500
      ..strokeWidth = 1;
    for (double y = topY + 14; y < botY; y += 8) {
      canvas.drawLine(Offset(cx, y), Offset(cx, y + 4), centerLinePaint);
    }

    _drawDimLine(canvas, Offset(cx - 58, topY - 8), Offset(cx + 58, topY - 8), Colors.indigo);
    _drawLabel(
      canvas,
      'كتف: ${shoulder.isEmpty ? "-" : shoulder}',
      Offset(cx, topY - 12),
      Colors.indigo,
    );

    if (neck.isNotEmpty) {
      _drawLabel(canvas, 'رقبة: $neck', Offset(cx, topY + 24), Colors.teal.shade700);
    }

    final chestY = topY + h * 0.23;
    _drawDimLine(canvas, Offset(cx - 48, chestY), Offset(cx + 48, chestY), Colors.blue.shade800);
    _drawLabel(
      canvas,
      'صدر: ${chest.isEmpty ? "-" : chest}',
      Offset(cx, chestY),
      Colors.blue.shade800,
    );

    final waistY = topY + h * 0.41;
    _drawDimLine(canvas, Offset(cx - 38, waistY), Offset(cx + 38, waistY), const Color(0xFF6A1B4D));
    _drawLabel(
      canvas,
      'خصر: ${waist.isEmpty ? "-" : waist}',
      Offset(cx, waistY),
      const Color(0xFF6A1B4D),
    );

    final hipsY = topY + h * 0.62;
    _drawDimLine(canvas, Offset(cx - 56, hipsY), Offset(cx + 56, hipsY), Colors.deepOrange.shade800);
    _drawLabel(
      canvas,
      'أرداف: ${hips.isEmpty ? "-" : hips}',
      Offset(cx, hipsY),
      Colors.deepOrange.shade800,
    );

    _drawDimLine(
      canvas,
      Offset(cx - 65, topY + 12),
      Offset(cx - 98, topY + h * 0.48),
      Colors.brown.shade700,
    );
    _drawLabel(
      canvas,
      'كم: ${sleeve.isEmpty ? "-" : sleeve}',
      Offset(cx - 95, topY + h * 0.56),
      Colors.brown.shade700,
    );

    final lenX = size.width - 36.0;
    _drawDimLine(canvas, Offset(lenX, topY), Offset(lenX, botY), Colors.green.shade800);
    _drawLabel(
      canvas,
      'الطول\n${length.isEmpty ? "-" : length}',
      Offset(lenX, topY + h * 0.5),
      Colors.green.shade800,
    );
  }

  @override
  bool shouldRepaint(covariant PatternBlueprintPainter oldDelegate) => true;
}

class FreeSketchPainter extends CustomPainter {
  final List<List>> strokes;
  FreeSketchPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    final grid = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final pen = Paint()
      ..color = const Color(0xFF6A1B4D)
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    for (var stroke in strokes) {
      for (int i = 0; i < stroke.length - 1; i++) {
        canvas.drawLine(
          Offset(stroke[i]['x']!, stroke[i]['y']!),
          Offset(stroke[i + 1]['x']!, stroke[i + 1]['y']!),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant FreeSketchPainter oldDelegate) => true;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TailorOrder> orders = [];
  String searchQuery = '';
  String filterStatus = 'الكل';

  final List<String> statusList = [
    'قيد القص',
    'قيد الخياطة',
    'جاهز للتسليم',
    'تم التسليم',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('asayel_orders_data');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      setState(() {
        orders = decoded.map((e) => TailorOrder.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'asayel_orders_data',
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _sendWhatsAppReady(TailorOrder o) async {
    final phone = normalizePhone(o.phone);
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رقم الجوال غير مسجل أو غير صحيح')),
      );
      return;
    }

    final remText = o.remainingAmount > 0
        ? '\nالمبلغ المتبقي: ${o.remainingAmount.toStringAsFixed(0)} ريال.'
        : '\nتم سداد كامل المبلغ.';

    final msg =
        'السلام عليكم ${o.customerName}، معك أصايل للخياطة وتصميم الأزياء.\n'
        'نبشرك بأن طلبك (${o.garmentType}) أصبح جاهزاً للاستلام.$remText\n'
        'حياك الله في أي وقت.';

    final uri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(msg)}',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح واتساب على الجهاز')),
        );
      }
    }
  }

  void _openBlueprintAndSketchScreen(TailorOrder order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: BlueprintDetailScreen(
            order: order,
            onSaveSketch: (newStrokes) {
              setState(() {
                order.sketchStrokes = newStrokes;
              });
              _saveData();
            },
          ),
        ),
      ),
    );
  }

  void _openOrderDialog({TailorOrder? existing}) {
    final nameCtrl = TextEditingController(text: existing?.customerName ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final typeCtrl = TextEditingController(text: existing?.garmentType ?? '');
    final fabricCtrl = TextEditingController(text: existing?.fabricDetails ?? '');
    final totalCtrl = TextEditingController(
        text: existing != null && existing.totalPrice > 0
            ? existing.totalPrice.toStringAsFixed(0)
            : '');
    final paidCtrl = TextEditingController(
        text: existing != null && existing.paidAmount > 0
            ? existing.paidAmount.toStringAsFixed(0)
            : '');

    final lengthCtrl = TextEditingController(text: existing?.length ?? '');
    final shoulderCtrl = TextEditingController(text: existing?.shoulder ?? '');
    final chestCtrl = TextEditingController(text: existing?.chest ?? '');
    final waistCtrl = TextEditingController(text: existing?.waist ?? '');
    final hipsCtrl = TextEditingController(text: existing?.hips ?? '');
    final sleeveCtrl = TextEditingController(text: existing?.sleeve ?? '');
    final neckCtrl = TextEditingController(text: existing?.neck ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    String currentStatus = existing?.status ?? 'قيد القص';
    DateTime deliveryDate = DateTime.now().add(const Duration(days: 4));

    if (existing != null) {
      final p = existing.deliveryDate.split('/');
      if (p.length == 3) {
        deliveryDate = DateTime(
          int.tryParse(p[0]) ?? DateTime.now().year,
          int.tryParse(p[1]) ?? DateTime.now().month,
          int.tryParse(p[2]) ?? DateTime.now().day,
        );
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(existing == null ? 'طلب تفصيل / تصميم جديد' : 'تعديل الطلب والمقاسات'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('المخطط الهندسي الحي (يتحدث مع المقاسات):',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A1B4D))),
                    const SizedBox(height: 6),
                    Container(
                      height: 210,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF6A1B4D), width: 1.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: CustomPaint(
                          painter: PatternBlueprintPainter(
                            shoulder: shoulderCtrl.text,
                            chest: chestCtrl.text,
                            waist: waistCtrl.text,
                            hips: hipsCtrl.text,
                            length: lengthCtrl.text,
                            sleeve: sleeveCtrl.text,
                            neck: neckCtrl.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('المقاسات الهندسية (سم / إنش):',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A1B4D))),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: lengthCtrl,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(labelText: 'الطول الكلي'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: shoulderCtrl,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(labelText: 'عرض الكتف'),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: chestCtrl,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(labelText: 'محيط الصدر'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: waistCtrl,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(labelText: 'محيط الخصر'),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: hipsCtrl,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(labelText: 'محيط الأرداف'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: sleeveCtrl,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(labelText: 'طول الكم'),
                          ),
                        ),
                      ],
                    ),
                    TextField(
                      controller: neckCtrl,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(labelText: 'مقاس الرقبة / فتحة الصدر'),
                    ),
                    const SizedBox(height: 14),
                    const Text('بيانات العميل والموديل:',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A1B4D))),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'اسم العميل / العميلة'),
                    ),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'رقم الجوال (05xxxxxxxx)'),
                    ),
                    TextField(
                      controller: typeCtrl,
                      decoration: const InputDecoration(
                          labelText: 'نوع الموديل (فستان سهرة، ثوب، عباية...)'),
                    ),
                    TextField(
                      controller: fabricCtrl,
                      decoration: const InputDecoration(labelText: 'نوع القماش واللون'),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: deliveryDate,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setDialogState(() => deliveryDate = picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'تاريخ التسليم المتوقع',
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(formatDate(deliveryDate)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: currentStatus,
                      decoration: const InputDecoration(labelText: 'حالة الطلب'),
                      items: statusList
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setDialogState(() => currentStatus = v!),
                    ),
                    const SizedBox(height: 14),
                    const Text('الحساب والملاحظات:',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6A1B4D))),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: totalCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'السعر الإجمالي'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: paidCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'العربون المدفوع'),
                          ),
                        ),
                      ],
                    ),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'ملاحظات التصميم (تطريز، كسرات، سحاب...)'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final total = double.tryParse(totalCtrl.text) ?? 0;
                    final paid = double.tryParse(paidCtrl.text) ?? 0;

                    setState(() {
                      if (existing == null) {
                        orders.insert(
                          0,
                          TailorOrder(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            customerName: nameCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                            garmentType: typeCtrl.text.trim().isEmpty
                                ? 'تفصيل خاص'
                                : typeCtrl.text.trim(),
                            fabricDetails: fabricCtrl.text.trim(),
                            deliveryDate: formatDate(deliveryDate),
                            totalPrice: total,
                            paidAmount: paid,
                            status: currentStatus,
                            length: lengthCtrl.text.trim(),
                            shoulder: shoulderCtrl.text.trim(),
                            chest: chestCtrl.text.trim(),
                            waist: waistCtrl.text.trim(),
                            hips: hipsCtrl.text.trim(),
                            sleeve: sleeveCtrl.text.trim(),
                            neck: neckCtrl.text.trim(),
                            notes: notesCtrl.text.trim(),
                          ),
                        );
                      } else {
                        existing.customerName = nameCtrl.text.trim();
                        existing.phone = phoneCtrl.text.trim();
                        existing.garmentType = typeCtrl.text.trim();
                        existing.fabricDetails = fabricCtrl.text.trim();
                        existing.deliveryDate = formatDate(deliveryDate);
                        existing.totalPrice = total;
                        existing.paidAmount = paid;
                        existing.status = currentStatus;
                        existing.length = lengthCtrl.text.trim();
                        existing.shoulder = shoulderCtrl.text.trim();
                        existing.chest = chestCtrl.text.trim();
                        existing.waist = waistCtrl.text.trim();
                        existing.hips = hipsCtrl.text.trim();
                        existing.sleeve = sleeveCtrl.text.trim();
                        existing.neck = neckCtrl.text.trim();
                        existing.notes = notesCtrl.text.trim();
                      }
                    });
                    _saveData();
                    Navigator.pop(ctx);
                  },
                  child: const Text('حفظ الطلب'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'قيد القص':
        return Colors.orange.shade800;
      case 'قيد الخياطة':
        return Colors.blue.shade800;
      case 'جاهز للتسليم':
        return Colors.green.shade700;
      case 'تم التسليم':
        return Colors.grey.shade700;
      default:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = orders.where((o) {
      final matchSearch = o.customerName.contains(searchQuery) ||
          o.phone.contains(searchQuery) ||
          o.garmentType.contains(searchQuery);
      if (!matchSearch) return false;
      if (filterStatus != 'الكل' && o.status != filterStatus) return false;
      return true;
    }).toList();

    double totalRemaining = orders
        .where((o) => o.status != 'تم التسليم')
        .fold(0, (s, o) => s + o.remainingAmount);

    int activeCount = orders.where((o) => o.status != 'تم التسليم').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('أصايل للخياطة وتصميم الأزياء',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6A1B4D),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: const Color(0xFFFCE4EC),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('الطلبات النشطة: $activeCount',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Color(0xFF6A1B4D))),
                    Text('المتبقي عند العملاء: ${totalRemaining.toStringAsFixed(0)} ر.س',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (v) => setState(() => searchQuery = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم العميل أو الجوال أو الموديل...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['الكل', ...statusList].map((st) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ChoiceChip(
                          label: Text(st),
                          selected: filterStatus == st,
                          onSelected: (_) => setState(() => filterStatus = st),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد طلبات مسجلة\nاضغط على زر (+) بالأسفل لإضافة طلب تفصيل',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final o = filtered[i];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${o.customerName} - (${o.garmentType})',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 17),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _statusColor(o.status).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      o.status,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: _statusColor(o.status),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('الجوال: ${o.phone} | التسليم: ${o.deliveryDate}'),
                              if (o.fabricDetails.isNotEmpty)
                                Text('القماش: ${o.fabricDetails}'),
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'طول: ${o.length.isEmpty ? "-" : o.length} | '
                                  'كتف: ${o.shoulder.isEmpty ? "-" : o.shoulder} | '
                                  'صدر: ${o.chest.isEmpty ? "-" : o.chest} | '
                                  'خصر: ${o.waist.isEmpty ? "-" : o.waist} | '
                                  'أرداف: ${o.hips.isEmpty ? "-" : o.hips} | '
                                  'كم: ${o.sleeve.isEmpty ? "-" : o.sleeve}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              if (o.notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('ملاحظات: ${o.notes}',
                                    style: const TextStyle(color: Colors.black54)),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                'الإجمالي: ${o.totalPrice.toStringAsFixed(0)} ر.س | '
                                'المدفوع: ${o.paidAmount.toStringAsFixed(0)} ر.س | '
                                'المتبقي: ${o.remainingAmount.toStringAsFixed(0)} ر.س',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const Divider(),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF6A1B4D),
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.architecture, size: 16),
                                      label: const Text('الرسم الهندسي'),
                                      onPressed: () => _openBlueprintAndSketchScreen(o),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green.shade700,
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.send, size: 16),
                                      label: const Text('واتساب'),
                                      onPressed: () {
                                        setState(() => o.status = 'جاهز للتسليم');
                                        _saveData();
                                        _sendWhatsAppReady(o);
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'تعديل الطلب والمقاسات',
                                    icon: const Icon(Icons.edit, color: Colors.indigo),
                                    onPressed: () => _openOrderDialog(existing: o),
                                  ),
                                  IconButton(
                                    tooltip: 'حذف',
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      setState(() => orders.remove(o));
                                      _saveData();
                                    },
                                  ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openOrderDialog(),
        backgroundColor: const Color(0xFF6A1B4D),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('طلب تفصيل جديد'),
      ),
    );
  }
}

class BlueprintDetailScreen extends StatefulWidget {
  final TailorOrder order;
  final Function(List<List>>) onSaveSketch;

  const BlueprintDetailScreen({
    super.key,
    required this.order,
    required this.onSaveSketch,
  });

  @override
  State<BlueprintDetailScreen> createState() => _BlueprintDetailScreenState();
}

class _BlueprintDetailScreenState extends State<BlueprintDetailScreen> {
  late List<List>> strokes;
  List> currentStroke = [];

  @override
  void initState() {
    super.initState();
    strokes = widget.order.sketchStrokes
        .map((s) => s.map((p) => Map<String, double>.from(p)).toList())
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return Scaffold(
      appBar: AppBar(
        title: Text('باترون وتصميم: ${o.customerName}'),
        backgroundColor: const Color(0xFF6A1B4D),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text(
            '1. المخطط الهندسي للمقاسات (الباترون):',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6A1B4D)),
          ),
          const SizedBox(height: 8),
          Container(
            height: 310,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF6A1B4D), width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomPaint(
                painter: PatternBlueprintPainter(
                  shoulder: o.shoulder,
                  chest: o.chest,
                  waist: o.waist,
                  hips: o.hips,
                  length: o.length,
                  sleeve: o.sleeve,
                  neck: o.neck,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '2. لوحة رسم سكتش الموديل (ارسم بإصبعك):',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6A1B4D)),
              ),
              TextButton.icon(
                icon: const Icon(Icons.delete_sweep, color: Colors.red),
                label: const Text('مسح الرسم', style: TextStyle(color: Colors.red)),
                onPressed: () {
                  setState(() {
                    strokes.clear();
                    currentStroke.clear();
                  });
                },
              ),
            ],
          ),
          Container(
            height: 260,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade500, width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: GestureDetector(
                onPanStart: (details) {
                  setState(() {
                    currentStroke = [
                      {'x': details.localPosition.dx, 'y': details.localPosition.dy}
                    ];
                    strokes.add(currentStroke);
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    currentStroke.add({
                      'x': details.localPosition.dx,
                      'y': details.localPosition.dy
                    });
                  });
                },
                child: CustomPaint(
                  painter: FreeSketchPainter(strokes),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6A1B4D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.save),
            label: const Text('حفظ الرسم الهندسي وسكتش الموديل', style: TextStyle(fontSize: 16)),
            onPressed: () {
              widget.onSaveSketch(strokes);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حفظ الرسم مع الطلب بنجاح')),
              );
            },
          ),
        ],
      ),
    );
  }
}
