# Chuỗi Spa Chăm sóc (Non-invasive) — Nền tảng vận hành App-first + AI — Specification

**Version:** 3.9
**Ngày:** 2026-11-13
**Status:** 🟡 Chờ khách confirm

> **Nguồn tham chiếu:** `30shine-research.md`, `30shine-architecture.md`, `zema-analysis.md`, `thi-truong-tham-my-tphcm-2020-2026.md` (cùng thư mục).
> Tinh thần thiết kế: học "operations-as-software" của 30Shine, điều chỉnh cho đặc thù spa nữ/chăm sóc (dịch vụ dài, đa nguồn lực) theo `zema-analysis.md`.

---

## 1. Tổng quan

### 1.1. Mục đích
Xây dựng **nền tảng SaaS** vận hành cho **chuỗi spa chăm sóc không xâm lấn (non-invasive) vừa và nhỏ**, trong đó **công nghệ (mobile app + AI + hệ thống) đảm nhận toàn bộ tầng vận hành — quản trị**, và **con người tập trung vào nghiệp vụ cốt lõi** (telesale/tư vấn, KTV thực hiện dịch vụ, lễ tân tiếp đón) — **giảm thiểu tối đa nhân sự gián tiếp** (kế toán, điều phối, kiểm kho thủ công) nhờ tự động hóa.

**Mô hình SaaS:** mỗi chuỗi spa = 1 tenant, dùng chung 1 codebase/deployment, dữ liệu cô lập. Spa đăng ký → nhận ngay nền tảng sẵn sàng, không cần cài đặt/triển khai riêng. Áp dụng mô hình schema-per-tenant, subdomain routing, gói dịch vụ + entitlement.

**Triết lý mobile-first:** ở chi nhánh, **giảm thiểu tối đa sử dụng máy desktop** — nhân viên (KTV, lễ tân, tư vấn viên, telesale) **dùng điện thoại là hoạt động được**. PC chi nhánh chỉ đóng vai node đồng bộ offline + hub in ấn (chạy ngầm, ít tương tác). Ở văn phòng HQ thì dùng desktop (web admin) hoặc app đều được.

Mục tiêu không phải "làm app đặt lịch cho đẹp", mà là số hóa đúng 3 chỗ ngành spa Việt đang bỏ ngỏ (theo research): **lập lịch đa dịch vụ/đa nguồn lực · số hóa know-how của thợ · quản trị thu nhập thợ + giữ khách bằng dữ liệu**.

### 1.2. Đối tượng người dùng
- **Primary:** Khách nữ đi spa chăm sóc (massage, chăm sóc da, gội dưỡng...), tần suất 1–2 lần/tháng, quen dùng smartphone.
- **Secondary:** Nhân sự vận hành chuỗi (KTV, lễ tân, quản lý chi nhánh, telesale/tư vấn, admin/sếp HQ).

### 1.3. Mục tiêu kinh doanh
- Vận hành chuỗi **không phụ thuộc "thợ ruột"** — khách thuộc về hệ thống, không thuộc về cá nhân thợ.
- **Lấp đầy công suất** (phòng/giường/thợ là tài sản cố định) và **tăng tỉ lệ khách quay lại** (benchmark ngành ~50%, mục tiêu hướng tới mức cao hơn nhờ dữ liệu + chăm sóc chu kỳ).
- Chuẩn hóa trải nghiệm đồng nhất để **nhân bản nhanh mà không rớt chất lượng** khi mở thêm chi nhánh.
- Thu gọn chi phí nhân sự gián tiếp: tự động hóa tối đa các khâu quản trị (điều phối, kiểm kho, đối soát, nhắc lịch, phân tích), con người tập trung vào nghiệp vụ trực tiếp (phục vụ khách, tư vấn, bán hàng).

> **Lưu ý thẳng thắn (từ research):** công nghệ **không tự cứu biên lợi nhuận** — chi phí lõi (lương KTV + mặt bằng) vẫn còn. Giá trị của nền tảng là **scale + giữ khách + chuẩn hóa**, không phải "cắt người để lời".

### 1.4. Phạm vi

**In-scope (Phase 1 — xem mục 8):**
- **1 app duy nhất cho nhân viên** (phân quyền theo role): KTV, lễ tân, tư vấn viên, telesale, QL — tất cả dùng chung 1 app trên điện thoại, mỗi role thấy màn hình/chức năng khác nhau.
- App khách riêng (đặt lịch, hồ sơ, gói liệu trình, ví trả trước, nhắc lịch).
- Web admin (HQ + chi nhánh) cho báo cáo & cấu hình — truy cập từ browser, phân quyền theo role + chi nhánh.
- Smart Booking đa dịch vụ/đa nguồn lực · Customer-360 + Beauty Profile · HRM/hoa hồng · POS · Tồn kho cơ bản.
- Tích hợp **hóa đơn điện tử** + **API đẩy dữ liệu sang phần mềm kế toán bên thứ 3**.
- **Mô hình SaaS multi-tenant** (F34–F39): cô lập dữ liệu, tenant provisioning, gói dịch vụ + entitlement, platform admin, subdomain routing.

**Out-of-scope (KHÔNG làm — hoặc để sau):**
- ❌ **Phần mềm kế toán** (dùng phần mềm bên thứ 3, chỉ nối API).
- ❌ Mọi **dịch vụ xâm lấn / y khoa** (tiêm, laser y khoa, phẫu thuật) — ngoài phân khúc, vướng Luật KCB 2023.
- ❌ Phần mềm desktop cài trên Windows (chỉ app mobile + web).
- ⏭️ AI vision nâng cao (tư vấn kiểu/màu bằng ảnh), recommendation nâng cao, demand forecast sâu — **xếp Phase 3**, không làm trước.
- ⏭️ Nhượng quyền, đa quốc gia, retail/e-commerce — sau.

---

## 2. Yêu cầu chức năng

### 2.1. User roles

> **Nguyên tắc:** tất cả bộ phận làm việc trên **1 nền tảng duy nhất**, phân quyền theo role. Không dùng thêm phần mềm nào khác (ngoại trừ kế toán — tích hợp qua API).

| Role | Bộ phận | Quyền hạn | Thiết bị | Ghi chú |
|------|---------|-----------|----------|---------|
| Guest | — | Xem dịch vụ, bảng giá, đặt lịch thử | App/Web | Chưa đăng ký |
| **Khách** | — | Đặt lịch (cross-branch), xem hồ sơ/ảnh, gói liệu trình, ví, đánh giá | App điện thoại | Người dùng chính |
| **Marketing** | Marketing | Tạo/quản lý campaign, voucher/khuyến mãi, referral, broadcast, phân khúc khách, tracking ROI | Web admin | **Active từ Phase 2** — Phase 1 provisioning role nhưng chưa có feature marketing (F25/F29/F30 đều Phase 2) |
| **Telesale** | Telesale | Pipeline lead, gọi/nhắn, log cuộc gọi, follow-up, chuyển lead→booking | App / Web | Tách khỏi tư vấn viên |
| **Tư vấn viên** | Tư vấn | Xem Beauty Profile, AI soi da, đề xuất liệu trình/gói, chốt order trực tiếp | App / Tablet | Tách khỏi telesale — tư vấn trực tiếp tại CN |
| **Lễ tân** | Lễ tân | Check-in, walk-in booking, xếp hàng, POS/thu tiền, bán gói, đóng ca/đối soát, chuyển khách cho tư vấn viên | **Điện thoại** (mặc định) + Tablet POS (trải nghiệm tối ưu nhưng không bắt buộc) | POS có responsive phone mode |
| **KTV / Thợ** | Nghiệp vụ | Xem lịch & khách, chụp ảnh trước/sau, ghi chú, ghi vật tư tiêu hao, checklist quy trình. **Phase 1:** thống kê ngày (số khách, DV đã làm). **Phase 2:** KPI + hoa hồng realtime (F12) | App điện thoại | Tuyến nghiệp vụ |
| **Quản lý chi nhánh** | Vận hành | Xếp ca/roster, duyệt nghỉ phép, phân bổ nhân sự, báo cáo ngày, đối soát quỹ, duyệt hoàn/hủy | PC (web admin CN) + tablet | |
| **Admin / Sếp (HQ)** | HQ | Báo cáo toàn chuỗi, cấu hình hệ thống, master data, phân quyền, cấu hình KPI/hoa hồng/bậc thưởng | Web admin tập trung | Số lượng hạn chế, phân quyền chặt |
| **Platform Admin** | SaaS (super-admin) | Quản lý tenant, gói dịch vụ, subscription, billing, impersonate tenant | Web platform admin (`admin.spabase.vn`) | **KHÔNG** phải role của tenant — đây là người vận hành SaaS |

> **Phân quyền động (RBAC):** vai trò trên là **preset mặc định**, tạo sẵn khi khởi tạo tenant. Admin tenant có thể **tự tạo vai trò mới** và phân quyền linh hoạt (chọn chức năng + phạm vi dữ liệu) vì mỗi chuỗi spa có tổ chức nội bộ khác nhau. Gate bằng **permission key** (`booking.view`, `pos.manage`, `hrm.config`...), không bao giờ bằng role name string.
>
> **Hai lớp phân quyền song song** (SaaS): **(1) Entitlement** — gói dịch vụ của tenant cho phép tính năng nào (trả 402 nếu gói không có); **(2) RBAC** — user trong tenant có quyền thực hiện hành động nào (trả 403 nếu thiếu permission).
>
> **Data scope:** mỗi role mang 1 phạm vi dữ liệu: `all` (toàn tenant) · `branch` (chỉ chi nhánh mình) · `own` (chỉ dữ liệu do mình tạo). Đảm bảo KTV chỉ thấy khách mình phục vụ, QL chi nhánh thấy dữ liệu chi nhánh, Admin/Sếp thấy toàn bộ.
>
> **Mobile-first:** ở chi nhánh, **tất cả role đều dùng app điện thoại** là chính. PC chi nhánh chỉ là node đồng bộ + hub in ấn (chạy nền, nhân viên không cần tương tác trực tiếp). Ở HQ, Admin/Sếp dùng web admin trên desktop hoặc app đều được.

### 2.2. Danh sách tính năng (MoSCoW)

| # | Feature | Priority | Phase |
|---|---------|----------|-------|
| F1 | Đăng ký/đăng nhập khách (SĐT/OTP) | M | 1 |
| F2 | Smart Booking đa dịch vụ / đa nguồn lực | M | 1 |
| F3 | Check-in & hàng đợi realtime tại chi nhánh | M | 1 |
| F4 | POS & thanh toán (tablet) + hóa đơn điện tử | M | 1 |
| F5 | Customer-360 + Beauty Profile + ảnh trước/sau + mã KH + lịch tái khám + custom fields demographics | M | 1 |
| F6 | App KTV: lịch, khách, chụp ảnh, ghi chú, vật tư tiêu hao, checklist quy trình | M | 1 |
| F7 | Phân công thợ ↔ khách theo kỹ năng (mapping) | M | 1 |
| F8 | Web admin tập trung: báo cáo + cấu hình (HQ) | M | 1 |
| F9 | Offline-first cho POS/check-in + đồng bộ | M | 1 |
| F10 | API đẩy dữ liệu sang phần mềm kế toán bên thứ 3. **⚠️ Blocked:** chưa chốt provider kế toán + e-invoice (open question). Phase 1 chuẩn bị data export layer generic; tích hợp cụ thể khi có provider | S | 1 |
| F11 | Gói liệu trình nhiều buổi (prepaid/membership): catalog gói, bán gói, trừ buổi, tracking tiến độ, hủy/hoàn — **Phase 1**. Ví trả trước (nạp tiền, thanh toán bằng ví) — **Phase 2** | M | **1** *(ví: 2)* |
| F12 | HRM: KPI toàn bộ phận (KTV + telesale + tư vấn) + hoa hồng/lương realtime + bậc thưởng | M | 2 |
| F13 | Nhắc lịch & chống no-show (push/Zalo/SMS) | S | 2 |
| F14 | Quản lý tồn kho + nhập hàng + cảnh báo hết hàng (vật tư & SP bán) | M | 1 |
| F15 | Kiểm soát vệ sinh/dụng cụ (QR truy xuất) | S | 2 |
| F16 | CRM giữ khách: phân khúc khách hàng (module cha của F30/F48/F49) | S | 2 |
| ~~F17~~ | ~~Telesale/Tư vấn~~ → **tách thành F31 + F32** | — | — |
| F18 | Dashboard BI đa chi nhánh (quay lại, LTV, năng suất) | S | 3 |
| F19 | Demand forecast (dự báo khách theo mùa/giờ → xếp thợ) | C | 3 |
| F20 | AI recommendation (gợi ý dịch vụ/kiểu) + vision nâng cao | C | 3 |
| F21 | Bán mỹ phẩm / sản phẩm chăm sóc cho khách (retail) | M | 1 |
| F22 | Quản lý ca/xếp lịch nhân sự (shift roster) | M | 1 |
| F23 | Đóng ca / đối soát tiền cuối ngày | M | 1 |
| F24 | Hoàn / hủy / refund workflow | M | 1 |
| F25 | Khuyến mãi / voucher / gift card (Marketing tạo, lễ tân/tư vấn áp dụng) | S | 2 |
| F26 | Waiting list khi hết slot | S | 2 |
| F27 | Referral / giới thiệu khách (Marketing thiết kế, hệ thống tự track) | S | 2 |
| F28 | Walk-in booking (tạo lịch tại chỗ cho khách vãng lai) | M | 1 |
| F29 | Quản lý campaign + tracking ROI | S | 2 |
| F30 | Broadcast tin nhắn theo phân khúc (push/Zalo/SMS) | S | 2 |
| F31 | Pipeline lead + log cuộc gọi + auto-assign + follow-up (Telesale) | S | 2 |
| F32 | Module tư vấn: xem hồ sơ, AI soi da, đề xuất gói, chốt order (Tư vấn viên) | S | 2 |
| F33 | KPI telesale + tư vấn viên (tách khỏi KPI KTV) | S | 2 |
| | **--- SaaS Platform (multi-tenant) ---** | | |
| F34 | Quản lý tenant (platform admin) | M | SaaS |
| F35 | Cấp phát tenant + tạo tenant admin (provisioning) | M | SaaS |
| F36 | Gói dịch vụ & entitlement (feature-gating theo gói) | M | SaaS |
| F37 | Subscription & thanh toán gói (SaaS billing) | M | SaaS |
| F38 | Cô lập dữ liệu & bảo mật tenant (schema-per-tenant) | M | SaaS |
| F39 | Định tuyến subdomain + onboarding tenant | M | SaaS |
| F40 | Custom fields (trường tùy chỉnh trên entity, on/off từng field). **Phase 1:** engine cơ bản (CRUD field, lưu giá trị, hiển thị trên form) cho F5 demographics + F2 booking fields. **SaaS:** preset management, clone khi provisioning | M | **1+SaaS** |
| F41 | Custom workflow / trạng thái booking tùy chỉnh | S | SaaS |
| F42 | Custom checklist quy trình theo dịch vụ | M | SaaS |
| F43 | Custom form (tư vấn / intake / feedback) | S | 2 |
| F44 | Notification center (push nội bộ cho nhân viên) | M | 1 |
| F45 | Quản lý danh mục dịch vụ + bảng giá (master data) | M | 1 |
| F46 | Mở ca đầu ngày (kiểm két, kích hoạt POS) | M | 1 |
| F47 | Quản lý sản phẩm: **vật tư tiêu hao** (supplies) + **sản phẩm bán lẻ** (products) — 2 entity riêng, tồn kho riêng, định mức | M | 1 |
| F48 | Automation flow (trigger → điều kiện → hành động, chăm sóc khách tự động) | S | 2 |
| F49 | Loyalty: tích điểm + cấp bậc + đổi quà | S | 2 |
| F50 | Operations Board: Bảng giám sát hành trình khách — **web desktop: gộp vào trang Booking (pipeline view)**; mobile: app QL + Lễ tân (list + filter chips). Nghiệp vụ chi tiết tại Customer Detail (F5) | M | 1 |
| F51 | Hạn mức booking tự động: capacity/giờ/nhóm DV/chi nhánh — auto-calculate từ roster (F22) + skill mapping (F7). UI chọn giờ dạng "suất" cinema-style (date strip + time grid color-coded) | M | 1 |

### 2.3. Chi tiết tính năng cốt lõi

#### F2 — Smart Booking đa dịch vụ / đa nguồn lực *(trái tim hệ thống)*

> Khác 30Shine (combo 30 phút slot cứng). Spa chăm sóc: dịch vụ **dài & biến thiên**, 1 khách dùng **nhiều dịch vụ nối tiếp**, cần xếp **thợ + phòng/giường + thiết bị** không trống/không chồng.

**User story:**
> Là **khách**, tôi muốn **đặt một chuỗi dịch vụ (vd gội dưỡng → chăm sóc da → massage) trong một lượt**, để **hệ thống tự xếp giờ nối tiếp nhau, không phải chờ giữa các bước**.

**Acceptance criteria:**
- [ ] Khách chọn 1 hoặc nhiều dịch vụ → hệ thống ước lượng **tổng thời lượng** theo loại dịch vụ + lịch sử khách.
- [ ] Hệ thống xếp **thời lượng động** (không slot cố định), phân bổ đồng thời thợ + phòng + thiết bị dùng chung.
- [ ] Không cho **double-booking** cùng nguồn lực (xử lý đồng thời).
- [ ] **Phone-first customer search:** nhập SĐT → realtime search khách cũ (hiện mã KH + tên + tier) hoặc tự hiện form tạo hồ sơ mới khi nhập đủ 10 số không match. Mã khách hàng (KH-XXXX) luôn hiển thị đi kèm.
- [ ] Hiển thị khung giờ trống thực tế theo chi nhánh dạng **cinema-style** (F51): date strip 7 ngày + prev/next (28 ngày tổng) + time grid 10 slot/giờ chia Sáng/Chiều, **color-coded** solid-bg theo capacity (xanh/vàng/xám); ưu tiên san tải giờ cao điểm → thấp điểm.
- [ ] Đặt được qua app/web/fanpage; giữ slot tạm thời trong lúc khách thao tác.
- [ ] **Cross-branch booking:** khách chọn bất kỳ chi nhánh nào khi đặt lịch; Beauty Profile (F5) tự đồng bộ sang chi nhánh được chọn.
- [ ] **Giá theo chi nhánh:** mỗi chi nhánh có bảng giá riêng; khi khách chuyển chi nhánh, hiển thị giá đúng nơi đến.
- [ ] **KTV ưa thích:** khách có thể chọn KTV mong muốn khi đặt lịch. Hệ thống auto-suggest KTV quen (từ Beauty Profile F5) nếu KTV đó có ca. Nếu KTV ưa thích không trống → gợi ý khung giờ khác hoặc KTV thay thế cùng kỹ năng.
- [ ] **Nguồn booking (booking source) — hybrid model:** mỗi booking ghi nhận **nguồn khách đến từ đâu** để phân tích marketing/vận hành.
  - Hệ thống cung cấp **danh sách nguồn mặc định** (preset): Online (app/web), Walk-in (tự đến), Facebook, Zalo, Instagram, Hotline, Referral (giới thiệu), Telesale, Đối tác.
  - Admin tenant có thể **thêm nguồn riêng** (custom source) phù hợp với kênh marketing của spa mình.
  - Nguồn mặc định có thể **on/off** — spa không dùng kênh nào thì tắt.
  - Khi tạo booking (app khách / lễ tân walk-in / telesale), hệ thống **tự gán source** phù hợp (vd: app khách → "Online", lễ tân tạo tại quầy → "Walk-in", telesale chốt → "Telesale"); nhân viên có thể chỉnh lại.
  - Booking từ campaign (F29) tự gắn thêm **campaign_id** → trace ngược nguồn chính xác.
  - Báo cáo: tổng hợp booking/doanh thu **theo nguồn** → đo hiệu quả kênh (F8/F18).
