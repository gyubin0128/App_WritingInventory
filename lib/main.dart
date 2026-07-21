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
          seedColor: const Color(0xFFFF5722), // 따뜻한 복숭아 주황색
          primary: const Color(0xFFE64A19),
          surface: const Color(0xFFF8F9FA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F5F7),
        // 어르신을 위한 선명하고 큰 기본 폰트 설정
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
          titleMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
          bodyLarge: TextStyle(fontSize: 20, color: Colors.black87),
          bodyMedium: TextStyle(fontSize: 18, color: Colors.black87),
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
        title: const Text('사로자바 복숭아 송품장', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFFE64A19),
        centerTitle: true,
        toolbarHeight: 70,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 최상단 [ + 새 송품장 만들기 ] 초대형 버튼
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
                  backgroundColor: const Color(0xFFE64A19),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                ),
                icon: const Icon(Icons.add_circle, size: 36),
                label: const Text('새 송품장 만들기', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
            
            // 최근 작성 목록 헤더
            Row(
              children: const [
                Icon(Icons.history, size: 28, color: Colors.black54),
                SizedBox(width: 8),
                Text('최근 작성한 송품장', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),

            // 출하 내역 리스트
            Expanded(
              child: ListView(
                children: const [
                  InvoiceHistoryCard(date: '2026년 6월 7일', receiver: '채과원', totalQty: 187, totalAmount: '2,294,000'),
                  InvoiceHistoryCard(date: '2026년 6월 5일', receiver: '채과원', totalQty: 152, totalAmount: '1,850,000'),
                  InvoiceHistoryCard(date: '2026년 6월 2일', receiver: '서울청과', totalQty: 210, totalAmount: '2,600,000'),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        title: Text('$date  |  $receiver 귀중', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('총 $totalQty 박스 / $totalAmount 원', style: const TextStyle(fontSize: 18, color: Color(0xFFE64A19), fontWeight: FontWeight.w600)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 24, color: Colors.grey),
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
  String selectedReceiver = '채과원 귀중';
  final List<Map<String, dynamic>> items = [];

  // 입력 필드 컨트롤러
  String selectedVariety = '황귀비';
  final TextEditingController fruitCountCtrl = TextEditingController(text: '4');
  final TextEditingController qtyCtrl = TextEditingController(text: '40');
  final TextEditingController priceCtrl = TextEditingController(text: '13000');

  // 기사 정보
  final TextEditingController driverNameCtrl = TextEditingController(text: '김병호');
  final TextEditingController truckNoCtrl = TextEditingController(text: '경기86아3020');
  final TextEditingController driverPhoneCtrl = TextEditingController(text: '010-2170-2613');

  void _addItem() {
    final int qty = int.tryParse(qtyCtrl.text) ?? 0;
    final int price = int.tryParse(priceCtrl.text) ?? 0;
    final int fruitCount = int.tryParse(fruitCountCtrl.text) ?? 0;

    if (qty > 0 && price > 0) {
      setState(() {
        items.add({
          'variety': selectedVariety,
          'fruitCount': fruitCount,
          'qty': qty,
          'price': price,
          'amount': qty * price, // 자동 계산
        });
      });
      // 입력 초기화
      qtyCtrl.clear();
      priceCtrl.clear();
    }
  }

  int get totalQty => items.fold(0, (sum, item) => sum + (item['qty'] as int));
  int get totalAmount => items.fold(0, (sum, item) => sum + (item['amount'] as int));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('송품장 작성', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFFE64A19),
        iconTheme: const IconThemeData(color: Colors.white, size: 28),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 수신처 및 날짜 설정
            _buildSectionTitle('1. 받는 분 (수신처)'),
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Text('수신처: ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedReceiver,
                            isExpanded: true,
                            style: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
                            items: ['채과원 귀중', '서울청과 귀중', '농협공판장 귀중']
                                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: (val) => setState(() => selectedReceiver = val!),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 2. 품목 간편 입력 영역
            _buildSectionTitle('2. 복숭아 품목 입력'),
            Card(
              elevation: 2,
              color: const Color(0xFFFFF3E0), // 연한 주황 배경으로 강조
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('품종 선택:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['황귀비', '마도까', '키라라'].map((v) {
                        final isSelected = selectedVariety == v;
                        return ChoiceChip(
                          label: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: Text(v, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.black)),
                          ),
                          selected: isSelected,
                          selectedColor: const Color(0xFFE64A19),
                          onSelected: (selected) {
                            if (selected) setState(() => selectedVariety = v);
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
                          backgroundColor: Colors.green[700],
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add, size: 28),
                        label: const Text('목록에 추가하기', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 3. 추가된 품목 목록 및 자동 계산 총계
            _buildSectionTitle('3. 작성 내역 (자동 계산)'),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
              child: Column(
                children: [
                  ...items.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var item = entry.value;
                    return ListTile(
                      title: Text('${item['variety']} (${item['fruitCount']}과) - ${item['qty']}박스', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      subtitle: Text('단가: ${item['price']}원 → 합계: ${item['amount']}원', style: const TextStyle(fontSize: 16)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.red, size: 30),
                        onPressed: () => setState(() => items.removeAt(idx)),
                      ),
                    );
                  }),
                  const Divider(height: 1, thickness: 2),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('총 $totalQty 박스', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
                        Text('합계: $totalAmount 원', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red)),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. 운송 기사 정보
            _buildSectionTitle('4. 운송 기사 정보'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(controller: driverNameCtrl, decoration: const InputDecoration(labelText: '기사 성명', labelStyle: TextStyle(fontSize: 18)), style: const TextStyle(fontSize: 20)),
                    TextField(controller: truckNoCtrl, decoration: const InputDecoration(labelText: '차량 번호', labelStyle: TextStyle(fontSize: 18)), style: const TextStyle(fontSize: 20)),
                    TextField(controller: driverPhoneCtrl, decoration: const InputDecoration(labelText: '전화번호', labelStyle: TextStyle(fontSize: 18)), style: const TextStyle(fontSize: 20)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // 미리보기 및 발행 버튼
            SizedBox(
              width: double.infinity,
              height: 70,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InvoicePreviewScreen(
                        receiver: selectedReceiver,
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
                  backgroundColor: const Color(0xFFE64A19),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('미리보기 및 출하 발행', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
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
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFE64A19))),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String suffix, {required int flex}) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        ),
      ),
    );
  }
}

// ==========================================
// 3. 송품장 종이 양식 미리보기 및 전송 화면
// ==========================================
class InvoicePreviewScreen extends StatelessWidget {
  final String receiver;
  final List<Map<String, dynamic>> items;
  final int totalQty;
  final int totalAmount;
  final String driverName;
  final String truckNo;
  final String driverPhone;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('송품장 인쇄 미리보기', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFFE64A19),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 실제 종이 송품장 형태의 미리보기 용지
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text('복 숭 아  송 품 장', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      ),
                      const SizedBox(height: 16),
                      const Divider(thickness: 2, color: Colors.black),
                      
                      // 발신인 고정 데이터
                      const Text('• 농장명: 한마음 농장', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Text('• 생산자: 최재원 (010-8591-4151)', style: TextStyle(fontSize: 18)),
                      const Text('• 주소: 경산시 진량읍 가야리 220번지', style: TextStyle(fontSize: 16, color: Colors.black87)),
                      const Divider(thickness: 1, color: Colors.black54),
                      
                      Text('• 수신처: $receiver', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[900])),
                      const SizedBox(height: 12),

                      // 품목 상세 내역 표
                      Table(
                        border: TableBorder.all(color: Colors.black54),
                        children: [
                          const TableRow(
                            decoration: BoxDecoration(color: Color(0xFFEEEEEE)),
                            children: [
                              Padding(padding: EdgeInsets.all(6), child: Text('품종', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              Padding(padding: EdgeInsets.all(6), child: Text('과수', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              Padding(padding: EdgeInsets.all(6), child: Text('수량', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                              Padding(padding: EdgeInsets.all(6), child: Text('금액', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                            ],
                          ),
                          ...items.map((item) => TableRow(
                            children: [
                              Padding(padding: const EdgeInsets.all(6), child: Text(item['variety'].toString(), style: const TextStyle(fontSize: 16))),
                              Padding(padding: const EdgeInsets.all(6), child: Text('${item['fruitCount']}과', style: const TextStyle(fontSize: 16))),
                              Padding(padding: const EdgeInsets.all(6), child: Text('${item['qty']} box', style: const TextStyle(fontSize: 16))),
                              Padding(padding: const EdgeInsets.all(6), child: Text('${item['amount']}원', style: const TextStyle(fontSize: 16))),
                            ],
                          )),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 합계 표기
                      Container(
                        padding: const EdgeInsets.all(12),
                        color: const Color(0xFFFFF8E1),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('총 수량: $totalQty 박스', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('총 금액: $totalAmount 원', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 기사 정보
                      Text('• 운송기사: $driverName ($truckNo)', style: const TextStyle(fontSize: 16)),
                      Text('• 연락처: $driverPhone', style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 최종 원터치 출력 및 카카오톡 전송 버튼
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 65,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('무선 프린터로 인쇄 명령을 전송했습니다.', style: TextStyle(fontSize: 18))),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE64A19),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.print, size: 28),
                      label: const Text('종이 인쇄', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 65,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('카카오톡으로 송품장을 전송했습니다.', style: TextStyle(fontSize: 18))),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFEE500),
                        foregroundColor: Colors.black87,
                      ),
                      icon: const Icon(Icons.chat_bubble, size: 28),
                      label: const Text('카톡 전송', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}