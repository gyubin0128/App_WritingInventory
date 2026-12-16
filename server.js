const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

const app = express();

// 미들웨어 설정 (CORS 허용 및 JSON 파싱)
app.use(cors());
app.use(express.json());

// 1. MongoDB 데이터베이스 연결 (로컬 DB 기준, 실제 배포 시 URI 변경 필요)
mongoose.connect('mongodb://127.0.0.1:27017/sarojava', {
    useNewUrlParser: true,
    useUnifiedTopology: true,
}).then(() => console.log('✅ MongoDB 연결 성공'))
  .catch(err => console.error('❌ MongoDB 연결 실패:', err));

// 2. 데이터 모델 (Schema) 정의
// 품목 스키마
const itemSchema = new mongoose.Schema({
    variety: { type: String, required: true }, // 품종
    fruitCount: { type: Number, required: true }, // 과수
    qty: { type: Number, required: true }, // 수량(박스)
    price: { type: Number, required: true }, // 단가
    amount: { type: Number, required: true } // 합계 금액
});

// 송품장 스키마
const invoiceSchema = new mongoose.Schema({
    receiver: { type: String, required: true }, // 수신처
    items: [itemSchema], // 품목 리스트
    totalQty: { type: Number, required: true }, // 총 수량
    totalAmount: { type: Number, required: true }, // 총 금액
    driverName: String, // 기사 성명
    truckNo: String, // 차량 번호
    driverPhone: String, // 기사 연락처
    createdAt: { type: Date, default: Date.now } // 작성일
});

const Invoice = mongoose.model('Invoice', invoiceSchema);

// 3. API 라우트
// [POST] 새 송품장 저장 (미리보기 화면에서 '발행' 버튼 누를 때 호출)
app.post('/api/invoices', async (req, res) => {
    try {
        const newInvoice = new Invoice(req.body);
        const savedInvoice = await newInvoice.save();
        res.status(201).json({ success: true, data: savedInvoice });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// [GET] 최근 송품장 목록 불러오기 (홈 화면에서 호출)
app.get('/api/invoices', async (req, res) => {
    try {
        // 최신순으로 정렬하여 최대 20개까지만 가져옴
        const invoices = await Invoice.find().sort({ createdAt: -1 }).limit(20);
        res.status(200).json({ success: true, data: invoices });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// 4. 서버 실행
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`🚀 사로자바 백엔드 서버가 포트 ${PORT}에서 실행 중입니다.`);
});