- [ ] **Custom fields trên booking (F40):** ngoài nguồn, tenant có thể thêm **trường tùy chỉnh** bất kỳ lên booking (ví dụ: kênh quảng cáo cụ thể, mã campaign, lý do đến, ghi chú nội bộ) — cấu hình trong F40.

**Edge cases:** khách tới trễ/đổi dịch vụ tại quầy → lễ tân chỉnh lịch trên tablet, hệ thống xếp lại nguồn lực; mất mạng → vẫn check-in được (F9); khách đặt cross-branch → hệ thống kiểm tra nguồn lực chi nhánh đích, không phải chi nhánh quen; khách chọn KTV ưa thích nhưng KTV nghỉ → hệ thống thông báo rõ ràng + gợi ý thay thế.

#### F5 — Customer-360 + Beauty Profile

**User story:**
> Là **khách**, tôi muốn **hồ sơ lưu tình trạng da/tóc, dị ứng, ảnh trước/sau và công thức từng dùng**, để **lần sau được phục vụ đúng, không phải kể lại từ đầu dù đổi thợ hay chi nhánh**.

**Acceptance criteria:**
- [ ] **Mã khách hàng** (KH-XXXX) auto-generated khi tạo khách, hiển thị ở danh sách + chi tiết + hóa đơn.
- [ ] Hồ sơ: lịch sử dịch vụ, sở thích, tình trạng da/tóc, dị ứng, liệu trình đang theo.
- [ ] **Ảnh trước/sau** mỗi lần (chụp bằng app KTV) + công thức (loại sản phẩm, thông số) → tái lập chính xác.
- [ ] **Consent chụp ảnh:** flow riêng — khách ký đồng ý điện tử trước lần chụp đầu tiên; có thể rút consent bất kỳ lúc nào → hệ thống ngừng hiển thị ảnh cũ cho nhân viên.
- [ ] **KTV ưa thích:** lưu 1–3 KTV quen cho khách → hiển thị khi đặt lịch (F2), nhân viên xem khi phục vụ. Khách hoặc nhân viên đều có thể cập nhật.
- [ ] Dữ liệu dùng chung **toàn chuỗi** (đổi chi nhánh vẫn thấy).
- [ ] **Unified timeline** xem theo ngày đến: booking → check-in → dịch vụ → sản phẩm → tư vấn → hóa đơn → mua hàng → đánh giá → lịch tái khám. Phân trang 3 lần đến/lượt, click "Xem thêm" để load tiếp.
- [ ] **Lịch tái khám:** nhân viên chi nhánh đặt lịch tái khám cho khách sau mỗi buổi dịch vụ. Hiển thị trong timeline. Có nhắc hẹn Zalo/SMS.
- [ ] **Custom fields demographics** (F40): tenant cấu hình trường bổ sung (nhân khẩu, marketing, liên hệ) cho từng khách. Mỗi box thông tin có sheet chỉnh sửa riêng.
- [ ] Nhắc **chu kỳ** (vd liệu trình theo buổi, dặm dưỡng theo tuần).
- [ ] **Rating/feedback sau dịch vụ** *(nằm trong F5, không có feature riêng):*
  - Sau khi lượt đến hoàn thành → push notification nhắc khách đánh giá (app khách).
  - Khách chấm điểm (1–5 sao) + nhận xét text (tùy chọn) cho từng KTV phục vụ.
  - Đánh giá **gắn tên khách** (không ẩn danh) — KTV nhìn thấy trên app.
  - Hiển thị trong: Customer Detail timeline, App KTV (thống kê rating), web admin báo cáo.
  - Phase 2: rating ảnh hưởng trực tiếp thu nhập thợ qua F12 (HRM) — Phase 1 chỉ hiển thị, chưa tính hoa hồng.
- [ ] **Tab persistence:** URL query param `?tab=` giữ tab đang xem khi F5/refresh.

**Active Visit — Lượt đến đang diễn ra (v3.0):**

> Khi khách đang có lượt đến trong pipeline hôm nay (từ Operations Board F50), Customer Detail hiển thị **banner/section "Lượt đến đang diễn ra"** nổi bật ở đầu trang. Đây là **trung tâm thao tác nghiệp vụ** cho lượt đến đó — thay vì thao tác trên board.

- [ ] **Active Visit banner:** hiển thị ngay dưới page header khi khách đang trong pipeline. Gồm: trạng thái hiện tại (badge màu), timeline hành trình (các bước đã qua + bước hiện tại), thời gian (giờ hẹn, check-in, bắt đầu DV...).
- [ ] **URL deep-link:** `/customers/:id?visit=:visitId` — link từ Operations Board dẫn thẳng đến lượt đến đang diễn ra.
- [ ] **Form tư vấn (bước 3):** khi trạng thái = "Tư vấn", hiển thị form trong Active Visit section:
  - Nội dung tư vấn: nhập text hoặc ghi âm audio (audio lưu file, transcribe sau nếu cần).
  - Chọn dịch vụ: từ danh mục dịch vụ (F45), thêm/bớt, hiển thị **giá từng dịch vụ + tổng tiền**.
  - Ghi chú bổ sung (skin condition, lưu ý cho KTV...).
  - Beauty Profile (F5) read-only + lịch sử dịch vụ hiển thị cạnh form để TV tham khảo.
  - Nút **"Chốt dịch vụ"** → xác nhận DV + chi phí → chuyển trạng thái sang "Đang làm" → board F50 tự cập nhật.
- [ ] **Ghi nhận dịch vụ (bước 4):** khi trạng thái = "Đang làm", hiển thị:
  - Danh sách DV sẽ làm (từ tư vấn hoặc booking tái khám) với checkbox tiến độ.
  - Chọn **phòng** + **giường/ghế** (từ danh sách phòng chi nhánh).
  - Nút **"Bắt đầu"** → ghi nhận thời gian bắt đầu. Timer countdown hiển thị.
  - Ghi nhận vật tư tiêu hao (F6), checklist quy trình (F42).
  - Nút **"Hoàn thành DV"** → ghi nhận thời gian kết thúc → chuyển "Chờ thanh toán".
- [ ] **Thanh toán (bước 5):** khi trạng thái = "Chờ thanh toán", hiển thị:
  - Bảng DV đã làm + chi phí tổng.
  - Nút **"Thanh toán"** → mở POS (F4) với order đã được tạo sẵn. **Lễ tân hoàn tất thanh toán tại POS** (TV không trực tiếp thu tiền).
  - Nút **"Trừ buổi"** (nếu DV thuộc gói liệu trình F11) → trừ buổi, bỏ qua thanh toán → Hoàn thành. *(F11 core — Phase 1)*
- [ ] **Hoàn thành:** khi lượt đến xong, banner chuyển thành tóm tắt (thời gian, DV, tiền, rating). Tự ẩn sau khi rời trang.
- [ ] **Không có active visit:** banner không hiển thị — Customer Detail hoạt động như bình thường (xem hồ sơ, timeline lịch sử...).
- [ ] Lịch sử tư vấn + dịch vụ từ Active Visit tự động chảy vào **Timeline** (tab 2) sau khi lượt đến hoàn thành.

#### F12 — HRM: KPI toàn bộ phận + hoa hồng/lương realtime + bậc thưởng

**User story:**
> Là **KTV**, tôi muốn **xem ngay thu nhập hôm nay theo số khách + doanh số + rating**, để **tự biết hiệu suất và có động lực cải thiện**.

**Acceptance criteria:**

> **Nguyên tắc (v2.4):** toàn bộ con số KPI, % hoa hồng, số bậc, ngưỡng, công thức thưởng team đều là **cấu hình linh động theo từng tenant** — admin tenant tự thiết lập, hệ thống không hardcode giá trị cụ thể.

*Hồ sơ & kỹ năng:*
- [ ] Hồ sơ kỹ năng theo từng loại dịch vụ → cơ sở để mapping (F7).

*Cấu trúc hoa hồng (cấu hình được theo từng chi nhánh):*
- [ ] Hoa hồng tính **song song 2 kênh**: (a) **% doanh thu** theo dịch vụ thực hiện, và (b) **theo đầu khách** phục vụ.
- [ ] **% hoa hồng khác nhau theo loại dịch vụ** (vd facial ≠ massage ≠ liệu trình combo) — admin cấu hình.
- [ ] **Upsell riêng:** KTV tư vấn bán thêm sản phẩm chăm sóc → hoa hồng sản phẩm tách biệt khỏi hoa hồng dịch vụ.

*Bậc thưởng (tier):*
- [ ] Hệ thống **bậc thưởng theo ngưỡng**: khi KTV đạt/vượt định mức (vd 100% target → bậc 1, 120% → bậc 2...) → **% hoa hồng tự động tăng** theo bậc.
- [ ] Ngưỡng bậc + % tương ứng do admin cấu hình, áp dụng theo chu kỳ (tháng).

*KPI cá nhân + team:*
- [ ] **KPI cá nhân:** số khách/ngày, doanh số/tháng, rating trung bình, tỉ lệ upsell — so với định mức.
- [ ] **KPI chi nhánh (team):** tổng doanh số, tổng khách, rating trung bình cả chi nhánh → thưởng team khi đạt target nhóm.
- [ ] App KTV hiển thị **cả 2 bảng**: tiến độ KPI cá nhân + KPI chi nhánh, cập nhật realtime.

*Phạt / trừ KPI:*
- [ ] Khách khiếu nại, vi phạm quy trình, đi trễ → **trừ điểm KPI / trừ hoa hồng** theo chính sách cấu hình.
- [ ] Mỗi lần trừ có **lý do + người duyệt + audit trail** (KTV nhìn thấy trên app).

*Rating → thu nhập:*
- [ ] Rating khách **ảnh hưởng trực tiếp** thu nhập/uy tín thợ — hệ số nhân hoặc trừ hoa hồng.
- [ ] App KTV xem năng suất ngày/tuần, xếp hạng so với đồng nghiệp (cùng chi nhánh + toàn chuỗi).

*Scope mở rộng (v1.3):*
- [ ] F12 là **module HRM trung tâm** cho toàn bộ nhân sự: KTV, telesale, tư vấn viên, lễ tân.
- [ ] KPI telesale + tư vấn viên: chi tiết tại **F33** — dữ liệu chảy ngược về F12 để tổng hợp.
- [ ] QL/Admin xem **dashboard nhân sự tổng hợp**: chi phí hoa hồng, hiệu suất theo bộ phận, so sánh giữa các chi nhánh.

#### F22 — Quản lý ca / xếp lịch nhân sự (shift roster)

**User story:**
> Là **quản lý chi nhánh**, tôi muốn **xếp ca làm cho KTV theo tuần, bao gồm nghỉ phép và xoay ca giữa các chi nhánh**, để **hệ thống Booking (F2) biết chính xác thợ nào trống giờ nào**.

**Acceptance criteria:**
- [ ] Xếp ca theo tuần/tháng cho từng chi nhánh; hỗ trợ ca sáng/chiều/cả ngày hoặc tùy chỉnh.
- [ ] KTV đăng ký nghỉ phép → QL duyệt → lịch Booking tự cập nhật (không cho đặt thợ đang nghỉ).
- [ ] Hỗ trợ **điều chuyển tạm** KTV sang chi nhánh khác (cross-branch staffing) → thợ xuất hiện trong pool chi nhánh đích trong khoảng thời gian được chỉ định.
- [ ] App KTV (F6) hiển thị lịch ca cá nhân; push thông báo khi có thay đổi ca.
- [ ] Roster là **input bắt buộc** của F2 — Booking chỉ xếp thợ đang có ca.

#### F23 — Đóng ca / đối soát tiền cuối ngày

**User story:**
> Là **lễ tân**, tôi muốn **chốt ca cuối ngày: kiểm tiền mặt, đối soát với giao dịch hệ thống**, để **quản lý duyệt và không lệch số**.

**Acceptance criteria:**
- [ ] Lễ tân bấm "đóng ca" → hệ thống tổng hợp: tổng thu (tiền mặt / chuyển khoản / thẻ), số hóa đơn, hoàn/hủy. *(Ví trả trước thêm vào Phase 2 khi F11b ví sẵn sàng.)*
- [ ] Lễ tân nhập **số tiền mặt thực đếm** → hệ thống so sánh với lý thuyết, hiển thị chênh lệch.
- [ ] Quản lý chi nhánh **duyệt** bảng đối soát; ghi nhận lệch (nếu có) kèm lý do.
- [ ] Lịch sử đóng ca lưu lại, có audit trail, không sửa được sau khi QL đã duyệt.

#### F24 — Hoàn / hủy / refund workflow

**User story:**
> Là **khách**, tôi muốn **hủy lịch hẹn hoặc yêu cầu hoàn tiền khi dịch vụ không đạt**, và **biết rõ chính sách hoàn trước khi quyết định**.

**Acceptance criteria:**
- [ ] Khách hủy lịch trên app: hủy trước X giờ → miễn phí; hủy trễ → áp phí. **Cấu hình theo tenant** (thời gian, % phí); seed giá trị mặc định khi provisioning.
- [ ] Hoàn tiền vào **ví trả trước** (F11) hoặc hoàn gốc (tiền mặt/chuyển khoản) → lễ tân/QL thao tác, cần duyệt.
- [ ] Hủy giữa liệu trình nhiều buổi: hỗ trợ **2 công thức** — (a) tính số buổi đã dùng theo giá lẻ, hoàn phần còn lại; (b) công thức tùy chỉnh. **Cấu hình theo tenant.**
- [ ] Mỗi giao dịch hoàn/hủy có **lý do + người duyệt + audit trail**.
- [ ] Dữ liệu hoàn/hủy đẩy sang API kế toán (F10) để đảm bảo đồng bộ.

#### F7 — Phân công thợ ↔ khách theo kỹ năng + Auto-assign *(bổ sung v3.2)*

**User story:**
> Là **quản lý chi nhánh**, tôi muốn **hệ thống tự gợi ý hoặc tự động phân KTV cho khách dựa trên kỹ năng, lịch trống và KTV ưa thích**, để **không phải gán thủ công từng khách và giảm thời gian chờ**.

**Acceptance criteria:**

*Mapping kỹ năng:*
- [ ] Mỗi KTV có **hồ sơ kỹ năng** theo loại dịch vụ (F12) — vd facial level 3, massage level 2.
- [ ] Mỗi dịch vụ có **kỹ năng yêu cầu** (F45) — hệ thống chỉ gợi ý KTV đủ kỹ năng.

*Auto-assign (v3.2):*
- [ ] Khi TV chốt dịch vụ xong (F50 bước 3 → 4), hệ thống **tự động gợi ý KTV phù hợp nhất**: (1) KTV ưa thích của khách (F5) nếu đang rảnh, (2) KTV đủ kỹ năng + đang rảnh + ít khách nhất (load balancing).
- [ ] QL chi nhánh có thể bật/tắt auto-assign: **ON** = hệ thống tự gán, QL chỉ can thiệp khi cần; **OFF** = gán thủ công như trước.
- [ ] Auto-assign gửi **push notification** (F44) cho KTV được gán: "Khách [Tên] — [DV] — phòng [X]".
- [ ] Nếu không có KTV rảnh → đưa vào **hàng đợi chờ KTV** + cảnh báo cho QL trên board (F50).

*Gán thủ công (mặc định OFF auto-assign):*
- [ ] QL gán/đổi KTV từ Operations Board (F50) hoặc Customer Detail (F5) bất kỳ lúc nào.
- [ ] Lễ tân có thể gán TV ở bước 2 (chờ phục vụ).
- [ ] Gán theo **danh sách KTV đang ca** (F22) + trạng thái rảnh/bận realtime.

**Edge cases:** 0 KTV rảnh → cảnh báo QL + gợi ý KTV sắp xong (timer); KTV thay giữa chừng → QL gán KTV mới, hệ thống ghi nhận cả 2 trong visit; auto-assign khi mạng yếu → queue offline, gán khi sync.

#### F6 — App KTV *(bổ sung v1.3)*

> Ngoài các acceptance criteria hiện có (lịch, khách, chụp ảnh, ghi chú), bổ sung:

- [ ] **Ghi nhận vật tư tiêu hao** theo từng lượt dịch vụ (chọn sản phẩm + số lượng) → tự động trừ tồn kho (F14) và tính chi phí/lượt.
- [ ] **Checklist quy trình** theo loại dịch vụ — KTV tick từng bước, đặc biệt hữu ích cho KTV mới; QL chi nhánh có thể xem tỉ lệ hoàn thành checklist.
- [ ] **Xem Beauty Profile khách** trước khi bắt đầu dịch vụ: hồ sơ da/tóc, dị ứng, ảnh lần trước, công thức đã dùng, ghi chú từ lần trước (F5) — hiển thị ngay trên màn hình khách được phân.
- [ ] **Ghi nhận upsell:** sau dịch vụ, KTV chọn sản phẩm đề xuất cho khách mua → gắn vào order (F47). *(Hoa hồng bán sản phẩm tính riêng — Phase 2 khi F12 HRM sẵn sàng.)*
- [ ] **Thống kê ngày (Phase 1):** KTV xem được số khách đã phục vụ hôm nay, danh sách DV đã làm, tổng thời gian làm việc — **read-only, không tính hoa hồng**. *(KPI + hoa hồng realtime → Phase 2, F12.)*
- [ ] **Đăng ký nghỉ phép** từ app: KTV submit yêu cầu nghỉ → QL CN nhận notification (F44) → duyệt/từ chối → lịch Booking tự cập nhật (F22).

#### F28 — Walk-in booking (khách vãng lai)

**User story:**
> Là **lễ tân**, tôi muốn **tạo booking ngay tại quầy cho khách vãng lai không đặt trước**, để **phục vụ khách walk-in mà vẫn đi qua đúng quy trình hệ thống**.

**Acceptance criteria:**
- [ ] Lễ tân nhập SĐT → hệ thống kiểm tra: khách cũ → load hồ sơ; khách mới → tạo nhanh tài khoản.
- [ ] Chọn dịch vụ → hệ thống gợi ý thợ + phòng **đang trống ngay** (xếp lịch realtime, dùng engine F2).
- [ ] Booking walk-in vào hàng đợi (F3) như booking thường — cùng flow, cùng data. **Source tự gán "Walk-in"**; lễ tân có thể đổi nếu khách cho biết nguồn khác (vd: "bạn giới thiệu" → đổi thành "Referral").
- [ ] Nếu không có thợ trống → đưa vào waiting list (F26) hoặc khách chọn chờ.

