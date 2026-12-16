import 'package:http/http.dart' as http;
import 'dart:convert';

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// 엑셀 및 인쇄 기능을 위한 추가 패키지들
import 'package:excel/excel.dart' hide Border;
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:flutter/material.dart';

void main() {
  runApp(const SarojavaApp());
}

class SarojavaApp extends StatelessWidget {
  const SarojavaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '사로자바 송품장',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFE0E9),
          primary: const Color(0xFFFFD6E0),
          surface: const Color(0xFFFFF8F9),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8F9), // 전체적으로 더 연해진 은은한 핑크 배경
        cardColor: Colors.white,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black),
          titleMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
          bodyLarge: TextStyle(fontSize: 20, color: Colors.black),
          bodyMedium: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// ==========================================
// 1. 홈 화면 (출하 내역 목록 및 작성 시작)
// ==========================================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('사로자바 복숭아 송품장', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: const Color(0xFFFFE0E9), // 연해진 상단 앱바
        centerTitle: true,
        toolbarHeight: 70,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 80,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const InvoiceFormScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 247, 94, 155),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 3,
                ),
                icon: const Icon(Icons.add_circle, size: 36, color: Colors.white),
                label: const Text('새 송품장 만들기', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: const [
                Icon(Icons.history, size: 28, color: Colors.black),
                SizedBox(width: 8),
                Text('최근 작성한 송품장', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: const [
                  InvoiceHistoryCard(date: '2026년 6월 7일', receiver: '채과원 귀중', totalQty: 187, totalAmount: '2,294,000'),
                  InvoiceHistoryCard(date: '2026년 6월 5일', receiver: '채과원 귀중', totalQty: 152, totalAmount: '1,850,000'),
                  InvoiceHistoryCard(date: '2026년 6월 2일', receiver: '서울청과 귀중', totalQty: 210, totalAmount: '2,600,000'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InvoiceHistoryCard extends StatelessWidget {
  final String date;
  final String receiver;
  final int totalQty;
  final String totalAmount;

  const InvoiceHistoryCard({
    super.key,
    required this.date,
    required this.receiver,
    required this.totalQty,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        title: Text('$date  |  $receiver', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('총 $totalQty 박스 / $totalAmount 원', style: const TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.w600)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 24, color: Colors.black),
        onTap: () {},
      ),
    );
  }
}

// ==========================================
// 2. 송품장 작성 및 품목 추가 화면
// ==========================================
class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final List<Map<String, dynamic>> items = [];

  final TextEditingController receiverCtrl = TextEditingController(text: '채과원 귀중');
  final TextEditingController varietyCtrl = TextEditingController(text: '황귀비');
  final TextEditingController fruitCountCtrl = TextEditingController(text: '4');
  final TextEditingController qtyCtrl = TextEditingController(text: '40');
  final TextEditingController priceCtrl = TextEditingController(text: '13000');

  final TextEditingController driverNameCtrl = TextEditingController(text: '김병호');
  final TextEditingController truckNoCtrl = TextEditingController(text: '경기86아3020');
  final TextEditingController driverPhoneCtrl = TextEditingController(text: '010-2170-2613');

  @override
  void dispose() {
    receiverCtrl.dispose();
    varietyCtrl.dispose();
    fruitCountCtrl.dispose();
    qtyCtrl.dispose();
    priceCtrl.dispose();
    driverNameCtrl.dispose();
    truckNoCtrl.dispose();
    driverPhoneCtrl.dispose();
    super.dispose();
  }

  void _addItem() {
    final String variety = varietyCtrl.text.trim();
    final int qty = int.tryParse(qtyCtrl.text) ?? 0;
    final int price = int.tryParse(priceCtrl.text) ?? 0;
    final int fruitCount = int.tryParse(fruitCountCtrl.text) ?? 0;

    if (variety.isNotEmpty && qty > 0 && price > 0) {
      setState(() {
        items.add({
          'variety': variety,
          'fruitCount': fruitCount,
          'qty': qty,
          'price': price,
          'amount': qty * price,
        });
      });
      qtyCtrl.clear();
      priceCtrl.clear();
    }
  }

  int get totalQty => items.fold(0, (sum, item) => sum + (item['qty'] as int));
  int get totalAmount => items.fold(0, (sum, item) => sum + (item['amount'] as int));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF0), // 연한 아이보리 배경 유지
      appBar: AppBar(
        title: const Text('송품장 작성', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: const Color(0xFFFFE0E9), // 더 연해진 상단 앱바
        iconTheme: const IconThemeData(color: Colors.black, size: 28),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('1. 받는 분 (수신처 직접 입력)'),
            Card(
              elevation: 1,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: receiverCtrl,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                      decoration: const InputDecoration(
                        labelText: '수신처 입력',
                        labelStyle: TextStyle(fontSize: 18, color: Colors.black),
                        border: OutlineInputBorder(),
                        hintText: '예: 채과원 귀중',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: ['채과원 귀중', '서울청과 귀중', '농협공판장 귀중'].map((preset) {
                        return ActionChip(
                          backgroundColor: const Color(0xFFF5F0E6),
                          label: Text(preset, style: const TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold)),
                          onPressed: () {
                            setState(() {
                              receiverCtrl.text = preset;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('2. 복숭아 품목 입력'),
            Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: varietyCtrl,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                      decoration: const InputDecoration(
                        labelText: '품종 직접 입력',
                        labelStyle: TextStyle(fontSize: 18, color: Colors.black),
                        border: OutlineInputBorder(),
                        hintText: '예: 황귀비, 천도, 백도 등',
                        fillColor: Colors.white,
                        filled: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: ['황귀비', '마도까', '키라라', '유명'].map((v) {
                        return ActionChip(
                          backgroundColor: const Color(0xFFF5F0E6),
                          label: Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                          onPressed: () {
                            setState(() {
                              varietyCtrl.text = v;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildInputField('과수 (크기)', fruitCountCtrl, '과', flex: 1),
                        const SizedBox(width: 8),
                        _buildInputField('수량 (박스)', qtyCtrl, '박스', flex: 1),
                        const SizedBox(width: 8),
                        _buildInputField('단가 (원)', priceCtrl, '원', flex: 1),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _addItem,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD6E0), // 더 연해진 핑크 버튼
                          foregroundColor: Colors.black,
                        ),
                        icon: const Icon(Icons.add, size: 28, color: Colors.black),
                        label: const Text('목록에 추가하기', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('3. 작성 내역 (자동 계산)'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  ...items.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var item = entry.value;
                    return ListTile(
                      title: Text('${item['variety']} (${item['fruitCount']}과) - ${item['qty']}박스', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                      subtitle: Text('단가: ${item['price']}원 → 합계: ${item['amount']}원', style: const TextStyle(fontSize: 16, color: Colors.black)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.black, size: 30),
                        onPressed: () => setState(() => items.removeAt(idx)),
                      ),
                    );
                  }),
                  Divider(height: 1, thickness: 1.5, color: Colors.grey.shade300),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('총 $totalQty 박스', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
                        Text('합계: $totalAmount 원', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('4. 운송 기사 정보'),
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(controller: driverNameCtrl, decoration: const InputDecoration(labelText: '기사 성명', labelStyle: TextStyle(fontSize: 18, color: Colors.black)), style: const TextStyle(fontSize: 20, color: Colors.black)),
                    TextField(controller: truckNoCtrl, decoration: const InputDecoration(labelText: '차량 번호', labelStyle: TextStyle(fontSize: 18, color: Colors.black)), style: const TextStyle(fontSize: 20, color: Colors.black)),
                    TextField(controller: driverPhoneCtrl, decoration: const InputDecoration(labelText: '전화번호', labelStyle: TextStyle(fontSize: 18, color: Colors.black)), style: const TextStyle(fontSize: 20, color: Colors.black)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 70,
              child: ElevatedButton(
                onPressed: () {
                  final String finalReceiver = receiverCtrl.text.trim().isEmpty ? '미정' : receiverCtrl.text.trim();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InvoicePreviewScreen(
                        receiver: finalReceiver,
                        items: items,
                        totalQty: totalQty,
                        totalAmount: totalAmount,
                        driverName: driverNameCtrl.text,
                        truckNo: truckNoCtrl.text,
                        driverPhone: driverPhoneCtrl.text,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD6E0), // 더 연해진 핑크 하단 메인 버튼
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('미리보기 및 출하 발행', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String suffix, {required int flex}) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          suffixText: suffix,
          suffixStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        ),
      ),
    );
  }
}

// ==========================================
// 3. 송품장 종이 양식 미리보기 및 전송/엑셀 출력 화면
// ==========================================
class InvoicePreviewScreen extends StatelessWidget {
  final String receiver;
  final List<Map<String, dynamic>> items;
  final int totalQty;
  final int totalAmount;
  final String driverName;
  final String truckNo;
  final String driverPhone;

  static const Color greenButtonColor = Color(0xFF2E7D32);

  const InvoicePreviewScreen({
    super.key,
    required this.receiver,
    required this.items,
    required this.totalQty,
    required this.totalAmount,
    required this.driverName,
    required this.truckNo,
    required this.driverPhone,
  });

  // [기능 1] 엑셀 파일 생성 및 저장
  Future<void> _exportToExcel(BuildContext context) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheetObject = excel['송품장'];
      excel.setDefaultSheet('송품장');

      // 헤더 추가
      sheetObject.appendRow([
        TextCellValue('품종'), TextCellValue('과수'), TextCellValue('수량(박스)'), TextCellValue('금액(원)')
      ]);

      // 품목 데이터 추가
      for (var item in items) {
        sheetObject.appendRow([
          TextCellValue(item['variety'].toString()),
          TextCellValue('${item['fruitCount']}과'),
          TextCellValue('${item['qty']}'),
          TextCellValue('${item['amount']}'),
        ]);
      }

      // 빈 줄 및 총계 추가
      sheetObject.appendRow([TextCellValue('')]);
      sheetObject.appendRow([
        TextCellValue('총 수량:'), TextCellValue('$totalQty 박스'), 
        TextCellValue('총 금액:'), TextCellValue('$totalAmount 원')
      ]);

      // 사용자에게 저장 경로 묻기 (윈도우 탐색기 창 열림)
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: '송품장 엑셀 파일 저장',
        fileName: '송품장_${receiver}.xlsx',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (outputFile != null) {
        var bytes = excel.save();
        File(outputFile)
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ 엑셀 파일이 성공적으로 저장되었습니다: $outputFile', style: const TextStyle(fontSize: 18))),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ 엑셀 저장 실패: $e', style: const TextStyle(fontSize: 18))),
      );
    }
  }

  // [기능 2] 시스템 프린터로 인쇄 (PDF 변환 후 출력)
  Future<void> _printInvoice(BuildContext context) async {
    try {
      // 한글 깨짐 방지를 위해 구글 폰트(Noto Sans KR) 로드
      final font = await PdfGoogleFonts.nanumGothicRegular();
      final boldFont = await PdfGoogleFonts.nanumGothicBold();

      final doc = pw.Document();

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(child: pw.Text('복 숭 아  송 품 장', style: pw.TextStyle(font: boldFont, fontSize: 28, letterSpacing: 2))),
                pw.SizedBox(height: 20),
                pw.Divider(thickness: 2),
                pw.Text('• 농장명: 한마음 농장', style: pw.TextStyle(font: boldFont, fontSize: 16)),
                pw.Text('• 생산자: 최재원 (010-8591-4151)', style: pw.TextStyle(font: font, fontSize: 14)),
                pw.Text('• 주소: 경산시 진량읍 가야리 220번지', style: pw.TextStyle(font: font, fontSize: 14)),
                pw.Divider(),
                pw.Text('• 수신처: $receiver', style: pw.TextStyle(font: boldFont, fontSize: 18)),
                pw.SizedBox(height: 10),
                pw.TableHelper.fromTextArray(
                  context: context,
                  cellStyle: pw.TextStyle(font: font, fontSize: 12),
                  headerStyle: pw.TextStyle(font: boldFont, fontSize: 12),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  data: <List<String>>[
                    ['품종', '과수', '수량', '금액'],
                    ...items.map((item) => [
                      item['variety'].toString(),
                      '${item['fruitCount']}과',
                      '${item['qty']} box',
                      '${item['amount']}원'
                    ]),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  color: PdfColors.grey200,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('총 수량: $totalQty 박스', style: pw.TextStyle(font: boldFont, fontSize: 14)),
                      pw.Text('총 금액: $totalAmount 원', style: pw.TextStyle(font: boldFont, fontSize: 14)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text('• 운송기사: $driverName ($truckNo)', style: pw.TextStyle(font: font, fontSize: 14)),
                pw.Text('• 연락처: $driverPhone', style: pw.TextStyle(font: font, fontSize: 14)),
              ],
            );
          },
        ),
      );

      // 시스템 프린터 대화상자 호출
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => doc.save(),
        name: '송품장_$receiver',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ 인쇄 실행 실패: $e', style: const TextStyle(fontSize: 18))),
      );
    }
  }

  // [기능 3] 서버 저장 로직 (이전과 동일)
  Future<void> _submitInvoice(BuildContext context) async {
    final url = Uri.parse('http://127.0.0.1:3000/api/invoices');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'receiver': receiver, 'items': items, 'totalQty': totalQty,
          'totalAmount': totalAmount, 'driverName': driverName,
          'truckNo': truckNo, 'driverPhone': driverPhone,
        }),
      );
      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ 서버에 성공적으로 저장되었습니다!', style: TextStyle(fontSize: 18))));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ 서버 저장 실패', style: TextStyle(fontSize: 18))));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ 서버 연결 오류: $e', style: const TextStyle(fontSize: 18))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('송품장 인쇄 미리보기', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: const Color(0xFFFFE0E9),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(child: Text('복 숭 아  송 품 장', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black))),
                      const SizedBox(height: 16),
                      const Divider(thickness: 2, color: Colors.black),
                      const Text('• 농장명: 한마음 농장', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                      const Text('• 생산자: 최재원 (010-8591-4151)', style: TextStyle(fontSize: 18, color: Colors.black)),
                      const Text('• 주소: 경산시 진량읍 가야리 220번지', style: TextStyle(fontSize: 16, color: Colors.black)),
                      const Divider(thickness: 1, color: Colors.black54),
                      Text('• 수신처: $receiver', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                      const SizedBox(height: 12),
                      Table(
                        border: TableBorder.all(color: Colors.black),
                        children: [
                          const TableRow(
                            decoration: BoxDecoration(color: Color(0xFFEEEEEE)),
                            children: [
                              Padding(padding: EdgeInsets.all(6), child: Text('품종', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black))),
                              Padding(padding: EdgeInsets.all(6), child: Text('과수', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black))),
                              Padding(padding: EdgeInsets.all(6), child: Text('수량', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black))),
                              Padding(padding: EdgeInsets.all(6), child: Text('금액', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black))),
                            ],
                          ),
                          ...items.map((item) => TableRow(
                            children: [
                              Padding(padding: const EdgeInsets.all(6), child: Text(item['variety'].toString(), style: const TextStyle(fontSize: 16, color: Colors.black))),
                              Padding(padding: const EdgeInsets.all(6), child: Text('${item['fruitCount']}과', style: const TextStyle(fontSize: 16, color: Colors.black))),
                              Padding(padding: const EdgeInsets.all(6), child: Text('${item['qty']} box', style: const TextStyle(fontSize: 16, color: Colors.black))),
                              Padding(padding: const EdgeInsets.all(6), child: Text('${item['amount']}원', style: const TextStyle(fontSize: 16, color: Colors.black))),
                            ],
                          )),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        color: const Color(0xFFEEEEEE),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('총 수량: $totalQty 박스 / 총 금액: $totalAmount 원', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('• 운송기사: $driverName ($truckNo)', style: const TextStyle(fontSize: 16, color: Colors.black)),
                      Text('• 연락처: $driverPhone', style: const TextStyle(fontSize: 16, color: Colors.black)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: () => _printInvoice(context), // 🖨️ 진짜 인쇄 기능 연결
                      style: ElevatedButton.styleFrom(backgroundColor: greenButtonColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      icon: const Icon(Icons.print, size: 24, color: Colors.white),
                      label: const Text('종이 인쇄', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: () {
                         // 💡 데스크톱 환경에서는 카톡 API 직접 연동이 모바일보다 까다롭습니다. 
                         // 현재 윈도우 버전이시므로, 생성한 엑셀 파일이나 인쇄된 PDF를 카톡 PC버전으로 드래그 앤 드롭하는 방식을 추천합니다.
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('데스크톱에서는 저장된 파일을 카카오톡 PC버전으로 전송해주세요.', style: TextStyle(fontSize: 18))));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: greenButtonColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      icon: const Icon(Icons.chat_bubble, size: 24, color: Colors.white),
                      label: const Text('카톡 전송 안내', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: () => _exportToExcel(context), // 📊 진짜 엑셀 기능 연결
                style: ElevatedButton.styleFrom(backgroundColor: greenButtonColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                icon: const Icon(Icons.table_chart, size: 26, color: Colors.white),
                label: const Text('엑셀 파일로 변환 / 저장', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: () => _submitInvoice(context),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF5722), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                icon: const Icon(Icons.cloud_upload, size: 26, color: Colors.white),
                label: const Text('서버에 데이터 저장 (공식 발행)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}