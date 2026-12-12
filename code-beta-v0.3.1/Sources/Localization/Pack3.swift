import Foundation

/// 语言包 C：العربية、हिन्दी、ไทย、Tiếng Việt、Türkçe
enum Pack3 {
    static let table: [String: [String: String]] = [
        "common.cancel": ["hi": "रद्द करें", "th": "ยกเลิก", "vi": "Hủy", "tr": "İptal"],
        "common.done": ["hi": "हो गया", "th": "เสร็จ", "vi": "Xong", "tr": "Bitti"],
        "common.save": ["hi": "सहेजें", "th": "บันทึก", "vi": "Lưu", "tr": "Kaydet"],
        "common.delete": ["hi": "हटाएँ", "th": "ลบ", "vi": "Xóa", "tr": "Sil"],
        "common.edit": ["hi": "संपादित करें", "th": "แก้ไข", "vi": "Sửa", "tr": "Düzenle"],
        "common.restore": ["hi": "पुनर्स्थापित करें", "th": "คืนค่า", "vi": "Khôi phục", "tr": "Geri yükle"],

        "settings.appearance": ["hi": "रूप", "th": "รูปลักษณ์", "vi": "Giao diện", "tr": "Görünüm"],
        "appearance.system": ["hi": "सिस्टम", "th": "ระบบ", "vi": "Hệ thống", "tr": "Sistem"],
        "appearance.light": ["hi": "हल्का", "th": "สว่าง", "vi": "Sáng", "tr": "Açık"],
        "appearance.dark": ["hi": "गहरा", "th": "มืด", "vi": "Tối", "tr": "Koyu"],

        "lang.title": ["hi": "अपनी भाषा चुनें", "th": "เลือกภาษาของคุณ", "vi": "Chọn ngôn ngữ của bạn", "tr": "Dilini seç"],
        "lang.subtitle": ["hi": "इसे बाद में सेटिंग्स में बदल सकते हैं", "th": "เปลี่ยนได้ภายหลังในการตั้งค่า", "vi": "Bạn có thể đổi sau trong Cài đặt", "tr": "Daha sonra Ayarlar'dan değiştirebilirsin"],
        "lang.continue": ["hi": "जारी रखें", "th": "ดำเนินการต่อ", "vi": "Tiếp tục", "tr": "Devam"],

        "terms.title": ["hi": "उपयोग की शर्तें", "th": "ข้อกำหนดการใช้งาน", "vi": "Điều khoản sử dụng", "tr": "Kullanım Koşulları"],
        "terms.hint": ["hi": "जारी रखने के लिए नीचे तक स्क्रॉल करें", "th": "เลื่อนลงจนสุดเพื่อดำเนินการต่อ", "vi": "Cuộn xuống cuối để tiếp tục", "tr": "Devam etmek için sona kaydır"],
        "terms.accept": ["hi": "स्वीकार करें और जारी रखें", "th": "ยอมรับและดำเนินการต่อ", "vi": "Đồng ý và tiếp tục", "tr": "Kabul et ve devam et"],
        "terms.decline": ["hi": "अस्वीकार करें", "th": "ไม่ยอมรับ", "vi": "Từ chối", "tr": "Reddet"],
        "terms.declinedTitle": ["hi": "शर्तें स्वीकार करना ज़रूरी है", "th": "ต้องยอมรับข้อกำหนดก่อนใช้งาน", "vi": "Cần đồng ý điều khoản để sử dụng", "tr": "Koşulları kabul etmen gerekiyor"],
        "terms.declinedBody": ["hi": "आप शर्तें दोबारा पढ़ सकते हैं या ऐप बंद कर सकते हैं।", "th": "คุณอ่านข้อกำหนดอีกครั้งหรือออกจากแอปได้", "vi": "Bạn có thể đọc lại điều khoản hoặc thoát ứng dụng.", "tr": "Koşulları yeniden okuyabilir veya uygulamadan çıkabilirsin."],
        "terms.readAgain": ["hi": "दोबारा पढ़ें", "th": "อ่านอีกครั้ง", "vi": "Đọc lại", "tr": "Yeniden oku"],
        "terms.quit": ["hi": "ऐप बंद करें", "th": "ออกจากแอป", "vi": "Thoát ứng dụng", "tr": "Uygulamadan çık"],

        "agents.title": ["hi": "मेरे पात्र", "th": "ตัวละครของฉัน", "vi": "Nhân vật của tôi", "tr": "Karakterlerim"],
        "agents.emptyTitle": ["hi": "अभी कोई पात्र नहीं", "th": "ยังไม่มีตัวละคร", "vi": "Chưa có nhân vật nào", "tr": "Henüz karakter yok"],
        "agents.emptyBody": ["hi": "पहला पात्र बनाने के लिए + दबाएँ", "th": "กด + เพื่อสร้างตัวละครตัวแรก", "vi": "Nhấn + để tạo nhân vật đầu tiên", "tr": "İlk karakterini oluşturmak için + simgesine dokun"],
        "agents.allHiddenTitle": ["hi": "सभी पात्र छिपे हुए हैं", "th": "ตัวละครถูกซ่อนทั้งหมด", "vi": "Tất cả nhân vật đã bị ẩn", "tr": "Tüm karakterler gizli"],
        "agents.allHiddenBody": ["hi": "उन्हें वापस लाने के लिए आँख के आइकन का उपयोग करें", "th": "ใช้ไอคอนดวงตาเพื่อคืนค่า", "vi": "Dùng biểu tượng con mắt để hiện lại", "tr": "Geri getirmek için göz simgesini kullan"],
        "agents.hiddenTitle": ["hi": "छिपे हुए पात्र", "th": "ตัวละครที่ซ่อนไว้", "vi": "Nhân vật đã ẩn", "tr": "Gizli karakterler"],
        "agents.hiddenEmpty": ["hi": "कुछ भी छिपा नहीं है", "th": "ไม่มีอะไรถูกซ่อน", "vi": "Không có gì bị ẩn", "tr": "Hiçbir şey gizli değil"],
        "agents.hiddenHelp": ["hi": "छिपे पात्र देखें", "th": "ดูตัวละครที่ซ่อนไว้", "vi": "Xem nhân vật đã ẩn", "tr": "Gizli karakterleri gör"],
        "agents.settingsHelp": ["hi": "सेटिंग्स", "th": "การตั้งค่า", "vi": "Cài đặt", "tr": "Ayarlar"],

        "edit.newTitle": ["hi": "नया पात्र", "th": "สร้างตัวละคร", "vi": "Tạo nhân vật", "tr": "Yeni karakter"],
        "edit.editTitle": ["hi": "पात्र संपादित करें", "th": "แก้ไขตัวละคร", "vi": "Sửa nhân vật", "tr": "Karakteri düzenle"],
        "edit.name": ["hi": "पात्र का नाम", "th": "ชื่อตัวละคร", "vi": "Tên nhân vật", "tr": "Karakter adı"],
        "edit.temperature": ["hi": "तापमान", "th": "อุณหภูมิ", "vi": "Nhiệt độ", "tr": "Sıcaklık"],
        "edit.immersive": ["hi": "इमर्सिव मोड", "th": "โหมดสมจริง", "vi": "Chế độ đắm chìm", "tr": "İçine çekme modu"],
        "edit.memory": ["hi": "स्मृति (हर 5 बारी पर मिलाई जाती है)", "th": "ความจำ (รวมทุก 5 รอบ)", "vi": "Ký ức (gộp mỗi 5 lượt)", "tr": "Bellek (her 5 turda birleştirilir)"],
        "edit.memoryEmpty": ["hi": "अभी स्मृति नहीं — 5 बारी के बाद बनती है", "th": "ยังไม่มีความจำ — จะสร้างหลัง 5 รอบ", "vi": "Chưa có ký ức — sẽ tạo sau 5 lượt", "tr": "Henüz bellek yok — 5 turdan sonra oluşur"],
        "edit.memorySnapshots": ["hi": "%d स्मृति स्नैपशॉट (चैट में देर तक दबाकर पीछे जाएँ)", "th": "สแนปช็อตความจำ %d รายการ (กดค้างในแชทเพื่อย้อนกลับ)", "vi": "%d ảnh chụp ký ức (nhấn giữ trong chat để quay lại)", "tr": "%d bellek anlık görüntüsü (sohbette uzun basarak geri dön)"],
        "edit.clearMemory": ["hi": "स्मृति साफ़ करें", "th": "ล้างความจำ", "vi": "Xóa ký ức", "tr": "Belleği temizle"],
        "edit.prompt": ["hi": "व्यक्तित्व", "th": "บุคลิก", "vi": "Tính cách", "tr": "Kişilik"],
        "edit.note": ["hi": "मॉडल और संग्रहण सेटिंग्स «सेटिंग्स» में हैं", "th": "การตั้งค่าโมเดลและที่จัดเก็บอยู่ใน «การตั้งค่า»", "vi": "Cài đặt mô hình và lưu trữ nằm trong «Cài đặt»", "tr": "Model ve depolama ayarları «Ayarlar» bölümünde"],

        "chat.placeholder": ["hi": "संदेश...", "th": "ข้อความ...", "vi": "Tin nhắn...", "tr": "Mesaj..."],
        "chat.clear": ["hi": "चैट साफ़ करें", "th": "ล้างแชท", "vi": "Xóa cuộc trò chuyện", "tr": "Sohbeti temizle"],
        "chat.deleteAgent": ["hi": "पात्र हटाएँ", "th": "ลบตัวละคร", "vi": "Xóa nhân vật", "tr": "Karakteri sil"],
        "chat.editPrompt": ["hi": "व्यक्तित्व संपादित करें", "th": "แก้ไขบุคลิก", "vi": "Sửa tính cách", "tr": "Kişiliği düzenle"],
        "chat.rollback": ["hi": "स्मृति यहाँ तक पीछे ले जाएँ", "th": "ย้อนความจำมาที่นี่", "vi": "Quay ký ức về đây", "tr": "Belleği buraya geri al"],
        "chat.clearTitle": ["hi": "यह चैट साफ़ करें?", "th": "ล้างแชทนี้?", "vi": "Xóa cuộc trò chuyện này?", "tr": "Bu sohbet temizlensin mi?"],
        "chat.clearBody": ["hi": "इस पात्र के सभी संदेश और स्मृति हट जाएँगे। इसे पूर्ववत नहीं किया जा सकता।", "th": "ข้อความและความจำทั้งหมดของตัวละครนี้จะถูกลบ ไม่สามารถกู้คืนได้", "vi": "Toàn bộ tin nhắn và ký ức của nhân vật này sẽ bị xóa. Không thể hoàn tác.", "tr": "Bu karakterin tüm mesajları ve belleği silinecek. Geri alınamaz."],
        "chat.deleteTitle": ["hi": "«%@» हटाएँ?", "th": "ลบ «%@»?", "vi": "Xóa «%@»?", "tr": "«%@» silinsin mi?"],
        "chat.deleteBody": ["hi": "पात्र, उसके संदेश और स्मृति हट जाएँगे। इसे पूर्ववत नहीं किया जा सकता।", "th": "ตัวละคร ข้อความ และความจำจะถูกลบ ไม่สามารถกู้คืนได้", "vi": "Nhân vật, tin nhắn và ký ức sẽ bị xóa. Không thể hoàn tác.", "tr": "Karakter, mesajları ve belleği silinecek. Geri alınamaz."],
        "chat.loading": ["hi": "संदेश लोड हो रहे हैं...", "th": "กำลังโหลดข้อความ...", "vi": "Đang tải tin nhắn...", "tr": "Mesajlar yükleniyor..."],

        "settings.title": ["hi": "सेटिंग्स", "th": "การตั้งค่า", "vi": "Cài đặt", "tr": "Ayarlar"],
        "settings.model": ["hi": "लोकल मॉडल", "th": "โมเดลในเครื่อง", "vi": "Mô hình cục bộ", "tr": "Yerel model"],
        "settings.endpoint": ["hi": "इन्फ़रेंस सर्वर", "th": "เซิร์ฟเวอร์ประมวลผล", "vi": "Máy chủ suy luận", "tr": "Çıkarım sunucusu"],
        "settings.modelDir": ["hi": "मॉडल फ़ोल्डर", "th": "โฟลเดอร์โมเดล", "vi": "Thư mục mô hình", "tr": "Model klasörü"],
        "settings.data": ["hi": "डेटा", "th": "ข้อมูล", "vi": "Dữ liệu", "tr": "Veriler"],
        "settings.path": ["hi": "संग्रहण स्थान", "th": "ตำแหน่งจัดเก็บ", "vi": "Vị trí lưu trữ", "tr": "Depolama konumu"],
        "settings.open": ["hi": "Finder में दिखाएँ", "th": "แสดงใน Finder", "vi": "Hiện trong Finder", "tr": "Finder'da göster"],
        "settings.language": ["hi": "भाषा", "th": "ภาษา", "vi": "Ngôn ngữ", "tr": "Dil"],
        "settings.terms": ["hi": "उपयोग की शर्तें दोबारा देखें", "th": "ดูข้อกำหนดการใช้งานอีกครั้ง", "vi": "Xem lại điều khoản sử dụng", "tr": "Kullanım koşullarını yeniden gör"],

        "error.reply": ["hi": "लोकल उत्तर विफल: ", "th": "ตอบกลับในเครื่องล้มเหลว: ", "vi": "Trả lời cục bộ thất bại: ", "tr": "Yerel yanıt başarısız: "],
        "error.connect": ["hi": "लोकल मॉडल से कनेक्ट नहीं हो पा रहा। मॉडल फ़ोल्डर और वातावरण जाँचें।", "th": "เชื่อมต่อโมเดลในเครื่องไม่ได้ ตรวจสอบโฟลเดอร์โมเดลและสภาพแวดล้อม", "vi": "Không kết nối được mô hình cục bộ. Kiểm tra thư mục mô hình và môi trường.", "tr": "Yerel modele bağlanılamıyor. Model klasörünü ve ortamı kontrol et."]
    ]
}