#### F29 — Quản lý campaign + tracking ROI *(Marketing)*

**User story:**
> Là **marketing**, tôi muốn **tạo chiến dịch, gắn mã theo dõi, và biết chính xác bao nhiêu khách đến từ campaign nào**, để **đo ROI và tối ưu ngân sách**.

**Acceptance criteria:**
- [ ] Tạo campaign (tên, kênh, thời gian, ngân sách, mã UTM/mã tracking).
- [ ] Mỗi campaign có **link đặt lịch riêng** → đo conversion từ click → booking → doanh thu.
- [ ] Gắn được campaign vào khách (khách đến từ campaign nào) → chảy vào CRM (F16).
- [ ] Dashboard ROI: chi phí campaign vs doanh thu khách mới, tỉ lệ chuyển đổi, cost-per-acquisition.

#### F30 — Broadcast tin nhắn theo phân khúc *(Marketing)*

**User story:**
> Là **marketing**, tôi muốn **gửi tin nhắn hàng loạt (push/Zalo/SMS) cho nhóm khách cụ thể**, để **chạy promotion đúng đối tượng**.

**Acceptance criteria:**
- [ ] Chọn phân khúc khách từ CRM (F16): theo tần suất, chi tiêu, dịch vụ ưa thích, chi nhánh, thời gian không quay lại...
- [ ] Soạn nội dung + chọn kênh (push/Zalo/SMS) → gửi hàng loạt hoặc hẹn giờ.
- [ ] Tracking: bao nhiêu gửi, bao nhiêu mở, bao nhiêu đặt lịch từ tin nhắn.
- [ ] Giới hạn tần suất gửi (không spam quá X tin/tuần/khách).

#### F31 — Pipeline lead + quản lý telesale *(Telesale)*

**User story:**
> Là **telesale**, tôi muốn **nhận lead từ marketing, theo dõi trạng thái từng lead, ghi log cuộc gọi, và hệ thống nhắc follow-up**, để **không bỏ sót khách tiềm năng**.

**Acceptance criteria:**
- [ ] Pipeline trạng thái: Mới → Đã liên hệ → Quan tâm → Đặt lịch → Chuyển đổi → Mất.
- [ ] Ghi log cuộc gọi/tin nhắn: thời gian, nội dung tóm tắt, kết quả. Tích hợp **Stringee API** (click-to-call từ app, ghi âm, auto-log).
- [ ] **Auto-assign lead** theo chi nhánh/khu vực hoặc round-robin cho telesale.
- [ ] **Follow-up tự động:** hệ thống nhắc gọi lại sau X ngày nếu lead chưa chuyển trạng thái.
- [ ] Chuyển lead → booking (F2) liền mạch: telesale tạo booking cho khách ngay trong pipeline.
- [ ] Script/kịch bản tư vấn mẫu theo loại dịch vụ (admin cấu hình).
- [ ] **Mobile screens (v3.2):** E30 (Dashboard Pipeline), E31 (Chi tiết Lead + Lịch sử LH + Script), E32 (KPI Telesale). Telesale làm việc chủ yếu trên điện thoại (gọi/nhắn) → app phải tối ưu: xem lead → tap gọi (Stringee) → ghi log → next lead.

#### F32 — Module tư vấn *(Tư vấn viên)*

**User story:**
> Là **tư vấn viên tại chi nhánh**, tôi muốn **xem hồ sơ khách, dùng AI soi da để phân tích, đề xuất liệu trình phù hợp, và chốt gói ngay**, để **tư vấn chuyên nghiệp và tăng tỉ lệ chốt**.

**Acceptance criteria:**
- [ ] Xem Beauty Profile + ảnh trước/sau (F5) — tra nhanh bằng SĐT hoặc nhận từ lễ tân chuyển.
- [ ] **AI soi da hỗ trợ:** chụp/upload ảnh → phân tích tình trạng (độ ẩm, mụn, nám/thâm, lỗ chân lông) → gợi ý DV + gói phù hợp (công cụ hỗ trợ, không thay người). Chi tiết UI: screen doc **E23**. Kết quả lưu vào Beauty Profile (F5). Fallback: nếu AI service không available → cho phép TV tự nhập nhận xét thủ công.
- [ ] **Đề xuất liệu trình/gói:** chọn từ catalog dịch vụ, tính giá (theo bảng giá chi nhánh), gửi khách xem trên app.
- [ ] **Chốt order:** tư vấn viên tạo **order draft** (gói/liệu trình/dịch vụ), khách xác nhận → 2 lựa chọn: **(a)** chuyển order sang POS cho **lễ tân hoàn tất thanh toán** (mặc định — lễ tân quản lý két tiền); **(b)** trừ buổi gói liệu trình (F11) nếu DV thuộc gói → không qua POS. **TV không trực tiếp thu tiền mặt/thẻ** — đảm bảo kiểm soát tài chính qua 1 đầu mối (lễ tân/POS).
- [ ] **Lịch sử tư vấn:** ghi lại tư vấn gì, khách phản hồi sao → lần sau không tư vấn trùng.

#### F33 — KPI telesale + tư vấn viên *(tách khỏi KPI KTV)*

**User story:**
> Là **quản lý**, tôi muốn **đo hiệu suất telesale và tư vấn viên riêng biệt, với chỉ số phù hợp từng vai trò**, để **đánh giá đúng và thưởng đúng người**.

**Acceptance criteria:**

*KPI Telesale:*
- [ ] Số cuộc gọi/ngày, tỉ lệ liên hệ được, tỉ lệ chuyển đổi lead→booking, doanh số từ lead.
- [ ] Hoa hồng telesale: theo đầu khách chuyển đổi hoặc % doanh thu lần đầu (admin cấu hình).

*KPI Tư vấn viên:*
- [ ] Số khách tư vấn/ngày, tỉ lệ chốt gói/liệu trình, doanh số gói bán được, giá trị trung bình/đơn.
- [ ] Hoa hồng tư vấn: % doanh số gói chốt được (admin cấu hình).

*Chung:*
- [ ] Dashboard cá nhân (app) + dashboard QL (web admin) cho cả 2 role.
- [ ] Bậc thưởng tier áp dụng tương tự KTV (F12) — ngưỡng + % cấu hình riêng theo role.
- [ ] Dữ liệu KPI chảy vào F12 (HRM) để tổng hợp chi phí nhân sự toàn bộ phận.
- [ ] **Mobile screens (v3.2):** E22 (KPI Tư vấn viên), E32 (KPI Telesale) — cùng pattern với E03 (KPI KTV), metrics riêng theo role.

#### Bổ sung acceptance criteria (v2.2)

**F3 — Check-in & hàng đợi** *(bổ sung):*
- [ ] **View tổng quan ngày:** lễ tân thấy toàn bộ booking hôm nay của chi nhánh (timeline hoặc danh sách), trạng thái từng booking, thợ được phân — là màn hình chính khi mở app.
- [ ] **Dependency F46 (Mở ca):** hàng đợi check-in chỉ hoạt động **sau khi lễ tân đã mở ca** (F46). Nếu chưa mở ca → hiển thị banner "Vui lòng mở ca trước khi nhận khách" + nút mở ca nhanh. Booking đã đặt vẫn hiển thị (read-only), nhưng không cho check-in.

**F8 — Web admin** *(bổ sung):*
- [ ] **CRUD chi nhánh:** Admin thêm/sửa/bật-tắt chi nhánh (tên, địa chỉ, nguồn lực, bảng giá).
- [ ] **CRUD tài khoản nhân viên:** Admin thêm/khóa/phân role + chi nhánh cho nhân viên.

#### F11 — Gói liệu trình nhiều buổi (prepaid) + ví trả trước

> **Phase split (v3.9):** F11 chia 2 phần.
> - **Phase 1 (F11 core):** catalog gói, bán gói (TV + lễ tân), trừ buổi, tracking tiến độ (nhân viên + app khách), hủy/hoàn giữa liệu trình. *Lý do: pipeline F50 bước 5 cần "Trừ buổi", POS cần badge gói, gói liệu trình là mô hình doanh thu cốt lõi của spa.*
> - **Phase 2 (F11 ví):** Ví trả trước (nạp tiền, thanh toán bằng ví, lịch sử giao dịch ví). *Lý do: ví là tính năng giữ khách, không bắt buộc cho vận hành cơ bản.*

**User story — Admin:**
> Là **admin tenant**, tôi muốn **tạo và quản lý catalog gói liệu trình (số buổi, dịch vụ, giá gói, hạn dùng)**, để **bán gói cho khách qua tư vấn viên hoặc lễ tân**.

**User story — Tư vấn viên:**
> Là **tư vấn viên**, tôi muốn **đề xuất gói liệu trình cho khách khi tư vấn, chốt bán gói ngay tại Customer Detail**, để **tăng doanh số gói và khách cam kết quay lại**.

**User story — Lễ tân:**
> Là **lễ tân**, tôi muốn **bán gói liệu trình cho khách tại POS**, để **phục vụ khách muốn mua gói trực tiếp tại quầy mà không cần qua tư vấn**.

**User story — Khách:**
> Là **khách**, tôi muốn **xem gói liệu trình đang theo, số buổi đã dùng / còn lại, ngày hết hạn, lịch sử từng buổi**, để **theo dõi tiến độ và biết khi nào cần đặt lịch buổi tiếp theo**.

**Acceptance criteria:**

*Catalog gói liệu trình (admin):*
- [ ] CRUD gói: tên, mô tả, danh sách DV trong gói (1 hoặc nhiều loại), số buổi, giá gói (thấp hơn giá lẻ), hạn dùng (tháng), ảnh minh họa, trạng thái on/off.
- [ ] Gói combo: gồm nhiều loại DV khác nhau (vd "Gói VIP Trẻ hóa" = 3 buổi facial + 2 buổi massage). Mỗi loại DV có số buổi riêng.
- [ ] Gói đơn: chỉ 1 loại DV (vd "Gói Chăm sóc da 5 buổi").
- [ ] Giá gói theo chi nhánh (override giá mặc định nếu cần, giống F45).
- [ ] Phân nhóm gói (admin tạo: trẻ hóa, chăm sóc da, body...).
- [ ] Gói có **ngày hết hạn** tính từ ngày mua (vd 6 tháng, 12 tháng) — cấu hình per gói.
- [ ] Admin xem danh sách khách đã mua gói, tiến độ sử dụng.

*Bán gói — Tư vấn viên (tại Customer Detail E21):*
- [ ] Tab "Gói" trên E21: TV xem gói khách đang có + nút **"Đề xuất gói mới"**.
- [ ] "Đề xuất gói mới" → bottom sheet catalog gói (search + filter) → chọn gói → xem chi tiết (DV, số buổi, giá, hạn dùng) → nút **"Chốt bán gói"**.
- [ ] "Chốt bán gói" → tạo order gói (draft) → 2 lựa chọn: **(a) Thanh toán ngay** → chuyển sang POS (F4) với order gói, **(b) Gửi cho lễ tân** → order gói xuất hiện trong POS tab "Chờ thanh toán".
- [ ] Hoa hồng bán gói tính cho TV → chảy vào F12 (HRM), % cấu hình riêng per tenant.

*Bán gói — Lễ tân (tại POS E13):*
- [ ] POS có nút **"Bán gói"** (ngoài "+ Thêm sản phẩm") → bottom sheet catalog gói → chọn gói → thêm vào order.
- [ ] Gói hiển thị trong order items với badge `[Gói]`, giá gói, số buổi.
- [ ] Thanh toán gói giống thanh toán DV thường (tiền mặt/thẻ/QR). Hóa đơn ghi nhận là "Mua gói liệu trình". *(Phase 2: thêm phương thức "Ví" khi F11 ví sẵn sàng.)*
- [ ] Sau thanh toán thành công → hệ thống tự tạo package record cho khách, trạng thái "Đang sử dụng", số buổi còn lại = tổng.

*Sử dụng gói (trừ buổi):*
- [ ] Khi TV chốt DV tại E21, nếu khách có gói active → hiện section "Gói liệu trình đang có" + toggle **"Sử dụng buổi trong gói"** → DV thuộc gói hiển thị giá 0đ + badge "Trong gói".
- [ ] Tại POS (E13), DV thuộc gói hiện badge `[Gói <tên> · X/Y]`. Nếu toàn bộ DV thuộc gói → nút **"Trừ buổi"** thay nút "Thanh toán". Nếu mix (DV gói + DV/SP ngoài) → trừ buổi + thanh toán phần ngoài.
- [ ] Mỗi lần trừ buổi: ghi nhận visit_id, ngày, DV, KTV, chi nhánh → lịch sử buổi.
- [ ] Cảnh báo khi gói sắp hết buổi (1 buổi cuối) hoặc sắp hết hạn (< 30 ngày).

*Tracking tiến độ (nhân viên):*
- [ ] Tab "Gói" trên Customer Detail (S10, E21, E02): progress bar buổi (X/Y), giá gói, ngày mua, ngày hết hạn, trạng thái (đang dùng / hết buổi / hết hạn), lịch sử từng buổi (ngày, DV, KTV).
- [ ] Nút **"Đặt lịch buổi tiếp"** → mở form đặt lịch tái khám (pre-fill DV trong gói).

*Tracking tiến độ (app khách M07):*
- [ ] Trang **"Liệu trình đang theo"** trên app khách: danh sách gói active, mỗi gói hiện progress bar, số buổi còn, ngày hết hạn, nút "Đặt lịch".
- [ ] Tap vào gói → chi tiết: lịch sử từng buổi (ngày, DV, KTV, chi nhánh), tổng buổi còn, hạn dùng.
- [ ] Push notification: nhắc buổi tiếp theo, cảnh báo gói sắp hết hạn (F44).

*Hủy / hoàn gói giữa liệu trình:*
- [ ] Hỗ trợ **2 công thức** hoàn tiền — (a) tính buổi đã dùng theo giá lẻ, hoàn phần chênh lệch; (b) công thức tùy chỉnh per tenant. **Cấu hình theo tenant** (đã chốt v2.5, chi tiết tại F24).
- [ ] Lễ tân / QL tạo yêu cầu hủy gói → QL duyệt → hệ thống tính số tiền hoàn → hoàn vào ví hoặc hoàn gốc.
- [ ] Gói đã hủy chuyển trạng thái "Đã hủy", giữ lịch sử buổi đã dùng.

*Ví trả trước (Phase 2):*
- [ ] Khách nạp tiền vào ví → dùng ví thanh toán DV/gói tại POS.
- [ ] Số dư ví hiển thị tại: app khách (M05), POS (E13 phương thức "Ví"), Customer Detail tab "Gói" (S10).
- [ ] Admin cấu hình: nạp tối thiểu, phương thức nạp (chuyển khoản / tại quầy), chính sách hoàn ví.
- [ ] Lịch sử giao dịch ví: nạp, tiêu, hoàn — audit trail.

**Edge cases:**
- Gói hết hạn giữa chừng (còn buổi nhưng hết hạn) → QL gia hạn hoặc khách mua lại. Buổi còn lại không tự hết.
- Khách dùng gói ở chi nhánh khác → cho phép (gói thuộc về khách, không thuộc chi nhánh). Giá DV theo chi nhánh đến nhưng buổi trừ từ gói.
- Khách mua 2 gói cùng loại DV → hiện cả 2, khách/TV chọn trừ từ gói nào (ưu tiên gói sắp hết hạn).
- Gói đã hết buổi → badge "Hết buổi", TV/lễ tân gợi ý mua lại.
- Hủy gói khi đã dùng hết → không cho hủy (không còn gì để hoàn).

**F31 — Pipeline telesale** *(bổ sung):*
- [ ] **Xem hồ sơ khách khi gọi:** telesale truy cập Beauty Profile (F5) read-only + lịch sử dịch vụ + ghi chú từ tư vấn viên/KTV — hiển thị ngay trên màn hình lead.

---

#### F44 — Notification center (push nội bộ)

**User story:**
> Là **nhân viên** (bất kỳ role), tôi muốn **nhận thông báo realtime khi có việc liên quan đến mình**, để **không bỏ sót và phản ứng kịp thời**.

**Acceptance criteria:**
- [ ] Mỗi nhân viên có **hộp thông báo** trong app (icon chuông + badge số chưa đọc).
- [ ] Push notification đẩy đến điện thoại (app nhân viên) + hiển thị trong web admin.
- [ ] Các sự kiện trigger notification:

| Sự kiện | Role nhận |
|---------|----------|
| Khách mới được phân công | KTV |
| Khách check-in, sắp tới lượt | KTV, Lễ tân |
| Yêu cầu duyệt (nghỉ phép, hoàn/hủy, đối soát) | QL CN |
| Booking mới từ app khách | Lễ tân |
| Lead mới được assign | Telesale |
| Nhắc follow-up lead | Telesale |
| Khách chuyển từ lễ tân sang tư vấn | Tư vấn viên |
| Tồn kho sắp hết (cảnh báo) | QL CN, Admin |
| Ca làm thay đổi | KTV |
| Rating thấp từ khách | QL CN |
| **Nhắc chuẩn bị** (10p trước khách tới) | KTV — "Khách [Tên] 09:30 — xem Beauty Profile" |
| **Nhắc follow-up TV** (tư vấn hôm qua chưa chốt) | Tư vấn viên |
| **Khách chờ quá ngưỡng** (>10p chưa gán TV/KTV) | Lễ tân, QL CN |
| **KTV quá giờ DV** (vượt thời lượng ước lượng) | QL CN |
| Auto-assign KTV thành công | KTV — "Bạn được gán khách [Tên] — [DV]" |
| Gói liệu trình sắp hết buổi / hết hạn | Khách (app), Tư vấn viên |

- [ ] Notification có thể **bấm vào → mở đúng màn hình liên quan** (deep link).
- [ ] Admin cấu hình được: sự kiện nào gửi notification, role nào nhận.

#### F45 — Quản lý danh mục dịch vụ + bảng giá (master data)

**User story:**
> Là **admin tenant**, tôi muốn **quản lý toàn bộ danh mục dịch vụ, phân loại, thời lượng, và bảng giá theo từng chi nhánh**, để **hệ thống Booking, POS, KPI đều lấy đúng thông tin**.

**Acceptance criteria:**
- [ ] CRUD dịch vụ: tên, mô tả, loại (facial/massage/gội/body/combo...), thời lượng ước lượng, ảnh minh họa.
- [ ] **Phân nhóm dịch vụ** theo danh mục (admin tự tạo danh mục, on/off).
- [ ] **Bảng giá theo chi nhánh:** mỗi dịch vụ có giá mặc định + giá override theo chi nhánh.
- [ ] **Trạng thái on/off** từng dịch vụ: tắt thì ẩn khỏi app khách + Booking, giữ data lịch sử.
- [ ] **On/off theo chi nhánh:** chi nhánh nhỏ/mới có thể tắt những dịch vụ chưa cung cấp — tắt ở CN nào thì ẩn khỏi booking CN đó, không ảnh hưởng CN khác.
- [ ] Gắn **định mức vật tư** cho mỗi dịch vụ: dịch vụ X cần sản phẩm A (số lượng), sản phẩm B (số lượng) → liên kết F14/F47.
- [ ] Gắn **kỹ năng yêu cầu** cho mỗi dịch vụ → liên kết F7 (mapping thợ).
- [ ] Gắn **checklist bước** mặc định → liên kết F42.
- [ ] Dịch vụ combo (gộp nhiều dịch vụ lẻ, giá combo riêng).
- [ ] Hiển thị trên app khách (danh mục + giá), web admin, app nhân viên.

#### F46 — Mở ca đầu ngày

**User story:**
> Là **lễ tân**, tôi muốn **mở ca đầu ngày: kiểm tiền két ban đầu, xác nhận sẵn sàng**, để **hệ thống ghi nhận điểm bắt đầu ca và đối soát chính xác cuối ngày (F23)**.

**Acceptance criteria:**
- [ ] Lễ tân bấm "mở ca" → nhập **số tiền mặt ban đầu trong két** (carry-over từ hôm trước hoặc quỹ cố định).
- [ ] Hệ thống ghi nhận: ai mở ca, giờ mở, số tiền ban đầu.
- [ ] **Phải mở ca trước** khi POS (F4) cho phép giao dịch — chặn thu tiền khi chưa mở ca.
- [ ] Mở ca = kích hoạt chế độ hoạt động cho chi nhánh: hàng đợi (F3) bắt đầu nhận check-in.
- [ ] Số tiền ban đầu = baseline cho đối soát cuối ca (F23): `tiền thực đếm − tiền ban đầu = tiền thu trong ca`.

#### F47 — Quản lý sản phẩm: Vật tư tiêu hao + Sản phẩm bán lẻ (2 entity riêng)

> Spa có **2 luồng sản phẩm tách biệt hoàn toàn:**
> - **(1) Vật tư tiêu hao (supplies)** — serum bulk, mask, dầu massage... mua theo thùng/lít, KTV dùng theo ml/miếng, tracking chi phí per lượt DV.
> - **(2) Sản phẩm bán lẻ (products)** — mỹ phẩm chai/hộp bán cho khách mang về, có giá bán, hiển thị trên app khách.
>
> **2 entity riêng, 2 tồn kho riêng, nhập hàng riêng.** Ngay cả cùng 1 dòng sản phẩm (vd serum HA), phiên bản bulk dùng cho DV và phiên bản retail bán cho khách là 2 record riêng (SKU khác, đơn vị khác, giá khác, tồn kho khác).
>
> **Web admin:** gộp trong **1 trang "Sản phẩm & Kho"** (S24) với 6 tabs: Vật tư / SP bán / Nhập hàng / Chuyển kho / Kiểm kê / NCC.

**User story (vật tư):**
> Là **admin**, tôi muốn **quản lý vật tư tiêu hao theo chi nhánh, gắn định mức cho từng dịch vụ, và biết chi phí vật tư theo từng lượt**, để **kiểm soát chi phí vận hành + không để hết vật tư giữa chừng**.

**User story (sản phẩm bán):**
> Là **admin**, tôi muốn **quản lý catalog sản phẩm bán lẻ, theo dõi tồn kho per chi nhánh**, để **KTV/TV đề xuất đúng sản phẩm cho khách và bán tại POS**.

**Acceptance criteria:**

*Entity 1 — Vật tư tiêu hao (supplies):*
- [ ] CRUD vật tư: tên, mã SKU, đơn vị (ml/g/miếng/giọt), nhà cung cấp, giá nhập, ảnh, on/off.
- [ ] Phân nhóm vật tư (admin tạo: serum, mask, dầu massage, hóa chất...).
- [ ] Gắn **định mức tiêu hao** cho mỗi dịch vụ (F45): DV facial cần serum X (5ml) + mask Y (1 miếng).
- [ ] KTV ghi nhận vật tư thực dùng trên app (F6) → **tự động trừ tồn kho vật tư** chi nhánh.
- [ ] Hệ thống tính **chi phí vật tư/lượt dịch vụ** → phục vụ báo cáo lợi nhuận.
- [ ] Cho phép KTV ghi vượt định mức (có lý do) → QL CN nhận cảnh báo.
- [ ] Tồn kho vật tư **per chi nhánh** (`supply_inventory`).

*Entity 2 — Sản phẩm bán lẻ (products):*
- [ ] CRUD sản phẩm: tên, mã SKU, đơn vị (chai/hộp/tuýp), nhà cung cấp, giá nhập, **giá bán**, ảnh, on/off.
- [ ] Phân nhóm sản phẩm (admin tạo: chăm sóc da, chống nắng, trang điểm...).
- [ ] KTV/Tư vấn viên **đề xuất sản phẩm** cho khách sau dịch vụ (gợi ý dựa trên DV vừa làm + Beauty Profile).
- [ ] Bán tại POS (F4): lễ tân quét/chọn sản phẩm → tính tiền chung với dịch vụ hoặc đơn riêng.
- [ ] Bán qua app tư vấn viên (F32): chốt order sản phẩm kèm gói liệu trình.
- [ ] **Hoa hồng bán sản phẩm** cho KTV/tư vấn viên → chảy vào F12 (HRM), % riêng biệt.
- [ ] Hiển thị trên **app khách** (F21): danh mục + ảnh + mô tả + giá + gợi ý theo Beauty Profile.
- [ ] Tồn kho sản phẩm bán **per chi nhánh** (`product_inventory`).

*Tồn kho + nhập hàng (chung cả 2 loại):*
- [ ] Tồn kho **per chi nhánh, per loại** — vật tư và SP bán riêng biệt.
- [ ] **Nhập hàng:** phiếu nhập ghi rõ loại (vật tư / SP bán), NCC, items + số lượng + giá nhập → cộng tồn kho đúng loại.
- [ ] **Cảnh báo hết hàng:** khi tồn kho xuống dưới ngưỡng → notification (F44) cho QL CN + Admin — áp dụng cả vật tư và SP bán.
- [ ] **Kiểm kho:** QL CN tạo phiên kiểm kê (chọn loại: vật tư / SP bán) → nhập thực đếm → so sánh chênh lệch → ghi nhận + lý do.
- [ ] **Chuyển kho giữa chi nhánh:** chọn loại (vật tư / SP bán), CN xuất → CN nhận, xác nhận 2 đầu.
- [ ] Lịch sử xuất/nhập/chuyển kho có **audit trail**.

*Nhà cung cấp (chung):*
- [ ] Quản lý danh sách nhà cung cấp: tên, liên hệ, link tới vật tư + SP bán mà NCC cung cấp.
- [ ] Lịch sử nhập hàng theo nhà cung cấp.

**Edge cases:** vật tư hết giữa lúc KTV đang làm DV → app cho phép chọn vật tư thay thế + ghi nhận; sản phẩm ngừng KD → off, giữ lịch sử; NCC cung cấp cả vật tư lẫn SP bán → hiển thị cả 2 loại trong chi tiết NCC.

#### F21 — Bán sản phẩm chăm sóc cho khách *(retail — entity `products`)*

**User story:**
> Là **khách**, tôi muốn **mua sản phẩm chăm sóc mà spa dùng cho mình**, để **duy trì kết quả ở nhà giữa các lần đến spa**.

**Acceptance criteria:**
- [ ] Khách xem được **danh mục sản phẩm bán lẻ** (`products`) trên app (ảnh, mô tả, giá, đánh giá) — F47 entity riêng, không lẫn với vật tư tiêu hao.
- [ ] Gợi ý sản phẩm **dựa trên dịch vụ đã dùng + Beauty Profile** (vd: vừa làm facial → gợi ý serum cùng dòng).
- [ ] Mua tại quầy (POS, F4) hoặc đặt qua app (giao tại chi nhánh lần tới, hoặc đặt kèm khi booking).
- [ ] Tự động trừ `product_inventory` per chi nhánh khi bán.
- [ ] Lịch sử mua sản phẩm nằm trong **Customer-360** (F5).
- [ ] Doanh thu bán lẻ tách biệt trong báo cáo (F8/F18) — không gộp với doanh thu dịch vụ.

#### F48 — Automation flow (chăm sóc khách tự động)

> Mô hình: **Trigger → Điều kiện (phân khúc) → Hành động**. Admin tenant cấu hình, hệ thống chạy tự động. Kết hợp F16 (phân khúc), F25 (voucher), F30 (broadcast), F31 (telesale), F49 (loyalty).

**User story:**
> Là **admin/marketing**, tôi muốn **tạo các flow tự động chăm sóc khách theo sự kiện và phân khúc**, để **giữ khách quay lại mà không cần nhân viên nhớ và gọi từng người**.

**Acceptance criteria:**

*Trigger (khi nào chạy):*
- [ ] **Thời gian:** khách không quay lại sau X ngày; Y ngày trước sinh nhật; Z ngày sau lần đầu đăng ký.
- [ ] **Sự kiện:** sau khi hoàn thành dịch vụ; sau khi mua gói; sau khi hết liệu trình; sau rating ≤ 3 sao; sau đăng ký mới.
- [ ] **Chu kỳ:** đến kỳ tái chăm sóc (theo liệu trình/Beauty Profile); đến kỳ gội dưỡng (2 tuần).
- [ ] **Ngưỡng:** tổng chi tiêu vượt X; điểm loyalty đạt mốc; sắp hết hạn gói/ví.

*Điều kiện / phân khúc (áp dụng cho ai):*
- [ ] Lọc theo: phân khúc khách (F16), dịch vụ đã dùng, chi nhánh, tần suất, cấp bậc loyalty (F49), custom field (F40).
- [ ] Kết hợp nhiều điều kiện (AND/OR).

*Hành động (làm gì):*
- [ ] Gửi tin nhắn (push/Zalo/SMS) — template có biến cá nhân hóa (`{tên}`, `{dịch_vụ}`, `{ngày}`...).
- [ ] Tặng voucher tự động (liên kết F25).
- [ ] Cộng điểm loyalty bonus (liên kết F49).
- [ ] Giao lead cho telesale (chuyển vào pipeline F31).
- [ ] Giao task tư vấn viên (F32).
- [ ] Gợi ý đặt lịch (deep link vào app khách → F2).
- [ ] Chuỗi hành động nối tiếp: vd gửi push → chờ 3 ngày → nếu chưa đặt lịch → giao telesale.

*Flow mẫu (preset — tenant bật/tắt/tùy chỉnh):*

| Flow | Trigger | Hành động |
|------|---------|----------|
| **Win-back** | Không quay lại 30 ngày | Zalo + voucher 20% |
| **Chúc sinh nhật** | 3 ngày trước birthday | Push + voucher quà tặng |
| **Nhắc liệu trình** | Hết buổi thứ N | Push nhắc + link booking |
| **Cứu rating thấp** | Rating ≤ 3 sao | Giao telesale + voucher xin lỗi |
| **Upsell sau dịch vụ** | 1 ngày sau hoàn thành | Gợi ý sản phẩm retail |
| **Chào khách mới** | 1 giờ sau đăng ký | Welcome + hướng dẫn đặt lịch |

*Quản lý & tracking:*
- [ ] Dashboard: flow nào đang chạy, bao nhiêu khách triggered, bao nhiêu chuyển đổi (đặt lịch/mua gói).
- [ ] Mỗi flow có **trạng thái on/off** — tắt không xóa, bật lại chạy tiếp.
- [ ] Lịch sử: khách X nhận flow nào, khi nào, kết quả.
- [ ] Giới hạn tần suất: 1 khách không nhận quá Y tin nhắn/tuần (tránh spam, cấu hình được).

#### F49 — Loyalty: tích điểm + cấp bậc + đổi quà

**User story:**
> Là **khách**, tôi muốn **tích điểm mỗi lần dùng dịch vụ, lên hạng để nhận ưu đãi tốt hơn, và đổi điểm lấy quà/dịch vụ miễn phí**, để **có lý do quay lại spa này thay vì đi nơi khác**.

**Acceptance criteria:**

*Tích điểm (earn):*
- [ ] Quy tắc tích điểm do admin cấu hình:

| Hành động | Điểm (ví dụ) | Ghi chú |
|-----------|-------------|---------|
| Chi tiêu dịch vụ | 1 điểm / 10.000đ | Quy đổi theo doanh thu |
| Mua sản phẩm retail | 1 điểm / 10.000đ | F47 |
| Hoàn thành đánh giá | +5 điểm | Khuyến khích feedback |
| Giới thiệu bạn (F27) | +50 điểm | Khi bạn đặt lần đầu |
| Đặt giờ thấp điểm | +10 điểm | Bonus san tải |
| Check-in đúng hẹn | +5 điểm | Chống no-show |

- [ ] Admin thêm/sửa/on-off từng quy tắc; thay đổi tỉ lệ không ảnh hưởng điểm đã tích.
- [ ] Cấp bậc cao hơn được **bonus % điểm** (vd Gold +20%).

*Cấp bậc (tier):*
- [ ] Admin định nghĩa các bậc: tên, ngưỡng (điểm tích lũy hoặc tổng chi tiêu/năm), quyền lợi.
- [ ] Bậc mặc định (preset, admin tùy chỉnh):

| Bậc | Ngưỡng (ví dụ) | Quyền lợi |
|-----|----------------|-----------|
| **Member** | Mặc định | Tích điểm cơ bản |
| **Silver** | ≥ 500 điểm hoặc ≥ 5tr/năm | +10% bonus điểm, ưu tiên đặt lịch |
| **Gold** | ≥ 1.500 điểm hoặc ≥ 15tr/năm | +20% bonus, giảm 5% dịch vụ, booking ưu tiên |
| **Platinum** | ≥ 5.000 điểm hoặc ≥ 50tr/năm | +30% bonus, giảm 10%, dịch vụ VIP, quà sinh nhật |

- [ ] **Auto-upgrade:** đạt ngưỡng → lên bậc tự động + thông báo chúc mừng (F44).
- [ ] **Chính sách giữ bậc / downgrade:** admin cấu hình (vd: đánh giá lại mỗi năm, không đạt ngưỡng → xuống 1 bậc).
- [ ] Mỗi bậc có **trạng thái on/off** — tắt bậc thì gộp vào bậc gần nhất.

*Đổi quà (redeem):*
- [ ] Admin tạo **catalog quà đổi**: dịch vụ miễn phí, sản phẩm, voucher giảm giá, upgrade dịch vụ.
- [ ] Mỗi phần quà có: tên, mô tả, ảnh, số điểm cần, số lượng (hạn mức hoặc vô hạn), hạn dùng, **on/off**.
- [ ] Khách đổi điểm trên app → nhận voucher/quyền lợi → dùng khi đặt lịch hoặc thanh toán (POS F4).
- [ ] Giới hạn: tối đa X điểm đổi / tháng (nếu admin muốn).
- [ ] Lịch sử đổi quà có audit trail.

*Trên app khách:*
- [ ] **Tab Loyalty / Thành viên:** điểm hiện tại, bậc, thanh tiến độ lên bậc tiếp, quyền lợi bậc hiện tại.
- [ ] **Lịch sử:** tích bao nhiêu (từ đâu), đổi bao nhiêu (lấy gì), còn lại bao nhiêu.
- [ ] **Catalog quà đổi:** xem + đổi ngay.
- [ ] Push thông báo: sắp lên bậc, điểm sắp hết hạn (nếu có expiry).

*Trên web admin:*
- [ ] Cấu hình toàn bộ: quy tắc tích, bậc, catalog quà, chính sách downgrade.
- [ ] Dashboard loyalty: phân bố khách theo bậc, tỉ lệ redemption, điểm phát hành vs sử dụng.
- [ ] Xuất báo cáo chi phí loyalty (giá trị quà đã đổi).

#### F50 — Operations Board: Bảng giám sát hành trình khách tại chi nhánh

> **Bảng giám sát realtime** (không phải nơi thao tác nghiệp vụ). Hiển thị toàn bộ khách trong ngày, mỗi khách là 1 card di chuyển qua 6 cột pipeline. QL chi nhánh nhìn bao quát, phát hiện tắc nghẽn, điều phối nhân sự. **Mọi thao tác nghiệp vụ chi tiết (tư vấn, ghi nhận DV, thanh toán) đều thực hiện tại Customer Detail (F5)** — board chỉ giữ 3 chức năng: **(1) theo dõi trạng thái**, **(2) chuyển trạng thái nhanh**, **(3) gán nhân viên**.

**User story:**
> Là **quản lý chi nhánh**, tôi muốn **nhìn thấy toàn bộ khách đang ở bước nào trong hành trình** (đã đặt → chờ phục vụ → tư vấn → đang làm → thanh toán → xong), để **kiểm soát vận hành, phát hiện tắc nghẽn, và điều phối nhân sự kịp thời**.

**Nguyên tắc thiết kế:**
> **Board = giám sát. Customer Detail = thao tác.** Click vào card trên board → navigate đến Customer Detail (F5), nơi tập trung toàn bộ nghiệp vụ cho lượt đến đó. Không nhúng form nghiệp vụ (tư vấn, chọn DV, chọn phòng/giường, thanh toán) vào board. Lý do: (1) mobile-first — nhân viên thao tác trên điện thoại, Customer Detail tối ưu cho mobile hơn Kanban; (2) single source of truth — tránh logic phân tán giữa board và Customer Detail; (3) board nhẹ = realtime mượt.

**Adaptation cho mobile (v3.2):**
> Kanban 6 cột **không khả thi trên màn hình điện thoại**. Board trên mobile dùng **list view + filter chips theo stage** (thay vì 6 cột ngang). Mỗi stage là 1 chip filter, tap chip → lọc cards theo stage. Section **"Cần xử lý"** nổi bật ở đầu (khách chờ lâu, chưa gán NV, quá giờ). Chi tiết: xem E40 (QL mobile), E10 (Lễ tân mobile).

**Web desktop — gộp vào trang Booking (v3.4):**
> Bỏ trang Operations Board riêng trên web desktop. Trang Booking (S03) thêm **view "Pipeline"** (toggle Calendar / Pipeline / Danh sách): stat cards theo trạng thái (click để filter), cards nhóm theo status, quick actions giữ nguyên. Lý do: (1) Lễ tân chỉ cần 1 màn hình booking xuyên suốt thay vì chuyển qua lại 2 trang; (2) mobile apps QL/Lễ tân đã đảm nhiệm operations monitoring realtime; (3) giảm context switching.

**Pipeline 6 bước:**

| Bước | Cột Kanban | Trên board: chỉ giám sát + gán | Nghiệp vụ chi tiết: tại Customer Detail (F5) |
|------|-----------|-------------------------------|---------------------------------------------|
| 1 | **Đã đặt** | Hiển thị booking đã confirm. Quick action: **Check-in** | — |
| 2 | **Chờ phục vụ** | Hiển thị thời gian chờ, cảnh báo. Quick action: **Gán TV** (chọn luôn hoặc hàng đợi), **Bỏ qua TV** | — |
| 3 | **Tư vấn** *(optional)* | Hiển thị TV đang phụ trách. Quick action: **Chốt xong** (chuyển trạng thái) | Form tư vấn, chọn DV, chốt chi phí → tại Customer Detail |
| 4 | **Đang làm** | Hiển thị KTV + timer còn lại, cảnh báo quá giờ. Quick action: **Hoàn thành DV** | Ghi nhận phòng/giường, checklist, vật tư → tại Customer Detail / App KTV (F6) |
| 5 | **Chờ thanh toán** | Hiển thị tổng tiền. Quick action: **Đã thanh toán** / **Trừ buổi** | Thanh toán thực tế → tại POS (F4) hoặc Customer Detail |
| 6 | **Hoàn thành** | Tóm tắt: thời gian, DV, tiền, rating | — |

**Acceptance criteria — Tổng quan board:**
- [ ] Mỗi chi nhánh có board riêng; QL chọn chi nhánh trên header.
- [ ] Board hiển thị **chỉ khách trong ngày hôm nay** (đã đặt + walk-in).
- [ ] Auto-refresh realtime (hoặc polling ngắn) — card tự chuyển cột khi trạng thái thay đổi.
- [ ] Thanh thống kê nhanh: tổng khách hôm nay, đang trong pipeline, thời gian chờ trung bình, KTV rảnh/tổng.
- [ ] **Click card → navigate đến Customer Detail** (`/customers/:id?visit=:visitId`) — không mở sheet nghiệp vụ trên board.

**Acceptance criteria — Card trên board (hiển thị):**
- [ ] Card: tên khách, membership tier, dịch vụ (tóm tắt), giờ hẹn.
- [ ] Nhân viên phụ trách: TV (khi đang tư vấn), KTV (khi đang làm).
- [ ] Thời gian: giờ hẹn, thời gian chờ (bước 2), timer còn lại (bước 4), giờ xong (bước 6).
- [ ] Cảnh báo: dị ứng (đỏ), quá giờ (đỏ), chờ lâu >10p (đỏ).
- [ ] Ghi chú (tối đa 2 dòng). Rating (chỉ cột Hoàn thành).

**Acceptance criteria — Quick actions trên board (chuyển trạng thái + gán):**
- [ ] **Bước 1 → 2:** Nút **"Check-in"** trên card → chuyển sang Chờ phục vụ.
- [ ] **Bước 2 → 3:** Dropdown **gán TV** (chọn TV đang rảnh) + nút **"Chuyển tư vấn"**. Hoặc nút **"Bỏ qua TV"** → chuyển thẳng Đang làm.
- [ ] **Bước 3 → 4:** Nút **"Chốt xong"** → chuyển sang Đang làm (chỉ khi TV đã chốt DV tại Customer Detail).
- [ ] **Bước 4 → 5:** Nút **"Hoàn thành DV"** → chuyển sang Chờ thanh toán.
- [ ] **Bước 5 → 6:** Nút **"Đã thanh toán"** hoặc **"Trừ buổi"** (liệu trình prepaid) → chuyển Hoàn thành.
- [ ] **Gán KTV:** QL có thể gán/đổi KTV trực tiếp trên board (dropdown trên card bước 2–4).
- [ ] **Hủy:** nút "Hủy" trên card bất kỳ bước → nhập lý do → card rời pipeline.
- [ ] Quick actions hiển thị dạng **icon button nhỏ** hoặc **context menu** trên card — không mở sheet/form.

**Acceptance criteria — Bước 6: Hoàn thành:**
- [ ] Card tóm tắt: tổng thời gian từ check-in đến xong, dịch vụ, tổng tiền, phương thức thanh toán, rating (nếu có).
- [ ] Cột hoàn thành chỉ hiển thị **3 khách gần nhất** + nút "Xem thêm".

**Nghiệp vụ chi tiết — tại Customer Detail (F5), KHÔNG trên board:**
> Các thao tác sau **không còn nằm trên Operations Board**. Nhân viên click card → navigate đến Customer Detail → thao tác tại section "Lượt đến đang diễn ra":
> - Form ghi nhận tư vấn (nội dung, chọn DV, chốt chi phí) — **bước 3**
> - Ghi nhận phòng/giường/ghế, checklist quy trình, vật tư tiêu hao — **bước 4**
> - Thanh toán / xuất hóa đơn — **bước 5** (liên kết POS F4)
> - Chụp ảnh trước/sau, ghi chú Beauty Profile — **bước 4** (KTV dùng App F6)

**Liên kết module:**
- Booking (F2): nguồn card cột "Đã đặt".
- Check-in & hàng đợi (F3): xử lý bước check-in.
- **Customer-360 (F5): trung tâm thao tác — mọi nghiệp vụ chi tiết cho lượt đến diễn ra tại đây.**
- Module tư vấn (F32): form tư vấn chạy trong Customer Detail.
- App KTV (F6): KTV thao tác trên mobile qua Customer Detail hoặc app riêng.
- POS (F4): thanh toán + hóa đơn (liên kết từ Customer Detail bước 5).
- Gói liệu trình (F11): kiểm tra dịch vụ thuộc gói → trừ buổi.
- Notification (F44): push khi khách check-in, chuyển bước, chờ lâu.
- HRM (F12): ghi nhận dịch vụ → tính KPI + hoa hồng.

**Edge cases:**
- Khách đổi dịch vụ giữa chừng (đang tư vấn hoặc đang làm) → TV/KTV cập nhật lại tại Customer Detail, board tự cập nhật.
- Khách bỏ về giữa chừng → nhân viên đánh dấu "Hủy" trên board → card rời pipeline, lý do được ghi lại.
- Khách vãng lai walk-in không booking → lễ tân tạo booking nhanh + check-in ngay → vào pipeline từ bước 2.
- Cùng lúc nhiều khách chờ tư vấn → tư vấn viên pick theo thứ tự hàng đợi (FIFO) hoặc QL chi nhánh ưu tiên.
- KTV thay giữa chừng (vd nghỉ giữa buổi) → QL gán KTV mới trên board, Customer Detail ghi nhận cả 2.
- Mất mạng → F9 offline-first, card vẫn chuyển bước được, đồng bộ khi có mạng.

#### F51 — Hạn mức booking tự động (Booking Capacity) *(v3.7)*

> Kiểm soát lượng booking tránh quá tải chi nhánh. Hạn mức **tự động tính** từ số KTV có ca (F22) + skill mapping (F7), không cần admin set cứng.

**User story:**
> Là **khách**, tôi muốn **nhìn thấy ngay khung giờ nào còn chỗ hay đã đầy** khi đặt lịch, **dạng trực quan như chọn suất xem phim**, để **không mất thời gian chọn giờ rồi bị báo hết chỗ**.

> Là **QL chi nhánh**, tôi muốn **hệ thống tự giới hạn booking theo năng lực nhân sự thực tế**, để **không bị quá tải vào giờ cao điểm, ảnh hưởng chất lượng dịch vụ**.

**Acceptance criteria:**

*Tính capacity (time-based):*
- [ ] Capacity tính theo **phút khả dụng**, không đếm đầu KTV. Công thức per slot (1 giờ) per nhóm DV:
  - **Tổng phút khả dụng** = số KTV có ca (từ roster F22) có skill nhóm DV đó (từ F7) × 60 phút.
  - **Phút đã đặt** = tổng thời lượng booking đã đặt chồng lên slot đó (DV 90p chồng 2 slot liên tiếp).
  - **Capacity còn lại** = tổng phút khả dụng − phút đã đặt.
  - **Hiển thị:** quy đổi thành "số khách ước lượng còn nhận được" = capacity còn lại ÷ thời lượng trung bình DV nhóm đó (làm tròn xuống).
- [ ] Tính **realtime** mỗi khi hiển thị slot: roster thay đổi (KTV nghỉ/đổi ca) → capacity cập nhật ngay.
- [ ] **Nhóm dịch vụ** (service group/category từ F45): mỗi nhóm tính capacity riêng. VD: Facial cần KTV da, Massage cần KTV massage — capacity mỗi nhóm phụ thuộc số KTV có skill tương ứng.
- [ ] **Combo đa nhóm:** khi khách chọn DV thuộc nhiều nhóm, **check từng nhóm riêng** — tất cả nhóm đều phải còn capacity thì slot mới khả dụng.
- [ ] DV kéo dài > 1 giờ (VD: 90p) → chiếm phút đã đặt ở **cả 2 slot liên tiếp** (giờ bắt đầu + giờ kế tiếp). DV < 1 giờ (VD: 30p) → 1 KTV phục vụ được 2 khách/slot, capacity phản ánh đúng.

*UI chọn giờ dạng "suất" (cinema-style) — thay thế calendar cũ:*
- [ ] **Date strip ngang:** hiển thị **7 ngày cùng lúc** (grid-cols-7), tổng **28 ngày** với nút prev/next phân trang. Mỗi ô: thứ viết tắt + số ngày (không hiện tháng). **Ngoại lệ:** ngày 1 hàng tháng hiển thị thêm "Th{n}" để đánh dấu đổi tháng. Hôm nay mặc định selected; khi không selected → **underline** số ngày (không dùng text "Nay").
- [ ] **Time grid:** khi chọn ngày → hiển thị **10 slot giờ** (8:00–17:00, interval 1 giờ), chia 2 nhóm **Sáng** (8–12) + **Chiều** (13–17). Mỗi slot là ô tappable.
- [ ] **Color-coding 3 mức** bằng **solid background** (không viền) dựa trên capacity còn lại:
  - 🟢 **Xanh (available):** còn ≥ 50% capacity → bg-emerald.
  - 🟡 **Vàng (filling):** còn 1–49% capacity → bg-amber.
  - ⚫ **Xám (full):** 0% capacity → bg-muted, **disabled** không chọn được.
- [ ] Mỗi slot hiển thị **text phụ** (VD: "Còn 3" hoặc "Hết") để khách biết rõ.
- [ ] Slot chọn được: tap → selected (bg-primary). Slot disabled: không tap được, text "Hết".
- [ ] **Giờ đã qua** trong ngày hôm nay: disabled, style mờ (không hiện capacity — đã qua rồi).
- [ ] Sau khi chọn slot → phần chọn KTV (tùy chọn) hiển thị bên dưới, chỉ gồm KTV trống tại slot đã chọn.

*Xem capacity trong Settings chi nhánh:*
- [ ] Tab **"Hạn mức booking"** trong S16 Settings → chọn chi nhánh + ngày → bảng grid hiển thị capacity/giờ/nhóm DV (read-only, tính tự động).
- [ ] Hiển thị: tổng KTV có ca, số booking đã đặt, capacity còn lại — per slot per nhóm DV.
- [ ] Mục đích: Admin/QL CN **theo dõi** năng lực phục vụ, phát hiện giờ cao điểm thiếu nhân sự → điều chỉnh roster (F22).

**Liên kết:**
- **F22 (Roster):** nguồn dữ liệu ca làm KTV → input tính capacity.
- **F7 (Skill mapping):** KTV nào làm được nhóm DV nào → phân bổ capacity theo nhóm.
- **F2 (Smart Booking):** booking wizard sử dụng capacity API để hiển thị slot + màu sắc.
- **F45 (Service catalog):** nhóm dịch vụ (category) là đơn vị tính capacity.
- **F26 (Waiting list):** khi slot hết capacity → gợi ý "Đăng ký chờ" (Phase 2).

#### F9 — Offline-first

**User story:**
> Là **lễ tân**, tôi muốn **vẫn check-in khách và thu tiền được khi mất internet tại chi nhánh**, để **không gián đoạn phục vụ chỉ vì hạ tầng mạng**.

**Acceptance criteria:**

*Phạm vi offline (Phase 1):*
- [ ] **POS + check-in vẫn hoạt động khi mất mạng** tại chi nhánh — 2 nghiệp vụ bắt buộc offline.
- [ ] **Booking read-only offline:** xem danh sách booking đã đặt hôm nay (đã sync trước đó), không tạo booking mới khi offline (cần check capacity realtime).
- [ ] **Customer profile read-only offline:** xem thông tin khách đã cache (tên, SĐT, dị ứng, ghi chú gần nhất). Không sửa Beauty Profile offline.

*Sync strategy:*
- [ ] Giao dịch offline được lưu vào **hàng đợi local** (queue) với timestamp + unique ID (UUID).
- [ ] Khi có mạng trở lại → **tự động đồng bộ** theo thứ tự FIFO, retry tối đa 3 lần nếu lỗi.
- [ ] **Idempotent sync:** dùng unique transaction ID — server reject nếu đã nhận → chống nhân đôi giao dịch.
- [ ] Hiển thị **trạng thái sync** cho lễ tân: badge "X giao dịch chờ đồng bộ", trạng thái (đang sync / lỗi / hoàn thành).
- [ ] **Conflict resolution:** nếu 2 thiết bị cùng sửa 1 record offline → **last-write-wins** cho dữ liệu không tài chính; **manual resolve** cho giao dịch tiền (hiện cảnh báo cho QL CN).

*PC chi nhánh (node đồng bộ):*
- [ ] 1 PC/chi nhánh chạy **service nền** đóng vai local sync hub: cache dữ liệu ngày (booking, khách, dịch vụ, giá), nhận giao dịch offline từ app nhân viên qua LAN, đẩy lên server khi có internet.
- [ ] PC cũng đóng vai **hub in ấn**: nhận lệnh in hóa đơn/phiếu từ app nhân viên qua LAN → in ra máy in/két tiền.
- [ ] Phần mềm PC: **web app chạy trên browser** (không cài native), auto-start khi bật máy, dashboard đơn giản hiển thị trạng thái sync + hàng đợi in.

*Giới hạn offline:*
- [ ] Không tạo booking mới offline (cần capacity check realtime).
- [ ] Không duyệt hoàn/hủy offline (cần QL approve online).
- [ ] Thời gian offline tối đa khuyến nghị: **4 giờ** — sau đó cảnh báo lễ tân ưu tiên khôi phục mạng.

---

## 3. Yêu cầu phi chức năng

### 3.1. Performance
- Đặt lịch / check-in: phản hồi < **2s** ở điều kiện mạng bình thường.
- Chịu tải cao điểm cuối tuần/lễ (nhiều chi nhánh đồng thời) không khóa lẫn nhau.

### 3.2. Offline & độ tin cậy
- **Offline-first** cho nghiệp vụ tại chi nhánh (F9); mất mạng vẫn phục vụ & thu tiền được.
- Đồng bộ idempotent (chống nhân đôi giao dịch khi mạng chập chờn).

### 3.3. Security & phân quyền
- Đăng nhập khách bằng SĐT/OTP; nhân sự có tài khoản phân vai (mục 2.1).
- **RBAC động**: permission key + data scope, không hardcode role name. Admin tenant tự tạo/sửa vai trò.
- **Cô lập dữ liệu tenant** (schema-per-tenant): tenant A không bao giờ truy cập dữ liệu tenant B, kể cả lỗi code.
- **2 lớp gate:** Entitlement (gói SaaS, 402) → RBAC (quyền user, 403).
- Dữ liệu khách (ảnh, hồ sơ) mã hóa khi lưu & truyền; HTTPS bắt buộc.
- Nhật ký thao tác (audit) cho các hành động nhạy cảm (sửa hóa đơn, chỉnh lương, impersonate).

### 3.4. Compatibility (Platform)
- **App khách:** iOS + Android (điện thoại).
- **App nhân viên:** iOS + Android (điện thoại) — 1 app duy nhất, phân quyền role. Hỗ trợ chế độ tablet cho lễ tân POS.
- **PC chi nhánh:** chạy nền (node đồng bộ + in ấn) — không yêu cầu nhân viên tương tác trực tiếp.
- **Web admin:** trình duyệt (Chrome, Safari, Firefox) trên desktop/laptop — cho HQ + QL CN + Marketing.
- **Web platform admin:** trình duyệt — cho super-admin SaaS.

### 3.5. Tuân thủ & pháp lý
- Xuất **hóa đơn điện tử** theo quy định VN (qua nhà cung cấp bên thứ 3).
- Thiết kế dữ liệu/hồ sơ số sẵn sàng cho khả năng "chăm sóc sắc đẹp" bị đưa vào **diện kinh doanh có điều kiện** (cảnh báo trong `thi-truong-*.md`) — chuỗi bài bản sẽ hưởng lợi khi sàng lọc.

### 3.6. Ngôn ngữ
- Tiếng Việt (giai đoạn đầu).

---

## 4. Giao diện & thiết bị

> **Triết lý: đơn giản, gọn, mobile-first.** Ở chi nhánh, nhân viên dùng **điện thoại** là chính — không bắt buộc ngồi trước PC. PC chi nhánh chạy nền (node đồng bộ + in ấn), nhân viên không cần tương tác thường xuyên.

### 4.0. Quy tắc UX chung

#### 4.0.1. Right Sheet (slide-over) — thay vì page riêng cho CRUD

> **Nguyên tắc:** người dùng **không bao giờ rời khỏi danh sách/dashboard** khi thêm mới, cập nhật, hoặc xem chi tiết một bản ghi. Mọi thao tác CRUD mở dạng **right sheet** (panel trượt từ bên phải), giữ nguyên ngữ cảnh phía sau.

**Khi nào dùng Right Sheet (mặc định):**

| Thao tác | Ví dụ | Giao diện |
|----------|-------|-----------|
| **Thêm mới** (Create) | Thêm khách, thêm dịch vụ, thêm nhân viên, tạo booking, tạo phiếu nhập kho | Right sheet chứa form — submit xong đóng sheet, danh sách tự refresh |
| **Cập nhật** (Update) | Sửa thông tin khách, sửa giá dịch vụ, sửa ca làm | Right sheet chứa form (pre-filled) — giống thêm mới nhưng có data |
| **Xem chi tiết** (Read) | Click 1 booking, click 1 khách, click 1 phiếu nhập kho | Right sheet hiển thị thông tin chi tiết + actions (sửa, xóa, chuyển trạng thái) |
| **Cấu hình nhanh** | Cấu hình custom field, on/off dịch vụ, chỉnh checklist | Right sheet chứa form cấu hình |
| **Xác nhận hành động** | Duyệt nghỉ phép, duyệt hoàn/hủy, duyệt đối soát | Dialog (nhẹ hơn sheet) hoặc right sheet nếu cần nhập thông tin |

**Khi nào dùng Page riêng (ngoại lệ):**

| Loại màn hình | Ví dụ | Lý do |
|---------------|-------|-------|
| **Dashboard / báo cáo** | Dashboard ngày, BI đa chi nhánh, báo cáo doanh thu | Cần toàn bộ không gian cho chart + KPI |
| **Flow nhiều bước** | Đặt lịch đa dịch vụ (F2), tạo gói liệu trình phức tạp | Wizard nhiều step, cần full-screen |
| **Builder / cấu hình phức tạp** | Automation flow builder (F48), xếp ca tuần (F22) | Cần kéo thả / timeline / canvas |
| **POS thanh toán** | Màn hình POS lễ tân (F4) | Full-screen chuyên dụng cho tablet |
| **Danh sách chính** | Danh sách khách, danh sách booking, danh sách nhân viên | Là page gốc — sheet mở từ đây |

**Hành vi Right Sheet:**

- **Desktop (web admin):** panel trượt từ **bên phải**, chiều rộng ~40–60% viewport (tùy nội dung), có overlay mờ phía sau.
- **Mobile (app nhân viên):** sheet trượt từ **dưới lên** (bottom sheet) hoặc **full-screen sheet** với nút X đóng ở góc.
- **Nested sheet:** đang xem chi tiết khách → bấm "Thêm booking" → sheet booking mở **chồng lên** (đẩy sheet cũ sang trái hoặc thu nhỏ). Tối đa **2 lớp lồng** — sâu hơn thì chuyển sang page riêng.
- **Đóng sheet:** click overlay / nút X / Escape / swipe down (mobile). Nếu form có thay đổi chưa lưu → hiện dialog xác nhận.
- **URL không đổi** khi mở sheet (không thêm `/edit/:id` vào URL) — giữ trải nghiệm "vẫn ở danh sách". Ngoại lệ: nếu cần share link chi tiết → dùng query param `?detail=:id` để deep-link vào sheet.
- **Sau khi submit:** sheet đóng, danh sách phía sau **tự cập nhật** (optimistic update hoặc refetch), hiện toast xác nhận.

**Ví dụ cụ thể trong SpaBase:**

```
Danh sách khách (page) → click 1 khách → [Right Sheet: Chi tiết khách + Beauty Profile + lịch sử]
                                            → bấm "Thêm booking" → [Nested Sheet: Form booking nhanh]
                                            → bấm "Sửa hồ sơ" → [Right Sheet: Form chỉnh thông tin]

Danh sách dịch vụ (page) → bấm "Thêm dịch vụ" → [Right Sheet: Form tạo dịch vụ mới]
                          → click 1 dịch vụ → [Right Sheet: Chi tiết + sửa giá + on/off + checklist]

Cấu hình KPI (page) → click 1 bậc thưởng → [Right Sheet: Form sửa ngưỡng + % hoa hồng]

Dashboard ngày (PAGE RIÊNG — không sheet, cần full-screen cho timeline + KPI)
POS thanh toán (PAGE RIÊNG — full-screen tablet)
Automation flow builder (PAGE RIÊNG — cần canvas kéo thả)
```

> **Quy tắc vàng:** nếu phân vân giữa sheet và page → **mặc định chọn sheet**. Chỉ dùng page riêng khi có lý do rõ ràng (full-screen, flow nhiều bước, builder).

#### 4.0.2. Soft-delete — Xóa mềm mặc định

> **Mọi entity đều xóa mềm** (soft-delete). Không xóa cứng trừ data tạm/log hết hạn.

- **Xóa:** nút "Xóa" trong chi tiết (right sheet) hoặc action menu trên row → **AlertDialog** xác nhận (tên bản ghi + cảnh báo) → backend `SET deleted_at = NOW()`, KHÔNG `DELETE FROM`.
- **Ẩn tự động:** bản ghi đã xóa tự ẩn khỏi danh sách mặc định (`WHERE deleted_at IS NULL`).
- **Xem đã xóa:** Admin có tab/filter "Đã xóa" trong các danh sách chính.
- **Khôi phục:** nút "Khôi phục" trong tab "Đã xóa" → `SET deleted_at = NULL` → bản ghi quay lại danh sách.
- **Xóa vĩnh viễn:** chỉ qua cron/retention policy hoặc admin action đặc biệt, không expose cho user thường.
- **Cột DB chuẩn:** mọi bảng có `created_at`, `updated_at`, `deleted_at TIMESTAMPTZ DEFAULT NULL`.

#### 4.0.3. Branch Context — Phạm vi chi nhánh

> **Nguyên tắc:** dữ liệu trong SpaBase tổ chức theo **Tenant → Chi nhánh**. Trên web admin và app nhân viên, người dùng luôn thao tác trong **ngữ cảnh 1 chi nhánh cụ thể** (hoặc "Tất cả" cho admin HQ).

**Global branch selector (web admin):**
- **Vị trí:** dropdown trên **top-nav**, bên trái nhóm navigation, luôn hiển thị.
- **Chọn 1 lần** → áp dụng cho **mọi trang** (booking, khách hàng, dịch vụ, tồn kho, POS, báo cáo...) cho đến khi đổi.
- **Lưu trạng thái:** nhớ chi nhánh đã chọn (localStorage) — F5/refresh/đổi trang không mất.
- **Tùy chọn:** "Tất cả chi nhánh" (chỉ dành cho role có data scope = `all`: Admin HQ, Sếp) — xem tổng hợp.
- **Auto-set:** role QL chi nhánh / lễ tân / KTV tự gán chi nhánh mặc định (chi nhánh mình); admin có thể đổi.

**Phạm vi dữ liệu theo chi nhánh:**

| Entity | Scope | Ghi chú |
|--------|-------|---------|
| Booking | Branch | Booking thuộc chi nhánh nơi dịch vụ diễn ra; cross-branch booking hiển thị ở CN đích |
| Khách hàng | Tenant-wide | Khách đi CN nào cũng được, không gắn cố định; hệ thống ghi nhận **"CN hay đến nhất"** (tính từ lịch sử) |
| Dịch vụ (catalog) | Tenant-wide | Danh mục dịch vụ dùng chung; **giá có thể khác theo CN** (bảng giá per-branch); **bật/tắt dịch vụ theo CN** (CN nhỏ không cung cấp hết DV) |
| Sản phẩm (catalog) | Tenant-wide | Catalog chung; **tồn kho theo CN** (F47) |
| Tồn kho | Branch | Mỗi CN có số tồn riêng |
| POS / ca làm | Branch | Theo CN đang chọn |
| Nhân viên | Branch (primary) | Nhân viên gắn CN chính; có thể làm ca ở CN khác (cross-branch shift) |
| Báo cáo | Branch hoặc All | Filter theo CN đang chọn; "Tất cả" = tổng hợp toàn tenant |

**App nhân viên (mobile):**
- Chi nhánh **tự detect** theo tài khoản nhân viên → không cần chọn thủ công (1 nhân viên thường chỉ làm ở 1 CN/ngày).
- Nếu nhân viên có ca ở CN khác → app hiển thị banner "Hôm nay bạn làm tại [CN X]" và chuyển context tự động.

**App khách:**
- Khi đặt lịch: khách **chọn chi nhánh** (cross-branch F2).
- Các trang khác (hồ sơ, gói, lịch sử): hiển thị **toàn bộ** (không filter theo CN).

#### 4.0.4. Quy tắc UX khác

- Áp dụng cho cả **web admin** (desktop) và **app nhân viên** (mobile).
- **Mọi danh sách** phải có: search text + filter (ẩn mặc định) + phân trang (20 items/trang mặc định).
- **Toast notification** cho mọi action thành công/thất bại (không dùng alert).

### 4.1. Ứng dụng / màn hình

| # | App/Màn | Người dùng | Thiết bị | Ghi chú |
|---|---------|-----------|----------|---------|
| A1 | **App khách** | Khách | Điện thoại | Đặt lịch, hồ sơ, gói, ví, đánh giá |
| A2 | **App nhân viên** (1 app, phân quyền role) | KTV, Lễ tân, Tư vấn viên, Telesale, QL CN | Điện thoại | Mỗi role thấy dashboard + chức năng khác nhau; POS có responsive phone mode (simplified) + tablet mode (full, trải nghiệm tối ưu nhưng không bắt buộc) |
| A3 | **Web admin** | QL CN, Admin/Sếp HQ, Marketing | Desktop/Laptop browser | Báo cáo, cấu hình, campaign; phân quyền role + chi nhánh |
| A4 | **Web platform admin** | Platform Admin (super-admin SaaS) | Desktop browser | Quản lý tenant, gói, billing — tách hoàn toàn khỏi tenant |
| A5 | PC chi nhánh (headless) | — (chạy nền) | 1 PC/chi nhánh | Node đồng bộ offline + hub in hóa đơn/kết nối máy in-két; ít tương tác trực tiếp |
| A6 | (Tùy chọn) Màn hình hàng đợi | Hiển thị tại cửa hàng | Màn hình/tablet gắn tường | Sau |

> **Gộp app nhân viên:** thay vì app KTV riêng, app lễ tân riêng... → **1 app duy nhất**, đăng nhập bằng tài khoản nhân viên → hệ thống hiển thị giao diện theo role. Giảm chi phí phát triển + bảo trì, nhân viên chỉ cần cài 1 app.

### 4.2. User flow chính (1 lượt khách)

**2 nơi, 2 vai trò:**
- **Operations Board (F50):** QL chi nhánh **giám sát** pipeline + **chuyển trạng thái** + **gán nhân viên**. Không thao tác nghiệp vụ chi tiết.
- **Customer Detail (F5):** nhân viên (TV, KTV, lễ tân) **thao tác nghiệp vụ** — tư vấn, ghi nhận DV, thanh toán. Tất cả tại 1 chỗ: section "Lượt đến đang diễn ra".

```
Booking (F2: app/telesale/walk-in)
  → Khách đến chi nhánh
  → [Board F50] QL/Lễ tân check-in → gán TV
  → [Customer Detail F5] TV mở hồ sơ khách → form tư vấn, chọn DV, chốt chi phí
    ↳ Tái khám/dịch vụ đã chốt sẵn → bỏ qua tư vấn
  → [Customer Detail F5] KTV mở hồ sơ khách → xem Beauty Profile, bắt đầu DV, ghi nhận phòng/giường
    → Phân thợ theo kỹ năng (F7)
  → [Customer Detail F5 → POS F4] Thanh toán + e-invoice
    ↳ Dịch vụ trong gói liệu trình (F11) → trừ buổi, bỏ qua thanh toán
  → Hoàn thành → khách đánh giá
  → Hoa hồng KTV cộng realtime (F12) → nhắc chu kỳ (F13/F16) → doanh thu đẩy kế toán (F10)
```

**Operations Board (F50)** hiển thị toàn bộ flow dạng Kanban 6 cột. QL chi nhánh nhìn tổng quan. Click card → navigate đến **Customer Detail (F5)** để thao tác nghiệp vụ.

### 4.3. Design reference
- *(Chờ khách cung cấp Figma/mockup — hiện chưa có.)*

---

## 5. Dữ liệu

### 5.1. Entity chính

| Entity | Mô tả | Thuộc tính chính |
|--------|-------|------------------|
| **Tenant** | Chuỗi spa đăng ký SaaS | id, slug, tên, gói, trạng thái (trial/active/suspended), schema name |
| Khách | Người dùng dịch vụ (thuộc tenant) | id, **code (KH-XXXX)**, SĐT, hồ sơ, ví, điểm loyalty, **primary_branch_id** (CN hay đến nhất — auto-calculated), custom_field_values |
| Beauty Profile | Hồ sơ da/tóc + ảnh + công thức | tình trạng, dị ứng, ảnh trước/sau, liệu trình |
| Lịch tái khám | Hẹn tái khám sau dịch vụ | ngày hẹn, ghi chú, dịch vụ, KTV, nhân viên tạo, liên kết booking, trạng thái nhắc hẹn |
| Nhân sự | KTV/lễ tân/telesale/quản lý/admin | id, vai trò, kỹ năng, chi nhánh |
| Chi nhánh | Điểm vận hành | id, địa chỉ, nguồn lực |
| Dịch vụ | Dịch vụ lẻ | id, loại, thời lượng ước lượng, **giá mặc định** + bảng giá per-branch, **on/off per-branch** |
| Gói liệu trình | Nhiều buổi trả trước | số buổi, hạn dùng, doanh thu ghi nhận theo buổi |
| Nguồn lực | Phòng/giường/thiết bị | id, loại, lịch bận |
| Booking | Lịch hẹn | khách, chuỗi dịch vụ, thợ+phòng+thiết bị, thời lượng, **source** (nguồn booking), campaign_id (nullable), chi nhánh, custom_field_values |
| Booking Source | Nguồn booking (preset + custom) | id, tên, icon, loại (preset/custom), on/off, tenant_id |
| Booking Capacity *(computed)* | Hạn mức booking/giờ/nhóm DV — **không lưu DB**, tính realtime từ roster + skill + bookings | branch_id, date, hour (8–17), service_group_id → { total_ktv, booked, remaining } |
| Hóa đơn/Order | Thanh toán | dịch vụ, sản phẩm, VAT, hình thức, e-invoice |
| **Vật tư (Supply)** | Vật tư tiêu hao dùng trong DV | id, SKU, tên, đơn vị (ml/g/miếng), nhóm vật tư, NCC, giá nhập, on/off |
| **Sản phẩm bán lẻ (Product)** | Mỹ phẩm/SP bán cho khách | id, SKU, tên, đơn vị (chai/hộp), nhóm SP, NCC, giá nhập, **giá bán**, on/off |
| Định mức tiêu hao | Lượng vật tư cần per DV | supply_id, service_id, số lượng, đơn vị |
| Tồn kho vật tư (supply_inventory) | Số lượng vật tư per chi nhánh | supply_id, branch_id, quantity, threshold |
| Tồn kho SP bán (product_inventory) | Số lượng SP bán per chi nhánh | product_id, branch_id, quantity, threshold |
| Nhà cung cấp | Đối tác cung ứng (vật tư + SP bán) | id, tên, liên hệ, link tới supplies + products |
| Phiếu nhập hàng (purchase_order) | Nhập kho từ NCC | type (supply/product), NCC, items, confirm → cộng tồn |
| Phiếu chuyển kho (stock_transfer) | Chuyển kho CN→CN | type (supply/product), CN xuất, CN nhận, xác nhận 2 đầu |
| Phiếu kiểm kê (stock_check) | Kiểm kho thực đếm | type (supply/product), CN, items, chênh lệch, lý do |
| Rating | Đánh giá sau dịch vụ | điểm, gắn KTV → thu nhập |
| Loyalty Point | Điểm tích lũy khách | khách, điểm hiện tại, bậc, lịch sử tích/đổi |
| Loyalty Tier | Cấp bậc thành viên | tên bậc, ngưỡng, quyền lợi, on/off |
| Reward | Phần quà đổi điểm | tên, loại (dịch vụ/sản phẩm/voucher), điểm cần, on/off |
| Automation Flow | Flow chăm sóc tự động | trigger, điều kiện, hành động, trạng thái on/off |
| Payroll/Commission | Thu nhập thợ | realtime theo doanh số + rating |
| Visit (lượt đến) | 1 hành trình khách tại CN trong ngày | id, khách, chi nhánh, ngày, booking_id, trạng thái pipeline (booked→checkin→consultation→in_service→pending_checkout→completed), thời gian từng bước |
| Consultation log | Ghi nhận tư vấn | visit_id, tư vấn viên, nội dung text, audio_url, dịch vụ đã chốt, tổng chi phí |
| Service execution | Ghi nhận thực hiện DV | visit_id, dịch vụ, KTV, phòng, giường/ghế, thời gian bắt đầu/kết thúc |

### 5.2. Data flow
- Mỗi lượt khách sinh event → cập nhật hồ sơ, hoa hồng, báo cáo (vòng khép kín kiểu 30Shine).
- Dữ liệu doanh thu/hóa đơn → **đẩy API sang phần mềm kế toán bên thứ 3** (F10).
- Dữ liệu offline tại chi nhánh → đồng bộ về trung tâm khi có mạng (F9).

### 5.3. Data retention
- **Hồ sơ khách, ảnh, Beauty Profile:** giữ suốt vòng đời khách (không tự động xóa khi khách ngừng hoạt động).
- **Log giao dịch / hóa đơn:** giữ tối thiểu theo quy định kế toán/thuế VN (hiện hành: 10 năm).
- **Dữ liệu tenant bị suspended:** *(chưa chốt — giữ open question nếu cần).*

---

## 6. Tích hợp

| Service | Mục đích | Bắt buộc? |
|---------|----------|-----------|
| Nhà cung cấp **hóa đơn điện tử** | Xuất e-invoice theo luật VN | Có |
| **Phần mềm kế toán bên thứ 3** (qua API) | Nhận dữ liệu doanh thu/hóa đơn/công nợ | Có |
| Cổng thanh toán / máy POS (thẻ, QR) | Thu tiền tại quầy | Có |
| **Stringee** | Cuộc gọi telesale (click-to-call, ghi âm, log) | Có (Phase 2, F31) |
| Zalo/SMS/Push | Nhắc lịch, chăm sóc chu kỳ | Nên có (Phase 2) |
| AI soi da / vision | Hỗ trợ tư vấn (tư vấn viên) | Nice-to-have (Phase 2–3) |

> **Nguyên tắc:** phần mềm kế toán **tách rời**, nhưng **luồng dữ liệu không được tách** — bắt buộc có cổng API đồng bộ để tránh lệch số vận hành ↔ kế toán.

---

## 7. Platform mong muốn

> **Nguyên tắc: 1 nền tảng SaaS, mobile-first tại chi nhánh, desktop ở HQ.**

| Platform | Cần? | Ghi chú |
|----------|------|---------|
| **App khách** (iOS+Android) | ✅ | Đặt lịch, hồ sơ, gói, ví — app riêng cho khách cuối |
| **App nhân viên** (iOS+Android) | ✅ | **1 app duy nhất**, phân quyền role: KTV, lễ tân, tư vấn, telesale, QL CN. Hỗ trợ chế độ tablet cho lễ tân POS |
| PC chi nhánh (headless) | ✅ | **1 PC/chi nhánh**: node đồng bộ offline + hub in hóa đơn/máy in-két. Chạy nền, nhân viên ít tương tác |
| **Web admin** | ✅ | HQ + QL CN: báo cáo, cấu hình, campaign. Phân quyền role+chi nhánh. Truy cập từ desktop/laptop browser |
| **Web platform admin** | ✅ | Super-admin SaaS: quản lý tenant/gói/billing. Tách bề mặt đăng nhập (`admin.spabase.vn`) |
| Backend/API | ✅ | Luôn cần |
| Màn hình hàng đợi (IoT) | ⏭️ | Tùy chọn, sau |

> **So với spec cũ:** gộp "App KTV" + "App lễ tân" + "App tư vấn" + "App telesale" thành **1 app nhân viên** — giảm chi phí dev/bảo trì, nhân viên chỉ cài 1 app, hệ thống tự hiển thị đúng giao diện theo role.
>
> Tech stack cụ thể do **Tech Lead** quyết (ngoài phạm vi BA). Đề xuất: kiến trúc **modular monolith** (Node.js + PostgreSQL + Redis), đủ cho quy mô spa vừa nhỏ nhiều tenant, dễ scale sau khi cần.

---

## 8. Kế hoạch phase (đề xuất — PO/Tech Lead điều chỉnh)

### Phase 1 — MVP (3 chi nhánh)
**Mục tiêu:** vận hành được 1 lượt khách trọn vòng trên app, không cần phần mềm desktop.
**Features:** F1–F9, F11 core *(gói liệu trình: catalog, bán gói, trừ buổi, tracking, hủy/hoàn — không bao gồm ví trả trước)*, F14 (tồn kho+nhập hàng), F21 (bán SP retail tại POS+app), F22–F24, F28, F40 basic *(custom fields engine cho F5 demographics + F2 booking fields)*, F44–F47, F50–F51 (Booking + cross-branch, check-in/queue + dependency mở ca, POS+e-invoice, Customer-360+consent+rating/feedback, app KTV+Beauty Profile+upsell+nghỉ phép+thống kê ngày, mapping thợ, web admin+CRUD CN/nhân viên, offline, shift roster, mở ca+đóng ca, hoàn/hủy/refund, walk-in, notification center, danh mục dịch vụ+bảng giá, **vật tư tiêu hao + SP bán lẻ: 2 entity riêng, tồn kho per CN, nhập hàng, chuyển kho, kiểm kê, NCC**, operations pipeline, booking capacity).

**Thay đổi so với v3.8:**
- **F10 (API kế toán):** hạ xuống **Should** — Phase 1 chuẩn bị data export layer generic; tích hợp cụ thể khi chốt provider kế toán + e-invoice (open question).
- **F11 core kéo lên Phase 1:** pipeline F50 bước 5 cần "Trừ buổi", POS cần badge gói, gói liệu trình là mô hình doanh thu cốt lõi.
- **F40 basic kéo lên Phase 1:** F5 demographics + F2 custom fields phụ thuộc engine custom fields.
- **KTV app Phase 1:** thống kê ngày đơn giản (số khách, DV), chưa có KPI/hoa hồng realtime (→ Phase 2 F12).

### Phase 2 — Chuẩn hóa vận hành & giữ khách
**Features:** F10 *(tích hợp API kế toán + e-invoice cụ thể — khi đã chốt provider)*, F11 ví *(ví trả trước: nạp tiền, thanh toán bằng ví)*, F12 (HRM/KPI/hoa hồng), F13 (nhắc lịch), F15 (vệ sinh/QR), F16 (CRM phân khúc), F25 (voucher), F26 (waiting list), F27 (referral), F29 (campaign/ROI), F30 (broadcast), F31 (pipeline telesale), F32 (module tư vấn), F33 (KPI telesale+tư vấn), F43 (custom form), **F48 (automation flow)**, **F49 (loyalty: điểm+bậc+đổi quà)**.

### SaaS — Chạy song song Phase 1–2
**Mục tiêu:** chuyển nền tảng từ single-tenant → SaaS multi-tenant, phục vụ nhiều chuỗi spa.
**Features:** F34–F39 (tenant management, provisioning, gói+entitlement, billing, cô lập dữ liệu, subdomain), F40 advanced *(preset management, clone khi provisioning — engine cơ bản đã ở Phase 1)*, F41 (custom workflow), F42 (custom checklist).
**Cách triển khai:** 6 stage tăng dần (xem §11.6), mỗi stage giữ test xanh, không phá feature đang chạy.

### Phase 3 — Dữ liệu & tối ưu
**Features:** F18 (BI đa chi nhánh), F19 (demand forecast), F20 (AI recommendation/vision nâng cao).

> **Timeline:** khách **cập nhật sau** (Open questions).

---

## 9. Rủi ro & giả định

### 9.1. Rủi ro
| Rủi ro | Impact | Mitigation |
|--------|--------|------------|
| Spa nữ **khó chuẩn hóa** (dịch vụ dài, đa nguồn lực) → Booking phức tạp | Cao | Đầu tư kỹ F2; làm thời lượng động, không ép slot cứng |
| **Offline sync** làm ẩu → lệch số/trùng giao dịch | Cao | Thiết kế idempotent + node đồng bộ tại PC chi nhánh ngay từ đầu |
| Lệch số **vận hành ↔ kế toán** do tách phần mềm | Cao | Bắt buộc cổng API đồng bộ (F10), đối soát định kỳ |
| Kỳ vọng "AI thay người" quá mức | Trung bình | AI chỉ **hỗ trợ** tư vấn; chốt gói giá cao vẫn cần telesale (người) |
| Công nghệ **không cải thiện biên lợi nhuận** ngay | Trung bình | Đặt KPI đúng: công suất ghế, tỉ lệ quay lại, không kỳ vọng cắt chi phí lõi |
| Pháp lý siết "kinh doanh có điều kiện" với spa | Trung bình | Chuẩn hóa hồ sơ số sớm; chuỗi bài bản hưởng lợi khi sàng lọc |
| **SaaS: rò rỉ dữ liệu giữa tenant** | Rất cao | Schema-per-tenant + test isolation nghiêm ngặt; ESLint rule cấm query trực tiếp cross-schema |
| **SaaS: tenant provisioning lỗi giữa chừng** | Cao | Provisioning idempotent + rollback; mỗi bước ghi log, retry được |
| **Mobile-first: offline sync phức tạp trên điện thoại** | Cao | Thiết kế sync idempotent; PC chi nhánh làm hub đồng bộ trung gian giảm tải cho app |

### 9.2. Giả định (cần khách confirm)
- Mỗi chi nhánh có **1 PC** làm web admin chi nhánh + hub in ấn + node đồng bộ offline *(khách đã OK giả định này)*.
- Dịch vụ **không xâm lấn** hoàn toàn (không tiêm/laser y khoa) → không cần giấy phép phòng khám/bác sĩ.
- Danh mục dịch vụ theo **đề xuất BA** (xem Glossary/dưới), bổ sung sau.

### 9.3. Phụ thuộc
- Cần **tài khoản/nhà cung cấp hóa đơn điện tử** và **phần mềm kế toán** có API từ phía khách.
- Cần **danh mục dịch vụ + bảng giá + định mức thời lượng** thực tế để cấu hình Booking.
- Cần **Figma/mockup** trước khi code FE.

---

## 10. Open questions (chưa chốt)

- [x] ~~**Danh mục dịch vụ chính** cụ thể + thời lượng + giá.~~ → Đã chốt v2.5: seed 7–10 dịch vụ spa tiêu chuẩn (tên, giá, thời lượng) khi khởi tạo tenant; tenant tùy chỉnh sau.
- [ ] **Timeline** mong muốn cho Phase 1 (3 chi nhánh).
- [ ] Phần mềm **kế toán** nào (để biết API)? → **⚠️ Blocking F10:** không thể thiết kế API tích hợp cụ thể khi chưa biết target. F10 hạ xuống Should Phase 1 (generic export layer); tích hợp thực tế đẩy Phase 2 khi chốt.
- [ ] Nhà cung cấp **hóa đơn điện tử** nào? → **⚠️ Blocking F4 e-invoice:** POS Phase 1 cần xuất hóa đơn điện tử (yêu cầu pháp lý), nhưng chưa biết provider. **Cần chốt sớm** — hoặc tạm xuất PDF/in giấy Phase 1, bổ sung e-invoice khi có provider.
- [x] ~~Chính sách **ví trả trước / gói liệu trình**.~~ → Đã chốt v2.5: cấu hình theo từng tenant, cập nhật sau chi tiết.
- [x] ~~**Data retention** cho ảnh & hồ sơ khách.~~ → Đã chốt v2.4
- [x] ~~Telesale: in-house hay thuê ngoài?~~ → Đã chốt v2.5: in-house, tích hợp Stringee API cho cuộc gọi.
- [x] ~~**Chính sách hủy lịch** (F24).~~ → Đã chốt v2.5: cấu hình theo từng tenant; seed giá trị mặc định khi khởi tạo tenant.
- [x] ~~**Chính sách hoàn liệu trình** (F24).~~ → Đã chốt v2.5: hỗ trợ cả 2 cách (giá lẻ + công thức khác), cấu hình theo từng tenant.
- [x] ~~**Bậc thưởng KPI** (F12): cụ thể bao nhiêu bậc, ngưỡng % và % hoa hồng tương ứng?~~ → Đã chốt v2.4: admin tenant tự cấu hình
- [x] ~~**Hoa hồng dịch vụ** (F12): % hoa hồng cụ thể cho từng loại dịch vụ (facial, massage, combo...)?~~ → Đã chốt v2.4: admin tenant tự cấu hình
- [x] ~~**KPI team** (F12): thưởng team dạng gì (thưởng tiền cố định, % thêm cho mỗi người, hay khác)?~~ → Đã chốt v2.4: admin tenant tự cấu hình

### Đã chốt (v1.1)
- ✅ **Giá theo chi nhánh:** mỗi chi nhánh có bảng giá riêng (cập nhật vào F2).
- ✅ **Booking cross-branch:** khách đặt lịch bất kỳ chi nhánh nào (cập nhật vào F2).
- ✅ **Consent chụp ảnh:** flow riêng, ký đồng ý điện tử, rút consent bất kỳ lúc nào (cập nhật vào F5).

### Đã chốt (v2.4)
- ✅ **Data retention:** giữ suốt vòng đời khách (ảnh, hồ sơ, Beauty Profile); log giao dịch/hóa đơn giữ theo quy định kế toán/thuế VN. Cập nhật vào §5.3.
- ✅ **KPI + hoa hồng + bậc thưởng (F12):** toàn bộ là **cấu hình linh động theo từng tenant** — admin tenant tự thiết lập số bậc, ngưỡng, % hoa hồng theo loại dịch vụ, công thức thưởng team. Hệ thống không hardcode con số, chỉ cung cấp engine cấu hình.

### Đã chốt (v2.5)
- ✅ **Danh mục dịch vụ:** seed 7–10 dịch vụ spa tiêu chuẩn (tên, giá, thời lượng) khi provisioning tenant. Tenant tùy chỉnh sau. Cập nhật vào F45 + §11.3.
- ✅ **Ví trả trước / gói liệu trình:** chính sách cấu hình theo từng tenant (chi tiết cập nhật sau).
- ✅ **Telesale:** in-house. Tích hợp **Stringee API** cho cuộc gọi. Cập nhật vào F31 + §6.
- ✅ **Chính sách hủy lịch (F24):** cấu hình theo tenant; hệ thống seed giá trị mặc định khi khởi tạo.
- ✅ **Chính sách hoàn liệu trình (F24):** hỗ trợ cả 2 công thức (tính theo giá lẻ + công thức tùy chỉnh), cấu hình theo tenant.

---

## 11. SaaS Multi-tenant (F34–F39)

> Chi tiết quyết định kiến trúc: `docs/adr/ADR-001-multi-tenant-saas.md`.

### 11.1. Kiến trúc multi-tenant

| Khía cạnh | Quyết định |
|-----------|-----------|
| **Isolation** | Schema-per-tenant (mỗi chuỗi spa = 1 PostgreSQL schema riêng, dữ liệu hoàn toàn cô lập) |
| **Routing** | Subdomain: `<slug>.spabase.vn` → tenant; `admin.spabase.vn` → platform admin |
| **Auth** | JWT mang `tenant_id`; middleware reject nếu `jwt.tenant_id ≠ request tenant context` |
| **Platform schema** | Schema `platform` chứa: tenants, plans, subscriptions, saas_invoices, platform_admins |

### 11.2. Gói dịch vụ & Entitlement

Mỗi tenant đăng ký 1 gói. Gói quyết định:
- **Feature được dùng** (entitlement): vd gói Cơ bản không có AI soi da, gói Pro có.
- **Giới hạn** (limits): số chi nhánh tối đa, số nhân viên, dung lượng ảnh.
- Middleware `requireEntitlement('feature.key')` kiểm tra trước RBAC → trả 402 nếu gói không có.

| Gói (đề xuất BA) | Chi nhánh | Nhân viên | Feature nổi bật | Ghi chú |
|-------------------|-----------|-----------|-----------------|---------|
| **Starter** | 1 | ≤ 10 | Booking, POS, Customer-360, KPI cơ bản | Spa đơn lẻ |
| **Growth** | ≤ 5 | ≤ 30 | + CRM, campaign, telesale, tư vấn, voucher | Chuỗi nhỏ |
| **Pro** | ≤ 15 | ≤ 100 | + AI soi da, BI dashboard, demand forecast | Chuỗi trung bình |

> Gói cụ thể do **PO/business** chốt. Bảng trên là đề xuất BA để hình dung feature-gating.

### 11.3. Provisioning (cấp phát tenant)

Khi chuỗi spa đăng ký:
1. Platform admin tạo tenant (hoặc tự đăng ký nếu có self-service)
2. Hệ thống: tạo schema riêng → chạy migrations → seed role preset (9 role mặc định) + permission catalog + **seed 7–10 dịch vụ spa tiêu chuẩn** (tên, giá, thời lượng) + seed chính sách mặc định (hủy lịch, hoàn liệu trình) → tạo tenant admin account → gắn gói + trial
3. Tenant admin nhận email kích hoạt → đăng nhập tại `<slug>.spabase.vn` → cấu hình chi nhánh, nhân viên, dịch vụ

### 11.4. Tenant lifecycle

```
Đăng ký → Trial (30 ngày) → Active (đã thanh toán)
                ↓                     ↓
          Hết trial              Hết hạn/chưa gia hạn
                ↓                     ↓
         Khóa mềm (trang "nâng gói", giữ dữ liệu)
                ↓ (quá lâu)
         Suspended → (xóa theo chính sách)
```

### 11.5. Platform Admin features

- Dashboard: danh sách tenant, trạng thái, usage
- CRUD tenant + gán gói
- Subscription management: tạo subscription, ghi nhận thanh toán, xuất invoice
- Impersonate: đăng nhập thay vào tenant (có audit log + banner cảnh báo)
- Monitoring: tenant nào gần hết hạn, usage gần limit

### 11.6. Migration stages

| Stage | Tên | Mô tả |
|-------|-----|-------|
| 0 | Platform schema + default tenant | Dựng tầng platform, app vẫn chạy như single-tenant |
| 1 | Tenant context plumbing | Data layer chạy theo `search_path` per request |
| 2 | Provisioning | Tạo tenant mới end-to-end |
| 3 | Platform features | Admin UI, plans, entitlement, billing thủ công |
| 4 | Subdomain routing + onboarding | Mỗi tenant 1 subdomain |
| 5 | Billing tự động + custom domain | Cổng thanh toán + SSL (Phase sau) |

> **Nguyên tắc:** mỗi stage là 1 PR, giữ test xanh, có thể dừng ở bất kỳ stage nào.

### 11.7. Cấu hình động theo tenant (F40–F43)

> Đúng chuẩn SaaS: mỗi chuỗi spa có nghiệp vụ khác nhau — không hardcode, tenant tự cấu hình.

#### F40 — Custom fields (trường tùy chỉnh)

**User story:**
> Là **admin tenant**, tôi muốn **thêm trường dữ liệu riêng vào hồ sơ khách, dịch vụ, booking, nhân viên...**, để **hệ thống khớp với cách vận hành và phân loại của spa mình, không cần sửa code**.

**Entity hỗ trợ custom fields:**

| Entity | Ví dụ field tùy chỉnh |
|--------|----------------------|
| Hồ sơ khách / Beauty Profile | Loại da (hệ phân loại riêng), vùng nhạy cảm, tiền sử dị ứng chi tiết, sở thích mùi hương |
| Dịch vụ | Vùng điều trị, cấp độ áp lực, biến thể dịch vụ |
| Booking | Ghi chú đặc biệt, yêu cầu riêng, nguồn giới thiệu |
| Nhân viên / KTV | Chứng chỉ, chuyên môn hẹp, level nội bộ |
| Vật tư / Sản phẩm | Nhà cung cấp, nhãn hiệu, phân nhóm nội bộ |
| Chi nhánh | Đặc điểm riêng (có phòng xông, có bồn ngâm...) |

**Acceptance criteria:**
- [ ] Admin tenant vào cấu hình → chọn entity → thêm field mới.
- [ ] Kiểu field: text, số, ngày, dropdown (tự định nghĩa options), checkbox, multi-select, ảnh.
- [ ] Mỗi field có **trạng thái on/off** — tắt field thì ẩn khỏi form nhưng **giữ nguyên dữ liệu cũ** (không mất data, bật lại thấy lại).
- [ ] Đánh dấu field bắt buộc hoặc tùy chọn.
- [ ] Sắp xếp thứ tự hiển thị field trên form (kéo thả hoặc số thứ tự).
- [ ] Field tự động xuất hiện trên form tương ứng trong **app nhân viên + web admin**.
- [ ] Dữ liệu custom field có thể dùng để **lọc danh sách, báo cáo, phân khúc CRM** (F16).
- [ ] Hệ thống cung cấp **bộ field mặc định** (preset) khi tạo tenant mới — admin có thể on/off hoặc bổ sung thêm.

**Edge cases:** đổi kiểu field (text→dropdown) khi đã có data → chỉ cho phép nếu data tương thích, nếu không → cảnh báo và yêu cầu tạo field mới; xóa field → soft-delete (ẩn + giữ data), admin có thể phục hồi.

#### F41 — Custom workflow / trạng thái booking

> **Quan hệ với F50:** Pipeline 6 bước của F50 (`booked → waiting → consultation → in_service → pending_checkout → completed`) là **bộ trạng thái mặc định** (preset). F41 cho phép tenant tùy chỉnh trên bộ này: thêm bước (vd "Chờ phòng"), tắt bước (vd tắt "Tư vấn" cho spa không có tư vấn viên), đổi tên, đổi thứ tự. F50 Pipeline view + Customer Detail Active Visit đọc cấu hình từ F41 để hiển thị đúng flow của từng tenant.

**User story:**
> Là **admin tenant**, tôi muốn **tự định nghĩa các trạng thái của booking và thứ tự chuyển trạng thái**, để **phản ánh đúng quy trình thực tế tại spa mình**.

**Acceptance criteria:**
- [ ] Admin tenant định nghĩa danh sách trạng thái booking (thêm/bớt/đổi tên/đổi thứ tự/đổi màu).
- [ ] Mỗi trạng thái có **trạng thái on/off** — tắt thì bỏ qua bước đó trong flow, bật lại khi cần.
- [ ] Định nghĩa **luật chuyển trạng thái** (trạng thái A có thể chuyển sang B, C nhưng không sang D).
- [ ] Hệ thống có **bộ trạng thái mặc định** (đồng bộ với F50 pipeline): Đã đặt → Chờ phục vụ → Tư vấn → Đang làm → Chờ thanh toán → Hoàn thành. Tenant tùy chỉnh thêm (vd: "Chờ phòng"), tắt bước (vd tắt "Tư vấn"), đổi tên.
- [ ] Trạng thái tùy chỉnh hiển thị đúng trên app nhân viên, hàng đợi (F3), web admin, Pipeline view (S03), Customer Detail Active Visit (F5).

#### F42 — Custom checklist quy trình theo dịch vụ

**User story:**
> Là **admin tenant**, tôi muốn **tạo checklist các bước thực hiện riêng cho từng dịch vụ**, để **KTV làm đúng quy trình, đặc biệt KTV mới, và giữ đồng nhất chất lượng toàn chuỗi**.

**Acceptance criteria:**
- [ ] Mỗi dịch vụ có **danh sách bước** (tên bước, mô tả ngắn, sản phẩm dùng, thời gian ước lượng).
- [ ] Mỗi bước có **trạng thái on/off** — tắt bước khi tạm không áp dụng (vd: hết sản phẩm X, tạm bỏ bước đó) mà không xóa.
- [ ] Admin thêm/bớt/sắp xếp bước; áp dụng cho toàn chuỗi hoặc theo chi nhánh.
- [ ] Trên app KTV (F6): khi thực hiện dịch vụ → hiển thị checklist → KTV tick từng bước.
- [ ] QL chi nhánh xem **tỉ lệ hoàn thành checklist** theo KTV / theo dịch vụ — phát hiện ai bỏ bước.
- [ ] Cho phép gắn **custom field** (F40) vào từng bước (vd: bước "thoa serum" cần ghi nhận loại serum + liều lượng).

#### F43 — Custom form (tư vấn / intake / feedback)

**User story:**
> Là **admin tenant**, tôi muốn **tạo form khảo sát/tư vấn riêng với các câu hỏi phù hợp spa mình**, để **thu thập đúng thông tin cần thiết ở mỗi giai đoạn phục vụ khách**.

**Acceptance criteria:**
- [ ] Admin tạo form: đặt tên, chọn loại (intake / tư vấn / feedback / khác), thêm câu hỏi.
- [ ] Câu hỏi = custom field (dùng lại engine F40): text, số, dropdown, checkbox, multi-select, thang điểm, ảnh.
- [ ] Mỗi câu hỏi / form có **trạng thái on/off**.
- [ ] Gắn form vào **thời điểm**: trước dịch vụ (intake), khi tư vấn (F32), sau dịch vụ (feedback), hoặc trigger tùy chỉnh.
- [ ] Hệ thống cung cấp **form mẫu** (preset): intake cơ bản (dị ứng, mong muốn), feedback 3 câu (sạch sẽ, kỹ thuật, thái độ). Tenant on/off hoặc chỉnh sửa.
- [ ] Dữ liệu form chảy vào **Beauty Profile** (F5) và dùng được trong báo cáo/CRM.

### 11.8. Nguyên tắc on/off xuyên suốt

> Áp dụng cho **tất cả cấu hình động** (F40–F43):

| Hành động | Hành vi |
|-----------|---------|
| **Tắt (off)** | Ẩn khỏi giao diện (form, danh sách, báo cáo), **giữ nguyên dữ liệu cũ** — không mất data |
| **Bật (on)** | Hiển thị lại, dữ liệu cũ vẫn còn |
| **Xóa** | Soft-delete — ẩn + đánh dấu xóa, admin có thể phục hồi trong X ngày; sau đó mới xóa cứng |
| **Clone từ preset** | Tenant nhận bộ mặc định khi tạo → tùy chỉnh trên bản copy, không ảnh hưởng preset gốc |

---

## 12. Glossary

| Thuật ngữ | Định nghĩa |
|-----------|-----------|
| Non-invasive | Dịch vụ chăm sóc **không xâm lấn** (massage, chăm sóc da, gội dưỡng...), không tiêm/laser y khoa/phẫu thuật |
| Nghiệp vụ | Phần việc tay nghề do KTV thực hiện trực tiếp lên khách |
| Đa nguồn lực | Xếp lịch đồng thời nhiều tài nguyên: thợ + phòng/giường + thiết bị |
| Beauty Profile | Hồ sơ da/tóc + ảnh trước/sau + công thức của khách |
| Offline-first | Thiết kế để app hoạt động cả khi mất mạng, đồng bộ lại sau |
| POS | Point of Sale — bán hàng/thanh toán tại quầy |
| LTV | Giá trị trọn đời của khách |
| **Dịch vụ đề xuất (BA)** | Chăm sóc da mặt (facial) · Massage/thư giãn body · Gội dưỡng sinh & chăm sóc da đầu-tóc · Chăm sóc body (tẩy tế bào chết, ủ dưỡng, xông) · Gói liệu trình nhiều buổi. *Bổ sung sau theo khách.* |
| **Tenant** | Một chuỗi spa đăng ký sử dụng nền tảng SaaS — dữ liệu cô lập, subdomain riêng |
| **Platform Admin** | Super-admin vận hành SaaS (quản lý tenant, gói, billing) — không phải role trong tenant |
| **Entitlement** | Tính năng mà gói dịch vụ của tenant cho phép (gate ở tầng SaaS, trước RBAC) |
| **Schema-per-tenant** | Mỗi tenant 1 PostgreSQL schema riêng, cô lập hoàn toàn dữ liệu |
| **RBAC** | Phân quyền theo vai trò + permission key + phạm vi dữ liệu (branch/own/all) |
| **Mobile-first** | Thiết kế ưu tiên trải nghiệm trên điện thoại; desktop là bổ sung, không bắt buộc tại chi nhánh |
| **Custom field** | Trường dữ liệu do admin tenant tự tạo, gắn vào entity (khách, dịch vụ, booking...), có trạng thái on/off |
| **Custom workflow** | Danh sách trạng thái + luật chuyển trạng thái do tenant tự định nghĩa |
| **Preset** | Bộ cấu hình mặc định (field, workflow, form, checklist) được tạo sẵn khi provisioning tenant — tenant clone và tùy chỉnh |
| **Automation flow** | Luồng chăm sóc khách tự động: trigger → điều kiện (phân khúc) → hành động |
| **Loyalty tier** | Cấp bậc thành viên khách hàng (Member/Silver/Gold/Platinum...), gắn quyền lợi theo bậc |
| **Redemption** | Khách đổi điểm loyalty lấy quà (dịch vụ, sản phẩm, voucher) |
| **Booking Source** | Nguồn khách đến (Online, Walk-in, Facebook, Zalo, Referral, Telesale...) — hybrid: preset + tenant custom |
| **Branch Context** | Ngữ cảnh chi nhánh đang chọn trên web admin; mọi dữ liệu branch-scoped filter theo CN này |

---

## 13. Changelog

| Version | Ngày | Thay đổi | Author |
|---------|------|----------|--------|
| 1.0 | 2026-10-28 | Initial draft | AI BA |
| 1.1 | 2026-11-10 | Bổ sung F22–F27; cross-branch booking + giá theo CN vào F2; consent ảnh vào F5; cập nhật Phase 1 & 2 | AI BA |
| 1.2 | 2026-11-10 | Chi tiết hóa F12: hoa hồng 2 kênh, bậc thưởng tier, KPI cá nhân + team, upsell riêng, phạt/trừ | AI BA |
| 1.3 | 2026-11-10 | 1 nền tảng/phân quyền role: thêm role Marketing + Tư vấn viên; F17→F31+F32; thêm F28–F33; bổ sung F6; mở rộng F12 scope | AI BA |
| 2.0 | 2026-11-10 | **SaaS multi-tenant + mobile-first:** thêm F34–F39; gộp app nhân viên; thêm §11 SaaS; RBAC động 2 lớp; Platform Admin | AI BA |
| 2.1 | 2026-11-10 | Cấu hình động tenant: F40–F43; §11.7–11.8; on/off; UX right sheet (§4.0) | AI BA |
| 2.2 | 2026-11-10 | Rà soát theo role: F44–F47; F21 Won't→Should; bổ sung F3/F6/F8/F11/F31; entity kho | AI BA |
| 2.3 | 2026-11-10 | **CRM nâng cao:** F48 (automation flow: trigger→điều kiện→hành động, 6 preset, chuỗi hành động); F49 (loyalty: tích điểm+cấp bậc+đổi quà+auto-upgrade/downgrade); F16 thành module cha; entity Loyalty+Reward+Automation Flow | AI BA |
| 2.4 | 2026-11-10 | Chốt: data retention (giữ suốt vòng đời khách + theo luật thuế); KPI/hoa hồng/bậc thưởng = cấu hình linh động per-tenant. Đóng 4 open questions | AI BA |
| 2.5 | 2026-11-10 | Chốt 5 câu hỏi: seed dịch vụ khi provisioning; ví/liệu trình per-tenant; telesale in-house + Stringee API; hủy lịch/hoàn liệu trình cấu hình per-tenant + seed mặc định. Còn 2 open questions | AI BA |
| 2.6 | 2026-11-10 | Mở rộng §4.0 Right Sheet: bảng khi nào dùng sheet vs page, hành vi chi tiết (desktop/mobile/nested/URL/submit), ví dụ cụ thể SpaBase, quy tắc vàng "mặc định chọn sheet" | AI BA |
| 2.7 | 2026-11-10 | Thêm §4.0.2 Soft-delete: xóa mềm mặc định cho mọi entity (deleted_at), AlertDialog xác nhận, tab "Đã xóa" + khôi phục, cột DB chuẩn | AI BA |
| 2.8 | 2026-11-10 | **Customer-360 nâng cấp:** mã KH (KH-XXXX) auto-generated; unified timeline per visit (booking→checkin→DV→SP→tư vấn→HĐ→mua hàng→đánh giá→tái khám); lịch tái khám (thay đặt lịch chung); custom fields demographics per tenant (F40 tích hợp); 3 tabs (Hồ sơ & Beauty default, Timeline, Gói); mỗi box có edit sheet riêng; tab persistence ?tab=; entity Lịch tái khám | AI BA |
| 2.9 | 2026-11-10 | **F50 Operations Board:** Kanban 6 cột hành trình khách (booking→check-in→tư vấn→dịch vụ→thanh toán→xong); bước tư vấn optional (bỏ qua cho tái khám); ghi nhận phòng/giường/ghế; 2 option gán TV (chọn luôn hoặc hàng đợi); bỏ qua thanh toán cho liệu trình prepaid; liên kết F2/F3/F4/F5/F6/F11/F12/F32/F44 | AI BA |
| 3.0 | 2026-11-11 | **Board = giám sát, Customer Detail = thao tác.** F50 Operations Board chuyển thành bảng giám sát thuần (tracking + chuyển trạng thái + gán nhân viên) — loại bỏ toàn bộ form nghiệp vụ (tư vấn, chọn DV, chọn phòng/giường, thanh toán) khỏi board. F5 Customer Detail bổ sung section "Lượt đến đang diễn ra" (Active Visit) — trung tâm thao tác nghiệp vụ cho mỗi lượt đến. Click card trên board → navigate đến Customer Detail. Cập nhật user flow §4.2 phản ánh 2 nơi/2 vai trò mới | AI BA |
| 3.1 | 2026-11-11 | **F11 Gói liệu trình chi tiết:** acceptance criteria đầy đủ — catalog gói (admin CRUD), flow bán gói (TV chốt tại E21 + lễ tân bán tại POS E13), sử dụng gói (trừ buổi, badge, mix payment), tracking tiến độ (nhân viên tab Gói + app khách M07), hủy/hoàn giữa liệu trình (2 công thức per tenant), ví trả trước. Thêm screen docs: S23 (quản lý gói web admin), M07 (liệu trình app khách). Cập nhật E21/E13/S10/M05 | AI BA |
| 3.2 | 2026-11-12 | **Đánh giá mobile-first & bổ sung toàn diện:** (1) Thêm 9 screen docs thiếu: E22 KPI TV, E23 AI soi da, E30-E32 Telesale (Pipeline, Lead Detail, KPI), E43 Báo cáo QL mobile, M08 Ưu đãi, M09 Loyalty. (2) F2 bổ sung "KTV ưa thích" trong booking. (3) F5 bổ sung field "KTV ưa thích" trong Beauty Profile. (4) F7 chi tiết hóa: auto-assign rules (KTV rảnh + skill match + load balancing), QL bật/tắt. (5) F32 AI soi da: bổ sung chi tiết phân tích + fallback + screen ref E23. (6) F44 bổ sung 6 trigger notification mới (nhắc chuẩn bị KTV, follow-up TV, chờ quá ngưỡng, quá giờ DV, auto-assign, gói sắp hết). (7) F50 bổ sung "Adaptation cho mobile": list + filter chips thay Kanban, section "Cần xử lý". (8) Lễ tân POS: clarify phone mode (responsive, simplified) + tablet mode (tối ưu nhưng không bắt buộc). (9) F31 + F33 bổ sung mobile screen references. Xem `docs/evaluation-mobile-first-2026-11-12.md` | AI BA |
| 3.3 | 2026-11-12 | **Booking source + branch context + sản phẩm/tồn kho mockup:** (1) F2 bổ sung **nguồn booking (booking source)** — hybrid model: preset mặc định (Online, Walk-in, Facebook, Zalo, Instagram, Hotline, Referral, Telesale, Đối tác) + tenant custom thêm nguồn riêng, on/off, auto-assign theo channel, liên kết campaign F29, báo cáo theo nguồn. (2) F2 bổ sung custom fields trên booking (qua F40). (3) §4.0.3 mới: **Branch Context** — global branch selector trên top-nav web admin; dữ liệu scope theo CN (booking, tồn kho = branch; khách, DV = tenant-wide); auto-detect CN trên app nhân viên; khách hàng ghi nhận CN hay đến nhất (auto-calculated). (4) F45 bổ sung **on/off dịch vụ theo chi nhánh**. (5) F28 walk-in bổ sung source auto-assign + cho phép lễ tân chỉnh. (6) Entity: Booking thêm source + campaign_id + custom_field_values; thêm entity Booking Source; Khách thêm primary_branch_id; Dịch vụ thêm giá per-branch + on/off per-branch. (7) Thêm screen docs: S24 (Sản phẩm), S25 (Tồn kho), S26 (Nhà cung cấp) cho F47/F14/F21 — **mockup mới cần tạo** | AI BA |
| 3.4 | 2026-11-12 | **Gộp Operations Board vào Booking page (web desktop):** Bỏ trang Operations Board riêng (S22) trên web. Trang Booking (S03) thêm view "Pipeline" (3 toggle: Calendar/Pipeline/Danh sách) với stat cards trạng thái + cards nhóm theo status + click-to-filter. Mobile apps QL/Lễ tân giữ nguyên operations view. Cập nhật F50, nav, bento menu. | AI BA |
| 3.5 | 2026-11-12 | **Rà soát đồng bộ:** (1) Thống nhất pipeline statuses giữa F50 và S03: 6 bước chuẩn (booked→waiting→consultation→in_service→pending_checkout→completed) + cancelled. (2) Làm rõ F41↔F50: pipeline stages là preset mặc định, tenant tùy chỉnh qua F41. (3) Chốt click behavior Pipeline view: navigate đến Customer Detail (giống F50), Calendar/Danh sách views giữ Right Sheet. (4) Cập nhật TASKS_OPERATIONS theo v3.4 (bỏ standalone page, gộp pipeline vào Booking page). (5) Bổ sung tasks thiếu: booking source, KTV ưa thích, custom fields booking, app khách product catalog, định mức tiêu hao. (6) Sửa PLAN.md: gộp F50 vào Module 1.4. (7) Đồng bộ task counts STATE/TASKS. (8) Xóa mockup dead code operations-board.tsx | AI BA |
| 3.6 | 2026-11-12 | **Tái cấu trúc Sản phẩm & Kho (Phase 1):** (1) Kéo F47, F14, F21 từ Phase 2 lên Phase 1 (full scope). (2) Tách 1 entity `products` cũ → **2 entity riêng**: `supplies` (vật tư tiêu hao — dùng trong DV) + `products` (SP bán lẻ — bán cho khách), mỗi entity có tồn kho, nhập hàng, kiểm kê riêng. (3) Gộp 3 trang web (S24 Products, S25 Inventory, S26 Suppliers) → **1 trang "Sản phẩm & Kho"** (S24) với 6 tabs. (4) Cập nhật F47 description, F21 description, §5.1 entity list, §8 phase plan. (5) S25, S26 deprecated → nội dung gộp vào S24 | AI BA |
| 3.7 | 2026-11-12 | **Hạn mức booking + UI cinema-style (F51):** (1) Thêm F51 — Booking Capacity: auto-calculate capacity/giờ/nhóm DV/chi nhánh từ roster (F22) + skill mapping (F7), combo đa nhóm check từng nhóm riêng. (2) Redesign UI chọn giờ booking wizard: bỏ calendar, thay bằng **date strip (hôm nay + 7 ngày) → time grid (8h–17h, 10 slot/giờ)** color-coded 3 mức (xanh/vàng/xám). (3) Tab "Hạn mức booking" trong Settings chi nhánh (S16) để theo dõi capacity read-only. (4) Cập nhật F2 acceptance criteria, entity list (Booking Capacity computed), S04/M03 Step 3, S16 | AI BA |
| 3.8 | 2026-11-12 | **Phone-first customer search + UI polish:** (1) F2 bổ sung AC: phone-first search — nhập SĐT → match khách cũ (hiện mã KH + tier) hoặc tự mở form tạo hồ sơ mới khi 10 số không match. Áp dụng cho wizard step 1 + right sheet tạo booking mới. (2) Date strip: 7 ngày visible (grid-cols-7) + 28 ngày tổng, prev/next phân trang. Chỉ hiện số ngày, tháng (Th{n}) chỉ khi ngày 1. Today indicator = underline (không text "Nay"). (3) Time grid: solid-bg (không viền), chia Sáng/Chiều. (4) Right sheet: status dùng button group thay select. (5) Đồng bộ S04, S03, M03 screen docs | AI BA |
| 3.9 | 2026-11-13 | **Rà soát mâu thuẫn nghiệp vụ (14 điểm):** (1) **F11 core kéo lên Phase 1** — pipeline F50/F5 bước 5 cần "Trừ buổi", gói liệu trình là doanh thu cốt lõi spa; ví trả trước giữ Phase 2. (2) **F40 basic kéo lên Phase 1** — F5 demographics + F2 custom fields phụ thuộc engine; SaaS giữ preset management. (3) **F10 hạ xuống Should** — blocked bởi open question (chưa chốt provider kế toán + e-invoice); Phase 1 chuẩn bị data export generic, tích hợp cụ thể đẩy Phase 2. (4) **KTV app Phase 1:** bỏ "KPI + hoa hồng realtime" (F12 Phase 2), thay bằng thống kê ngày đơn giản (số khách, DV). (5) **Ví trả trước bỏ khỏi POS Phase 1** — F23 đóng ca chỉ đối soát tiền mặt/CK/thẻ. (6) **Marketing role** ghi rõ active từ Phase 2. (7) **F32 payment flow thống nhất:** TV tạo order draft → lễ tân thu tiền tại POS; TV không trực tiếp thu tiền mặt/thẻ. (8) **F9 offline-first mở rộng AC:** sync strategy (idempotent, conflict resolution, trạng thái sync), PC chi nhánh (web app nền, hub in ấn), giới hạn offline (booking read-only, không duyệt hoàn/hủy, max 4h). (9) **F51 capacity formula time-based:** tính theo phút khả dụng thay vì đếm đầu KTV — DV 30p cho phép 2 khách/slot, DV 90p chiếm 2 slot đúng. (10) **F3 dependency F46:** check-in chặn khi chưa mở ca, hiện banner + nút mở ca nhanh. (11) **§1.1 sửa "2 tuyến"** → "giảm thiểu nhân sự gián tiếp". (12) **F5 Rating/feedback chi tiết hóa** — chấm điểm 1–5 sao per KTV, nhận xét text, gắn tên khách, Phase 1 hiển thị, Phase 2 ảnh hưởng hoa hồng F12. (13) **F5 Active Visit bước 5** clarify lễ tân hoàn tất thanh toán. (14) **§8 Phase 1/2 cập nhật** phản ánh tất cả thay đổi trên | AI BA |

---

**Signoff:**
- [ ] Khách hàng đã đọc và đồng ý
- [ ] Ngày confirm: ________
- [ ] Tên người confirm: ________
