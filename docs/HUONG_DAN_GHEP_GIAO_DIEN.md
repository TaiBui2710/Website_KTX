# Hướng dẫn ghép giao diện (JSP) với backend Java

Giao diện nhóm vừa đưa vào `WebContent/` (17 trang) đang **chạy độc lập**: dữ liệu ghi cứng trong HTML, URL tự đặt (`/login`, `/admin/add-room`…), tên trường kiểu `full_name`. Tài liệu này liệt kê **mọi chỗ phải sửa** để giao diện chạy bằng dữ liệu thật của backend (đã viết theo `HUONG_DAN_BACKEND.md`).

> Tài liệu này **thay cho Bước 7** của `HUONG_DAN_BACKEND.md` (bảng "hợp đồng" Servlet–JSP cũ dùng tên trang `guest/index.jsp`, `admin/rooms.jsp`… — giờ dùng tên trang của giao diện mới).

Cách giao diện chạy — **trang khung + iframe**:

```
index_guest.html / user/index_user.jsp / admin/index_admin.jsp     (khung: menu trái + iframe)
        │  bấm menu  ──►  iframe mở  /admin/RoomServlet
        │                               │ Servlet lấy dữ liệu (BO → DAO → MySQL)
        │                               ▼ forward
        └──────────── iframe hiện  admin/room_manager.jsp  (JSP chỉ in dữ liệu)
```

> **Trạng thái (30/11/2026): đã ghép xong** — toàn bộ phần dưới đã được làm trong code (`src/`, `WebContent/`, `dormitory.sql`) và chạy thử trên Tomcat. Tài liệu giữ lại để đọc hiểu mỗi trang lấy dữ liệu từ đâu, gửi form về đâu, và để làm theo khi thêm trang mới.

**Nguyên tắc vàng:** menu / iframe / form **luôn trỏ tới Servlet**, không bao giờ trỏ thẳng tới file `.jsp` có dữ liệu (mở thẳng JSP thì `roomList`… rỗng). Chỉ 3 trang khung (`index_*.jsp`, `index_guest.html`) được mở thẳng.

---

## 0. Việc làm trước — Git

Nhánh `dev` ở máy bạn đang **đi trước `origin/dev` 7 commit** và còn 3 thay đổi chưa commit. Commit + push trước khi sửa tiếp:

```powershell
cd C:\xampp\htdocs\CNW24N99\Website_KTX
git add WebContent/auth/register.jsp WebContent/WEB-INF/lib/jakarta.servlet.jsp.jstl-3.0.1.jar WebContent/WEB-INF/lib/jakarta.servlet.jsp.jstl-api-3.0.0.jar
git commit -m "Thêm thư viện JSTL, sửa nhãn form đăng ký"
git push origin dev
```

> 2 file `.jar` JSTL **bắt buộc phải có trên Git** — thiếu thì mọi thẻ `<c:forEach>`, `<c:if>` báo lỗi `The absolute uri ... cannot be resolved` trên máy bạn cùng nhóm.

---

## 1. Các quyết định đã chọn

Giao diện có vài chức năng backend chưa có. Tài liệu chọn như sau (nhóm muốn khác thì bỏ phần tương ứng):

| # | Giao diện có | Cách làm trong tài liệu này |
|---|---|---|
| Q1 | Góp ý có **tiêu đề** (`feedback_user.jsp`, `home.jsp`) | Thêm cột `feedbacks.title` |
| Q2 | Dashboard SV có **học phí đợt này + đếm ngược hạn đóng tiền** | Không thêm bảng thanh toán; **tính ra** từ đơn: mỗi đợt 4 tháng kể từ ngày nhận phòng, tiền = giá phòng × số tháng (`RegistrationBO.getPaymentPeriod`). Hạn đóng đợt sau = 23:59 ngày cuối của đợt này. Badge "Chưa thanh toán" chỉ là nhãn tĩnh |
| Q3 | Admin **sửa thông tin** sinh viên (`user_manager.jsp`) | Thêm `UserBO.updateUserByAdmin` (kiểm tra trùng email/MSSV, không đổi giới tính khi đang có đơn) |
| Q4 | Admin **hủy đơn** (`register_manager.jsp`, lựa chọn `cancelled`) | Thêm `RegistrationBO.cancelByAdmin` (bắt buộc lý do) |
| Q5 | Hồ sơ chỉ có **1 ô mật khẩu mới** | Thêm ô *mật khẩu cũ* + *nhập lại*; để trống ô mật khẩu mới = không đổi |
| Q6 | Admin không có trang **quản lý góp ý** | Thêm trang mới `admin/feedback_manager.jsp` (code đầy đủ ở mục 5.16) + mục menu |
| Q7 | Admin không có trang dashboard | Bỏ qua — trang đầu của admin là *Quản lý người dùng* như giao diện. `DashboardServlet` để nguyên, không dùng |
| Q8 | URL tự đặt (`/admin/add-room`…) | **Giữ URL của backend** (`/admin/RoomServlet` + `action`), sửa JSP — đúng kiểu Servlet thầy dạy |

---

## 2. Danh sách việc (đánh dấu khi xong)

| ☐ | Việc | Mục |
|---|---|---|
| ☐ | Commit 2 file JSTL + push | 0 |
| ☐ | CSDL: thêm `feedbacks.title`, import lại | 4.1 |
| ☐ | `util/FormatUtil.java` (mới) | 4.2 |
| ☐ | Bean: thêm getter định dạng; `PaymentPeriod.java` (mới) | 4.3 |
| ☐ | DAO: `FeedbackDAO`, `RegistrationDAO`, `UserDAO`, `PostDAO` | 4.4 |
| ☐ | BO: `FeedbackBO`, `RegistrationBO`, `UserBO`, `PostBO` | 4.5 |
| ☐ | Servlet: sửa đường dẫn (bảng 4.6a) + 8 Servlet viết mới / thay cả file (4.6b) + `AuthFilter` | 4.6 |
| ☐ | `build.bat` biên dịch không lỗi | 4.7 |
| ☐ | `layouts/message.jsp` (mới) — thông báo dùng chung | 3.5 |
| ☐ | 17 trang JSP: sửa theo mục 5.1 → 5.15 | 5 |
| ☐ | `admin/feedback_manager.jsp` (mới) | 5.16 |
| ☐ | Chạy kiểm thử | 6 |

---

## 3. Quy ước chung cho mọi JSP

### 3.1. Đầu mỗi JSP

```jsp
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
```

`${ctx}` = `/Website_KTX`, viết link cho ngắn: `${ctx}/admin/RoomServlet` thay vì `${pageContext.request.contextPath}/admin/RoomServlet`.

### 3.2. Đổi URL

| Giao diện đang dùng | Đổi thành | Ghi chú |
|---|---|---|
| `/login` | `/LoginServlet` | |
| `/register`, `auth/register.jsp` | `/SignupServlet` | |
| `/logout` | `/LogoutServlet` | |
| `/home`, `home.jsp` | `/HomeServlet` | giữ được `#bang-gia`, `#feedback` ở cuối |
| `/forms`, `forms.jsp` | `/FormServlet` | |
| `/user/dashboard` | `/user/RegistrationServlet` | |
| `/user/send-request` (POST) | `/user/RegistrationServlet` | + `action=request` |
| `/user/rooms` | `/user/RoomServlet` | |
| `/user/register-room` (POST) | `/user/RoomServlet` | |
| `/user/feedback` | `/user/FeedbackServlet` | |
| `/user/send-feedback` (POST) | `/user/FeedbackServlet` | + `action=send` |
| `/user/profile`, `/admin/profile` | `/account/ProfileServlet` | 1 Servlet, tự chọn trang user/admin |
| `/user/update-profile`, `/admin/update-profile` (POST) | `/account/ProfileServlet` | |
| `/admin/users` | `/admin/UserServlet` | |
| `/admin/update-user` (POST) | `/admin/UserServlet` | + `action=update` |
| `/admin/delete-user?id=` (link GET) | `/admin/UserServlet` (form POST) | + `action=delete`, `id` |
| `/admin/rooms` | `/admin/RoomServlet` | |
| `/admin/add-room`, `/admin/update-room` (POST) | `/admin/RoomServlet` | + `action=save` (`id` rỗng = thêm) |
| `/admin/delete-room?id=` (link GET) | `/admin/RoomServlet` (form POST) | + `action=delete`, `id` |
| `/admin/registrations` | `/admin/RegistrationServlet` | 1 trang 2 bảng |
| `/admin/process-registration` (POST) | `/admin/RegistrationServlet` | `action=approve\|reject\|cancel` |
| `/admin/process-request` (POST) | `/admin/RequestServlet` | `action=approve\|reject` |
| `/admin/notices` | `/admin/PostServlet` | |
| `/admin/forms` | `/admin/PostServlet?type=form` | |
| `add-form`, `update-form`, (lưu bài) | `/admin/PostServlet` | + `action=save` |
| *(mới)* | `/admin/FeedbackServlet` | trang quản lý góp ý |

> Vì sao xóa phải dùng **form POST** chứ không dùng link `<a href="...delete?id=1">`? Link GET có thể bị trình duyệt / tiện ích tải trước, hoặc bị gửi lừa cho admin bấm → mất dữ liệu. Quy ước của backend (mục 6.1 hướng dẫn backend): GET chỉ để **xem**, POST mới **thay đổi**.

Mẫu nút xóa (thay cho thẻ `<a ... btn-delete>`):

```jsp
<form method="post" action="${ctx}/admin/RoomServlet" style="display:inline"
      onsubmit="return confirm('Xóa phòng ${fn:escapeXml(r.roomNumber)}?')">
    <input type="hidden" name="action" value="delete">
    <input type="hidden" name="id" value="${r.id}">
    <button type="submit" class="btn-sm btn-delete">Xóa</button>
</form>
```

### 3.3. Đổi tên trường form (`name=`)

Backend đọc tên kiểu Java (`camelCase`). Chỉ đổi thuộc tính **`name`**; `id` và `class` giữ nguyên để CSS/JS cũ vẫn chạy.

| Trang | Đổi `name` |
|---|---|
| `auth/register.jsp` | `student_code` → `studentCode`, `full_name` → `fullName`, `confirm_password` → `confirmPassword`; **thêm** `address` |
| `user/profile_user.jsp`, `admin/profile_admin.jsp` | `full_name` → `fullName`, `new_password` → `newPassword`; **thêm** `address`, `oldPassword`, `confirmPassword` |
| `user/room_register.jsp` | `room_id` → `roomId` |
| `user/dashboard_user.jsp` | `registration_id` → `registrationId`, `requested_date` → `requestedDate` |
| `admin/room_manager.jsp` | `room_number` → `roomNumber`, `gender_type` → `genderType` |
| `admin/register_manager.jsp` | `status` (select) → `action` (giá trị `approve`/`reject`/`cancel`), `check_in_date` → `checkInDate`, `check_out_date` → `checkOutDate`, `admin_note` → `adminNote` |
| `admin/user_manager.jsp` | `student_code` → `studentCode`, `full_name` → `fullName` |
| `admin/notice_manager.jsp` | `is_published` → `published` |
| `admin/form_manager.jsp` | `description` → `content`, `pdfFile` → `file` |

### 3.4. Người đang đăng nhập: `${currentUser}`, không dùng `${sessionScope.user}`

Backend **không** lưu cả đối tượng `User` vào session (chỉ lưu `userId`). `AuthFilter` đọc lại user từ CSDL **mỗi lần** và đặt vào `request` với tên `currentUser` (mục 5 hướng dẫn backend). Vì vậy trong mọi trang ở `/user/*`, `/admin/*` (kể cả `index_user.jsp`, `index_admin.jsp`):

```text
${sessionScope.user.fullName}   →   ${currentUser.fullName}
```

### 3.5. Thông báo: 1 file dùng chung `layouts/message.jsp`

Giao diện đang dùng `${error}` / `${success}`. Backend báo bằng `thongbao` + `loai` (sau redirect là tham số trên URL `?loai=ok&thongbao=...`). Tạo file **`WebContent/layouts/message.jsp`**:

```jsp
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%-- Thong bao dung chung cho moi trang. Cach chen:  <jsp:include page="/layouts/message.jsp" />
     - Servlet FORWARD kem loi : request.setAttribute("thongbao", "...")      -> chu do
     - Servlet REDIRECT        : ?loai=ok|loi&thongbao=... (WebUtil.redirect) -> ok = xanh, loi = do --%>
<c:set var="tb" value="${not empty requestScope.thongbao ? requestScope.thongbao : param.thongbao}" />
<c:set var="thanhCong" value="${empty requestScope.thongbao and param.loai == 'ok'}" />
<c:if test="${not empty tb}">
    <div style="padding:10px 14px; border-radius:6px; margin-bottom:15px;
                ${thanhCong ? 'background:#dcfce7; color:#166534;' : 'background:#fee2e2; color:#991b1b;'}">
        <c:out value="${tb}" />
    </div>
</c:if>
```

Ở mỗi trang, **xóa 2 khối** `<c:if test="${not empty success}">…</c:if>` và `<c:if test="${not empty error}">…</c:if>`, thay bằng đúng 1 dòng:

```jsp
<jsp:include page="/layouts/message.jsp" />
```

### 3.6. Chống XSS: dữ liệu người dùng nhập phải bọc `<c:out>`

EL `${p.title}` in **nguyên văn** — sinh viên gõ `<script>...` vào góp ý là chạy được trên máy admin. Quy tắc:

| Chỗ in | Viết |
|---|---|
| Giữa các thẻ HTML | `<c:out value="${f.content}" />` |
| Trong thuộc tính `value="..."`, `data-...="..."` | `value="${fn:escapeXml(currentUser.fullName)}"` |
| Số, ngày đã định dạng, chữ cố định (`${r.id}`, `${r.priceText}`) | để nguyên `${...}` |

### 3.7. Xóa dữ liệu mẫu ghi cứng

- Các dòng `<tr>` / thẻ phòng / mẫu đơn viết sẵn trong HTML → thay bằng `<c:forEach>` (mẫu ở từng trang mục 5).
- Các biểu thức có **giá trị mẫu dự phòng** như `${not empty currentReg ? currentReg.id : ''}` hay `${not empty sessionScope.user ? sessionScope.user.email : 'admin@ktx.edu.vn'}` → bỏ phần mẫu. Nếu không bỏ, lúc không có dữ liệu trang vẫn hiện "Tòa A - Phòng A101" như thật.

### 3.8. Ngày, giờ, tiền

EL in `LocalDate` / `LocalDateTime` ra dạng `2026-11-15T08:00`, in `long` ra `500000`. Mục 4.3 thêm vào bean các getter **đã định dạng sẵn** — JSP chỉ việc dùng:

| Viết trong JSP | Ra |
|---|---|
| `${p.createdAtText}` | `15/11/2026` |
| `${f.createdAtText}` | `20/11/2026 20:00` |
| `${r.priceText}` | `500.000đ` |
| `${g.stayText}` | `01/09/2026 - 20/12/2026` hoặc `Chưa xếp lịch` |
| `${g.roomText}` | `Tòa A - Phòng A101` |
| `${q.typeLabel}`, `${g.statusLabel}`, `${p.categoryLabel}`, `${u.genderText}` | `Gia hạn`, `Đã duyệt`, `Thông báo`, `Nam` |

---

## 4. Backend — phần Java cần thêm / sửa

### 4.1. CSDL: thêm tiêu đề cho góp ý

Trong `database/dormitory.sql`, bảng `feedbacks` thêm 1 dòng sau `user_id`:

```sql
    user_id       INT NOT NULL,                                -- sinh viên gửi
    title         VARCHAR(200) NOT NULL,                       -- tiêu đề góp ý
```

Câu `INSERT INTO feedbacks` thêm cột `title` và giá trị:

```sql
INSERT INTO feedbacks (id, user_id, title, content, reply, status, is_published, created_at, replied_at) VALUES
(1, 2, 'Wifi tầng 2 tòa A', 'Wifi tầng 2 tòa A yếu vào buổi tối.',
    'Đã báo kỹ thuật lắp thêm bộ phát, dự kiến xong ngày 05/12.', 'replied', TRUE,  '2026-11-20 20:00:00', '2026-11-21 08:30:00'),
(2, 3, 'Giờ mở cửa cuối tuần', 'Đề nghị mở cửa muộn hơn vào cuối tuần.',
    NULL,                                                          'new',     FALSE, '2026-11-26 21:15:00', NULL);
```

Lưu file → import lại trong phpMyAdmin.

### 4.2. `src/util/FormatUtil.java` (file mới)

```java
package util;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

// dinh dang ngay / tien de JSP in ra cho dep (EL in LocalDate ra kieu 2026-11-15T08:00)
public class FormatUtil {
    private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    // 2026-11-15 -> "15/11/2026", null -> ""
    public static String date(LocalDate d) {
        return d == null ? "" : d.format(DATE);
    }

    public static String dateTime(LocalDateTime d) {
        return d == null ? "" : d.format(DATE_TIME);
    }

    // 500000 -> "500.000đ"
    public static String money(long value) {
        return String.format("%,d", value).replace(',', '.') + "đ";
    }
}
```

### 4.3. Bean

**File mới `src/model/bean/PaymentPeriod.java`** — 1 đợt đóng tiền (không lưu CSDL, BO tính ra):

```java
package model.bean;

import java.time.LocalDate;
import util.FormatUtil;

// 1 dot dong tien phong (khong luu CSDL, RegistrationBO tinh ra tu ngay nhan phong + gia phong)
public class PaymentPeriod {
    private int number;          // dot thu may: 1, 2, 3...
    private LocalDate start;     // ngay bat dau dot
    private LocalDate end;       // ngay ket thuc dot = han dong tien dot sau
    private int months;          // so thang cua dot (dot cuoi co the ngan hon)
    private long fee;            // so tien = gia phong x so thang
    private boolean last;        // true = dot cuoi, khong con dot sau

    public PaymentPeriod(int number, LocalDate start, LocalDate end, int months, long fee, boolean last) {
        this.number = number;
        this.start = start;
        this.end = end;
        this.months = months;
        this.fee = fee;
        this.last = last;
    }

    public int getNumber() { return number; }
    public LocalDate getStart() { return start; }
    public LocalDate getEnd() { return end; }
    public int getMonths() { return months; }
    public long getFee() { return fee; }
    public boolean isLast() { return last; }

    // "Đợt 2 (4 tháng: 01/01/2027 - 01/05/2027)"
    public String getLabel() {
        return "Đợt " + number + " (" + months + " tháng: " + FormatUtil.date(start) + " - " + FormatUtil.date(end) + ")";
    }

    public String getFeeText() { return FormatUtil.money(fee); }

    // han dong tien dot sau = 23:59 ngay cuoi cua dot nay
    // 2 dang: de hien thi, va dang ISO cho JavaScript dem nguoc (new Date("2027-04-30T23:59:59"))
    public LocalDate getDeadline() { return end.minusDays(1); }
    public String getDeadlineText() { return FormatUtil.date(getDeadline()) + " - 23:59"; }
    public String getDeadlineIso() { return getDeadline() + "T23:59:59"; }
}
```

**Thêm vào cuối** (trước dấu `}` cuối cùng) của từng bean. Dùng tên đầy đủ `util.FormatUtil` nên **không cần thêm `import`**:

`Feedback.java`:
```java
    // ===== THEM (ghep giao dien): tieu de gop y + ngay gio da dinh dang =====
    private String title;

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getCreatedAtText() { return util.FormatUtil.dateTime(createdAt); }
    public String getRepliedAtText() { return util.FormatUtil.dateTime(repliedAt); }
```

`Registration.java` (cần `price` để tính tiền; DAO ở 4.4 sẽ đọc giá từ bảng `rooms`):
```java
    // ===== THEM (ghep giao dien): gia phong lay tu JOIN rooms + cac chuoi de JSP in ra =====
    private long price;

    public long getPrice() { return price; }
    public void setPrice(long price) { this.price = price; }

    public String getRoomText() { return building + " - Phòng " + roomNumber; }
    public String getPriceText() { return util.FormatUtil.money(price) + " / tháng"; }
    public String getCheckInText() { return util.FormatUtil.date(checkInDate); }
    public String getCheckOutText() { return util.FormatUtil.date(checkOutDate); }
    public String getCreatedAtText() { return util.FormatUtil.dateTime(createdAt); }

    // "01/09/2026 - 20/12/2026", chua duyet thi chua co ngay
    public String getStayText() {
        if (checkInDate == null) return "Chưa xếp lịch";
        return getCheckInText() + " - " + getCheckOutText();
    }

    // JSP khong truyen duoc tham so -> dung ham nay thay cho isActive(LocalDate.now())
    public boolean isActiveToday() { return isActive(java.time.LocalDate.now()); }

    public String getStatusLabel() {
        if ("pending".equals(status)) return "Chờ duyệt";
        if ("approved".equals(status)) return "Đã duyệt";
        if ("rejected".equals(status)) return "Từ chối";
        if ("cancelled".equals(status)) return "Đã hủy";
        return status;
    }
```

`RegistrationRequest.java`:
```java
    // ===== THEM (ghep giao dien) =====
    public String getTypeLabel() {
        if ("extend".equals(type)) return "Gia hạn";
        if ("checkout".equals(type)) return "Trả phòng sớm";
        if ("cancel".equals(type)) return "Hủy đơn";
        return type;
    }

    public String getRequestedDateText() { return util.FormatUtil.date(requestedDate); }
    public String getCheckOutText() { return util.FormatUtil.date(checkOutDate); }
    public String getCreatedAtText() { return util.FormatUtil.dateTime(createdAt); }
```

`Room.java`:
```java
    // ===== THEM (ghep giao dien) =====
    public String getPriceText() { return util.FormatUtil.money(price); }
    public String getGenderText() { return "male".equals(genderType) ? "Nam" : "Nữ"; }
```

`Post.java`:
```java
    // ===== THEM (ghep giao dien) =====
    public String getCreatedAtText() {
        return createdAt == null ? "" : util.FormatUtil.date(createdAt.toLocalDate());
    }

    public String getCategoryLabel() {
        if ("news".equals(category)) return "Tin tức";
        if ("notice".equals(category)) return "Thông báo";
        if ("rule".equals(category)) return "Nội quy";
        if ("form".equals(category)) return "Biểu mẫu";
        return category;
    }
```

`User.java`:
```java
    // ===== THEM (ghep giao dien) =====
    public String getGenderText() {
        if ("male".equals(gender)) return "Nam";
        if ("female".equals(gender)) return "Nữ";
        return "—";
    }
```

### 4.4. DAO

**`FeedbackDAO`** — đọc và ghi thêm cột `title`:

```text
mapFeedback:   thêm dòng      f.setTitle(rs.getString("title"));
insertFeedback: đổi thành     "insert into feedbacks (user_id, title, content) values (?, ?, ?)",
                              f.getUserId(), f.getTitle(), f.getContent()
```

**`RegistrationDAO`** — lấy thêm giá phòng:

```text
SELECT_REG:        "... r.room_number, r.building from registrations g"
              →    "... r.room_number, r.building, r.price from registrations g"
mapRegistration:   thêm dòng   g.setPrice(rs.getLong("price"));
```

và **thêm hàm**:
```java
    // ===== THEM: admin huy don (dang cho, hoac da duyet) kem ly do =====
    public boolean cancelByAdmin(int id, String adminNote) {
        return DBConnect.executeUpdate("update registrations set status='cancelled', admin_note=?"
            + " where id=? and status in ('pending', 'approved')", adminNote, id) == 1;
    }
```

**`UserDAO`** — thêm hàm:
```java
    // ===== THEM: admin sua thong tin 1 tai khoan (khong sua username, mat khau, quyen) =====
    public boolean updateUserByAdmin(User u) {
        String sql = "update users set full_name=?, email=?, phone=?, address=?, gender=?, student_code=? where id=?";
        return DBConnect.executeUpdate(sql, u.getFullName(), u.getEmail(), u.getPhone(),
                u.getAddress(), u.getGender(), u.getStudentCode(), u.getId()) == 1;
    }
```

**`PostDAO`** — thêm hàm:
```java
    // ===== THEM: admin xem rieng tung trang: form = true -> trang Bieu mau, false -> trang Thong bao =====
    public ArrayList<Post> getPostsForAdmin(boolean form) {
        return query(SELECT_POST + "where (p.category = 'form') = ? order by p.created_at desc", form);
    }
```

> `(p.category = 'form') = ?` — trong MySQL phép so sánh trả về 1/0, nên truyền `true` lấy biểu mẫu, `false` lấy tin tức/thông báo/nội quy. 1 hàm dùng cho 2 trang admin.

### 4.5. BO

**`FeedbackBO.send`** — thêm tham số `title`:

```java
    public String send(User user, String title, String content) {
        if (user.isAdmin()) return "Admin không gửi góp ý!";
        if (title.isEmpty() || title.length() > 200) return "Tiêu đề góp ý 1–200 ký tự!";
        if (content.isEmpty()) return "Vui lòng nhập nội dung góp ý!";
        if (content.length() > MAX_LENGTH) return "Góp ý tối đa " + MAX_LENGTH + " ký tự!";
        Feedback f = new Feedback();
        f.setUserId(user.getId());
        f.setTitle(title);
        f.setContent(content);
        return feedbackDAO.insertFeedback(f) ? null : "Gửi góp ý thất bại!";
    }
```

**`RegistrationBO`** — thêm `import model.bean.PaymentPeriod;` ở đầu file, rồi thêm:

```java
    // ===== THEM: admin huy don (vd sinh vien bo o giua chung), bat buoc co ly do =====
    public String cancelByAdmin(int registrationId, String adminNote) {
        if (adminNote.isEmpty()) return "Vui lòng nhập lý do hủy đơn!";
        if (adminNote.length() > 255) return "Lý do tối đa 255 ký tự!";
        Registration reg = registrationDAO.getRegistrationById(registrationId);
        if (reg == null) return "Không tìm thấy đơn!";
        if (!reg.isActive(LocalDate.now())) return "Đơn này đã kết thúc, không thể hủy!";
        if (requestDAO.getPendingRequest(reg.getId()) != null)
            return "Đơn đang có yêu cầu chờ xử lý, hãy xử lý yêu cầu đó trước!";
        if (!registrationDAO.cancelByAdmin(registrationId, adminNote)) return "Hủy đơn thất bại!";
        return null;
    }

    // ===== THEM: dot dong tien phong (giao dien co o "Dem nguoc han dong tien") =====
    // moi dot PAYMENT_PERIOD_MONTHS thang, tinh tu ngay nhan phong; so tien = gia phong x so thang
    public static final int PAYMENT_PERIOD_MONTHS = 4;

    // dot chua ngay "today" (chua den ngay nhan phong thi la dot 1); don chua duyet -> null
    public PaymentPeriod getPaymentPeriod(Registration reg, LocalDate today) {
        if (reg == null || !"approved".equals(reg.getStatus()) || reg.getCheckInDate() == null) return null;
        LocalDate start = reg.getCheckInDate();
        LocalDate checkOut = reg.getCheckOutDate();
        int number = 1;
        while (start.plusMonths(PAYMENT_PERIOD_MONTHS).isBefore(checkOut)
                && !start.plusMonths(PAYMENT_PERIOD_MONTHS).isAfter(today)) {
            start = start.plusMonths(PAYMENT_PERIOD_MONTHS);
            number++;
        }
        LocalDate end = start.plusMonths(PAYMENT_PERIOD_MONTHS);
        boolean last = !end.isBefore(checkOut);
        if (last) end = checkOut;                                   // dot cuoi ket thuc o ngay tra phong
        int months = (int) ChronoUnit.MONTHS.between(start, end);
        if (start.plusMonths(months).isBefore(end)) months++;       // le ngay -> tinh tron 1 thang
        if (months < 1) months = 1;
        return new PaymentPeriod(number, start, end, months, reg.getPrice() * months, last);
    }
```

Ví dụ với dữ liệu mẫu (hôm nay 29/11/2026):

| Đơn | Ở | Kết quả `getPaymentPeriod` |
|---|---|---|
| #1 An, A101 500.000đ | 01/09/2026 → 20/12/2026 | Đợt 1 (4 tháng: 01/09/2026 - 20/12/2026), **2.000.000đ**, đợt cuối |
| #4 Cường, A102 | 10/01/2027 → 30/06/2027 (chưa đến ngày nhận) | Đợt 1 (4 tháng: 10/01/2027 - 10/05/2027), hạn đợt sau 09/05/2027 - 23:59 |
| đơn chờ duyệt | — | `null` → JSP hiện "Đơn đang chờ duyệt" |

**`UserBO`** — thêm:
```java
    // ===== THEM: admin sua thong tin 1 tai khoan (trang Quan ly nguoi dung) =====
    public String updateUserByAdmin(User form) {
        User target = userDAO.getUserById(form.getId());
        if (target == null) return "Không tìm thấy tài khoản!";
        if (form.getStudentCode() != null && form.getStudentCode().isEmpty()) form.setStudentCode(null); // "" -> NULL (cot UNIQUE)
        if (form.getAddress() == null) form.setAddress(target.getAddress());   // form khong co o dia chi -> giu nguyen
        String loi = checkProfile(form, target.getId());
        if (loi != null) return loi;
        if (!target.isAdmin()) {
            if (form.getStudentCode() == null || !form.getStudentCode().matches("\\d{6,20}")) return "MSSV không hợp lệ!";
            if (form.getGender() == null) return "Vui lòng chọn giới tính!";
        }
        if (form.getStudentCode() != null && userDAO.isExist("student_code", form.getStudentCode(), target.getId()))
            return "MSSV đã được dùng cho tài khoản khác!";
        if (!Objects.equals(target.getGender(), form.getGender())
                && registrationDAO.getActiveRegistration(target.getId()) != null)
            return "Sinh viên đang có đơn đăng ký phòng, không thể đổi giới tính!";
        return userDAO.updateUserByAdmin(form) ? null : "Cập nhật thất bại, vui lòng thử lại!";
    }
```

**`PostBO`** — thêm:
```java
    // ===== THEM =====
    public ArrayList<Post> getPostsForAdmin(boolean form) { return postDAO.getPostsForAdmin(form); }
```

### 4.6. Servlet

#### a) Chỉ sửa đường dẫn

| File | Sửa |
|---|---|
| `LoginServlet` | 2 chỗ `"/guest/login.jsp"` → `"/auth/login.jsp"`; đăng nhập xong: `"/admin/DashboardServlet"` → `"/admin/index_admin.jsp"`, `"/user/RegistrationServlet"` → `"/user/index_user.jsp"` |
| `LogoutServlet` | `"/HomeServlet"` → `"/guest/index_guest.html"` |
| `UserRoomServlet` | `"/user/rooms.jsp"` → `"/user/room_register.jsp"` |
| `UserFeedbackServlet` | `"/user/feedback.jsp"` → `"/user/feedback_user.jsp"`; trong `send` đọc thêm `String title = WebUtil.trim(request.getParameter("title"));` và gọi `feedbackBO.send(user, title, content)` |
| `AdminFeedbackServlet` | `"/admin/feedbacks.jsp"` → `"/admin/feedback_manager.jsp"` |
| `AdminRoomServlet` | `"/admin/rooms.jsp"` → `"/admin/room_manager.jsp"`; khối "lỗi: quay lại form" (forward `room-form.jsp`) thay bằng `WebUtil.redirect(request, response, "/admin/RoomServlet", "loi", loi); return;` — form giờ nằm trong hộp thoại của trang danh sách |
| `AuthFilter` | user vào trang admin: redirect `"/user/index_user.jsp", null, null`; admin vào trang user: redirect `"/admin/index_admin.jsp", null, null` |

#### b) Viết mới / thay cả file

**`SignupServlet.java`** (mới — trang `auth/register.jsp`):
```java
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bean.User;
import model.bo.UserBO;
import util.WebUtil;

// trang auth/register.jsp: sinh vien tu tao tai khoan
@WebServlet("/SignupServlet")
public class SignupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // gom form vao User (giong RegisterServlet cua thay)
        User u = new User();
        u.setUsername(WebUtil.trim(request.getParameter("username")));
        u.setStudentCode(WebUtil.trim(request.getParameter("studentCode")));
        u.setFullName(WebUtil.trim(request.getParameter("fullName")));
        u.setEmail(WebUtil.trim(request.getParameter("email")));
        u.setPhone(WebUtil.trim(request.getParameter("phone")));
        u.setAddress(WebUtil.trim(request.getParameter("address")));
        String gender = WebUtil.trim(request.getParameter("gender"));
        u.setGender(gender.isEmpty() ? null : gender);

        String loi = new UserBO().signup(u, request.getParameter("password"), request.getParameter("confirmPassword"));
        if (loi != null) {
            // sai: quay lai form; JSP dung ${param.xxx} nen cac o da go van con
            request.setAttribute("thongbao", loi);
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }
        WebUtil.redirect(request, response, "/LoginServlet", "ok", "Đăng ký thành công, mời bạn đăng nhập!");
    }
}
```

**`ProfileServlet.java`** (mới — 1 Servlet cho 2 trang hồ sơ):
```java
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bean.User;
import model.bo.UserBO;
import util.WebUtil;

// ho so ca nhan dung chung cho sinh vien va admin (nam trong /account/* -> qua AuthFilter)
@WebServlet("/account/ProfileServlet")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getAttribute("currentUser");
        String jsp = user.isAdmin() ? "/admin/profile_admin.jsp" : "/user/profile_user.jsp";
        request.getRequestDispatcher(jsp).forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        UserBO userBO = new UserBO();
        User current = (User) request.getAttribute("currentUser");

        // 1. sua thong tin
        User form = new User();
        form.setFullName(WebUtil.trim(request.getParameter("fullName")));
        form.setEmail(WebUtil.trim(request.getParameter("email")));
        form.setPhone(WebUtil.trim(request.getParameter("phone")));
        form.setAddress(WebUtil.trim(request.getParameter("address")));
        String gender = WebUtil.trim(request.getParameter("gender"));
        form.setGender(gender.isEmpty() ? null : gender);
        String loi = userBO.updateProfile(current, form);

        // 2. doi mat khau: chi khi o "mat khau moi" co nhap
        String newPassword = WebUtil.trim(request.getParameter("newPassword"));
        if (loi == null && !newPassword.isEmpty()) {
            loi = userBO.changePassword(current, WebUtil.trim(request.getParameter("oldPassword")),
                    newPassword, WebUtil.trim(request.getParameter("confirmPassword")));
        }

        if (loi == null) WebUtil.redirect(request, response, "/account/ProfileServlet", "ok", "Đã lưu thông tin cá nhân!");
        else WebUtil.redirect(request, response, "/account/ProfileServlet", "loi", loi);
    }
}
```

**`AdminUserServlet.java`** (mới — trang `admin/user_manager.jsp`):
```java
package controller;

import java.io.IOException;
import java.net.URLEncoder;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bean.User;
import model.bo.UserBO;
import util.WebUtil;

// trang admin/user_manager.jsp
@WebServlet("/admin/UserServlet")
public class AdminUserServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = WebUtil.trim(request.getParameter("keyword"));
        request.setAttribute("keyword", keyword);
        request.setAttribute("userList", new UserBO().getUserList(keyword));
        request.getRequestDispatcher("/admin/user_manager.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        UserBO userBO = new UserBO();
        User admin = (User) request.getAttribute("currentUser");
        String action = WebUtil.trim(request.getParameter("action"));
        int id = WebUtil.toInt(request.getParameter("id"));
        String back = "/admin/UserServlet?keyword="
                    + URLEncoder.encode(WebUtil.trim(request.getParameter("keyword")), "UTF-8");

        String loi;
        if (action.equals("update")) {
            User form = new User();
            form.setId(id);
            form.setStudentCode(WebUtil.trim(request.getParameter("studentCode")));
            form.setFullName(WebUtil.trim(request.getParameter("fullName")));
            form.setEmail(WebUtil.trim(request.getParameter("email")));
            form.setPhone(WebUtil.trim(request.getParameter("phone")));
            String address = request.getParameter("address");            // form khong co o nay -> null -> giu nguyen
            form.setAddress(address == null ? null : address.trim());
            String gender = WebUtil.trim(request.getParameter("gender"));
            form.setGender(gender.isEmpty() ? null : gender);
            loi = userBO.updateUserByAdmin(form);
        } else if (action.equals("delete")) {
            loi = userBO.deleteUser(admin, id);
        } else if (action.equals("role")) {
            loi = userBO.changeRole(admin, id, WebUtil.trim(request.getParameter("role")));
        } else {
            loi = "Thao tác không hợp lệ!";
        }

        if (loi == null) WebUtil.redirect(request, response, back, "ok", "Đã cập nhật tài khoản #" + id);
        else WebUtil.redirect(request, response, back, "loi", loi);
    }
}
```

**`UserRegistrationServlet.java`** (thay cả file — đổi tên thuộc tính thành `currentReg`, thêm `payment`):
```java
package controller;

import java.io.IOException;
import java.time.LocalDate;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bean.Registration;
import model.bean.User;
import model.bo.RegistrationBO;
import model.bo.RequestBO;
import util.WebUtil;

// trang user/dashboard_user.jsp: tong quan noi tru, dot dong tien, yeu cau gia han / tra phong / huy
@WebServlet("/user/RegistrationServlet")
public class UserRegistrationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getAttribute("currentUser");
        RegistrationBO registrationBO = new RegistrationBO();
        RequestBO requestBO = new RequestBO();

        Registration active = registrationBO.getActiveRegistration(user.getId());
        request.setAttribute("currentReg", active);                                  // JSP dung ten currentReg
        request.setAttribute("history", registrationBO.getRegistrationsByUser(user.getId()));
        if (active != null) {
            request.setAttribute("canCancel", registrationBO.canCancelDirectly(active));
            request.setAttribute("requestList", requestBO.getRequestsByRegistration(active.getId()));
            request.setAttribute("pendingRequest", requestBO.getPendingRequest(active.getId()));
            request.setAttribute("payment", registrationBO.getPaymentPeriod(active, LocalDate.now()));
        }
        request.getRequestDispatcher("/user/dashboard_user.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getAttribute("currentUser");
        String action = WebUtil.trim(request.getParameter("action"));
        int registrationId = WebUtil.toInt(request.getParameter("registrationId"));
        String loi;
        String thanhcong;

        if (action.equals("cancel")) {
            loi = new RegistrationBO().cancelByUser(user, registrationId);
            thanhcong = "Đã hủy đơn đăng ký!";
        } else if (action.equals("request")) {
            loi = new RequestBO().createRequest(user, registrationId,
                    request.getParameter("type"),
                    WebUtil.toDate(request.getParameter("requestedDate")),
                    request.getParameter("reason"));
            thanhcong = "Đã gửi yêu cầu, vui lòng chờ admin phản hồi!";
        } else {
            loi = "Thao tác không hợp lệ!";
            thanhcong = null;
        }

        if (loi == null) WebUtil.redirect(request, response, "/user/RegistrationServlet", "ok", thanhcong);
        else WebUtil.redirect(request, response, "/user/RegistrationServlet", "loi", loi);
    }
}
```

**`AdminRegistrationServlet.java`** (thay cả file — 1 trang 2 bảng, thêm `cancel`):
```java
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bo.RegistrationBO;
import model.bo.RequestBO;
import util.WebUtil;

// trang admin/register_manager.jsp: 1 trang co 2 bang (don dang ky + yeu cau)
//   GET  -> lay ca 2 danh sach
//   POST -> xu ly DON (action = approve | reject | cancel); yeu cau thi form gui sang /admin/RequestServlet
@WebServlet("/admin/RegistrationServlet")
public class AdminRegistrationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // bo loc rieng cho tung bang; "" = tat ca
        String status = WebUtil.trim(request.getParameter("status"));
        String requestStatus = WebUtil.trim(request.getParameter("requestStatus"));
        request.setAttribute("status", status);
        request.setAttribute("requestStatus", requestStatus);
        request.setAttribute("registrationList", new RegistrationBO().getRegistrationList(status));
        request.setAttribute("requestList", new RequestBO().getRequestList(requestStatus));
        request.getRequestDispatcher("/admin/register_manager.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RegistrationBO registrationBO = new RegistrationBO();
        String action = WebUtil.trim(request.getParameter("action"));
        int id = WebUtil.toInt(request.getParameter("id"));
        String adminNote = WebUtil.trim(request.getParameter("adminNote"));

        String loi;
        String thanhcong;
        if (action.equals("approve")) {
            loi = registrationBO.approve(id,
                    WebUtil.toDate(request.getParameter("checkInDate")),
                    WebUtil.toDate(request.getParameter("checkOutDate")),
                    adminNote);
            thanhcong = "Đã duyệt đơn #" + id;
        } else if (action.equals("reject")) {
            loi = registrationBO.reject(id, adminNote);
            thanhcong = "Đã từ chối đơn #" + id;
        } else if (action.equals("cancel")) {
            loi = registrationBO.cancelByAdmin(id, adminNote);
            thanhcong = "Đã hủy đơn #" + id;
        } else {
            loi = "Thao tác không hợp lệ!";
            thanhcong = null;
        }

        if (loi == null) WebUtil.redirect(request, response, "/admin/RegistrationServlet", "ok", thanhcong);
        else WebUtil.redirect(request, response, "/admin/RegistrationServlet", "loi", loi);
    }
}
```

**`AdminRequestServlet.java`** (thay cả file — xử lý xong quay về trang đơn):
```java
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bo.RequestBO;
import util.WebUtil;

// bang "Yeu cau" nam chung trang admin/register_manager.jsp -> GET chuyen ve AdminRegistrationServlet
@WebServlet("/admin/RequestServlet")
public class AdminRequestServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        WebUtil.redirect(request, response, "/admin/RegistrationServlet", null, null);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestBO requestBO = new RequestBO();
        String action = WebUtil.trim(request.getParameter("action"));
        int id = WebUtil.toInt(request.getParameter("id"));
        String adminNote = WebUtil.trim(request.getParameter("adminNote"));

        String loi;
        if (action.equals("approve")) loi = requestBO.approve(id, adminNote);
        else if (action.equals("reject")) loi = requestBO.reject(id, adminNote);
        else loi = "Thao tác không hợp lệ!";

        if (loi == null) WebUtil.redirect(request, response, "/admin/RegistrationServlet", "ok", "Đã xử lý yêu cầu #" + id);
        else WebUtil.redirect(request, response, "/admin/RegistrationServlet", "loi", loi);
    }
}
```

**`AdminPostServlet.java`** (thay cả file — 2 trang thông báo / biểu mẫu, sửa trong hộp thoại):
```java
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import model.bean.Post;
import model.bean.User;
import model.bo.PostBO;
import util.UploadUtil;
import util.WebUtil;

// 2 trang dung chung 1 Servlet:
//   /admin/PostServlet            -> admin/notice_manager.jsp (tin tuc, thong bao, noi quy)
//   /admin/PostServlet?type=form  -> admin/form_manager.jsp   (bieu mau, co upload file)
// them / sua lam trong hop thoai (modal) cua chinh trang danh sach
@WebServlet("/admin/PostServlet")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)   // file toi da 5MB
public class AdminPostServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        boolean form = "form".equals(request.getParameter("type"));
        request.setAttribute("postList", new PostBO().getPostsForAdmin(form));
        request.getRequestDispatcher(form ? "/admin/form_manager.jsp" : "/admin/notice_manager.jsp")
               .forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        PostBO postBO = new PostBO();

        // 1. doc o chon file - CHI khi form la multipart (form Thong bao khong co o file)
        Part part = null;
        String contentType = request.getContentType();
        if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
            try {
                part = request.getPart("file");
            } catch (Exception e) {                                     // file qua 5MB
                WebUtil.redirect(request, response, "/admin/PostServlet?type=form", "loi", "File tải lên tối đa 5MB!");
                return;
            }
        }

        String action = WebUtil.trim(request.getParameter("action"));
        String back = "form".equals(request.getParameter("category")) || "form".equals(request.getParameter("type"))
                    ? "/admin/PostServlet?type=form" : "/admin/PostServlet";

        if (action.equals("delete")) {
            String loi = postBO.deletePost(WebUtil.toInt(request.getParameter("id")));
            if (loi == null) WebUtil.redirect(request, response, back, "ok", "Đã xóa!");
            else WebUtil.redirect(request, response, back, "loi", loi);
            return;
        }

        // 2. gom du lieu form vao Post
        User user = (User) request.getAttribute("currentUser");
        Post post = new Post();
        post.setId(WebUtil.toInt(request.getParameter("id")));          // input hidden, 0 / rong = them moi
        post.setTitle(WebUtil.trim(request.getParameter("title")));
        post.setContent(WebUtil.trim(request.getParameter("content")));
        post.setCategory(WebUtil.trim(request.getParameter("category")));
        post.setPublished(request.getParameter("published") != null);  // checkbox: co tick moi gui len
        post.setAuthorId(user.getId());
        String fileName = UploadUtil.getFileName(part);                  // "" = khong chon file moi

        // 3. kiem tra truoc -> dung moi luu file -> roi moi ghi CSDL
        String loi = postBO.checkPost(post, fileName);
        if (loi == null && !fileName.isEmpty()) {
            String newName = UploadUtil.save(part, getServletContext().getRealPath("/uploads/forms"));
            if (newName == null) loi = "Lưu file thất bại, vui lòng thử lại!";
            else post.setFileUrl("uploads/forms/" + newName);
        }
        if (loi == null) loi = postBO.savePost(post);

        if (loi == null) WebUtil.redirect(request, response, back, "ok",
                (post.getId() == 0 ? "Đã thêm: " : "Đã cập nhật: ") + post.getTitle());
        else WebUtil.redirect(request, response, back, "loi", loi);
    }
}
```

> Khác bản cũ ở 3 chỗ: (1) chỉ gọi `getPart` khi form là `multipart` — form Thông báo không có ô file, gọi `getPart` sẽ lỗi; (2) checkbox đọc bằng `!= null` nên `value="true"` hay `value="on"` đều được; (3) lỗi thì redirect về trang danh sách (không còn `post-form.jsp` riêng).

**`HomeServlet.java`** (thay cả file — thêm danh sách góp ý công khai):
```java
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.bo.FeedbackBO;
import model.bo.PostBO;
import util.WebUtil;

// trang guest/home.jsp (mo trong iframe cua index_guest.html va index_user.jsp)
@WebServlet("/HomeServlet")
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String category = WebUtil.trim(request.getParameter("category"));   // "" = tat ca (tru bieu mau)
        request.setAttribute("category", category);
        request.setAttribute("postList", new PostBO().getPublishedPosts(category));
        request.setAttribute("feedbackList", new FeedbackBO().getPublishedFeedbacks());
        request.getRequestDispatcher("/guest/home.jsp").forward(request, response);
    }
}
```

### 4.7. Biên dịch

Chạy `build.bat` → phải thấy `=== Bien dich xong ===`. Lỗi `cannot find symbol` thường do quên 1 hàm ở mục 4.3–4.5.

---

## 5. Sửa từng trang JSP

Mỗi trang: (1) thêm đầu trang mục 3.1, (2) thay khối thông báo bằng `<jsp:include page="/layouts/message.jsp" />`, (3) đổi URL + `name` theo 3.2, 3.3, rồi làm thêm phần riêng dưới đây.

### 5.1. `guest/index_guest.html`

File `.html` không dùng được `${ctx}` → dùng đường dẫn tương đối `../`:

| Đang có | Đổi thành |
|---|---|
| `href="home.jsp"`, `home.jsp#gioi-thieu`, `home.jsp#bang-gia`, `home.jsp#feedback` | `../HomeServlet`, `../HomeServlet#gioi-thieu`, … |
| `href="forms.jsp"` | `../FormServlet` |
| `<iframe src="home.jsp" ...>` | `<iframe src="../HomeServlet" ...>` |
| `../auth/login.jsp`, `../auth/register.jsp` | `../LoginServlet`, `../SignupServlet` |

### 5.2. `guest/home.jsp` — nhận `postList`, `feedbackList`

```jsp
<c:forEach var="p" items="${postList}">
    ...
        <span class="notice-date">${p.createdAtText}</span>
        <h4><c:out value="${p.title}" /></h4>
        <p><c:out value="${p.content}" /></p>
    ...
</c:forEach>
```

Khối góp ý (đang ghi `👤 ${fb.title}` — `title` là tiêu đề, không phải tên người gửi):

```jsp
<c:forEach var="fb" items="${feedbackList}">
    ...
        <strong class="feedback-author">👤 <c:out value="${fb.fullName}" /></strong>
        <span class="feedback-date">${fb.createdAtText}</span>
    ...
    <p class="feedback-content"><strong><c:out value="${fb.title}" /></strong> — "<c:out value="${fb.content}" />"</p>
    <c:if test="${not empty fb.reply}">
        <p class="feedback-content"><em>Ban quản lý: <c:out value="${fb.reply}" /></em></p>
    </c:if>
</c:forEach>
```

### 5.3. `guest/forms.jsp` — nhận `formList`

Phần `<c:forEach>` đã đúng (`${f.title}`, `${f.content}`, `${ctx}/${f.fileUrl}`) → chỉ bọc `<c:out>` cho `title`, `content`, đổi chữ nút "Mở file PDF" → "Tải về" (file mẫu là `.docx`). **Xóa** 4 mẫu ghi cứng trong `<c:if test="${empty formList}">` (các file `assets/pdf/*.pdf` không tồn tại), thay bằng `<p>Chưa có biểu mẫu nào.</p>`.

### 5.4. `auth/login.jsp`

- `action="${ctx}/LoginServlet"`; khối `error`/`success` → `message.jsp`.
- Link "Đăng ký ngay" → `${ctx}/SignupServlet`. Ô username đã dùng `${param.username}` → đăng nhập sai vẫn giữ chữ đã gõ.
- Phiên đăng nhập hết hạn thì `AuthFilter` đẩy về trang login **bên trong iframe**. Thêm vào cuối `<script>` để trang login luôn mở toàn cửa sổ:

```js
if (window.top !== window.self) window.top.location.href = window.location.href;
```

### 5.5. `auth/register.jsp`

- `action="${ctx}/SignupServlet"`, đổi `name` theo 3.3, các `value="${param.xxx}"` đổi tên theo (`${param.studentCode}`, `${param.fullName}`).
- Thêm ô địa chỉ (không bắt buộc):

```jsp
<div class="auth-group full-col">
    <label for="address">Địa chỉ thường trú</label>
    <input type="text" id="address" name="address" maxlength="255" value="${fn:escapeXml(param.address)}">
</div>
```

- JS kiểm tra phía trình duyệt nếu đang đọc `document.getElementsByName('full_name')`… thì đổi tên theo (đọc bằng `id` thì không cần đổi).
- Link "Đăng nhập tại đây" → `${ctx}/LoginServlet`.

### 5.6. Trang khung `user/index_user.jsp`, `admin/index_admin.jsp`

| Menu | `href` mới |
|---|---|
| SV: Trang chủ (và `iframe src`) | `${ctx}/user/RegistrationServlet` |
| SV: Đăng ký phòng | `${ctx}/user/RoomServlet` |
| SV: Feedback | `${ctx}/user/FeedbackServlet` |
| SV + Admin: Hồ sơ | `${ctx}/account/ProfileServlet` |
| SV: Thông báo và giới thiệu | `${ctx}/HomeServlet` |
| SV: Biểu mẫu | `${ctx}/FormServlet` |
| Admin: Người dùng (và `iframe src`) | `${ctx}/admin/UserServlet` |
| Admin: Phòng | `${ctx}/admin/RoomServlet` |
| Admin: Đơn đăng ký & yêu cầu | `${ctx}/admin/RegistrationServlet` |
| Admin: Thông báo & nội quy | `${ctx}/admin/PostServlet` |
| Admin: Biểu mẫu | `${ctx}/admin/PostServlet?type=form` |
| Admin: **Góp ý** (thêm mới, copy 1 dòng `<a>` có sẵn) | `${ctx}/admin/FeedbackServlet` |
| Đăng xuất | `${ctx}/LogoutServlet` (thêm `target="_top"` để thoát cả khung) |

Lời chào: `<c:out value="${currentUser.fullName}" />`.

### 5.7. `user/dashboard_user.jsp` — nhận `currentReg`, `payment`, `requestList`, `pendingRequest`, `canCancel`

Bao 2 thẻ trên cùng bằng điều kiện "đã có đơn chưa":

```jsp
<c:choose>
    <c:when test="${empty currentReg}">
        <div class="dash-card">
            <p>Bạn chưa có đơn đăng ký nào. <a href="${ctx}/user/RoomServlet">Đăng ký phòng ngay →</a></p>
        </div>
    </c:when>
    <c:otherwise>
        ... 2 thẻ "Đếm ngược" và "Chi phí phòng" ...
    </c:otherwise>
</c:choose>
```

Trong 2 thẻ, thay các biểu thức có giá trị mẫu:

| Đang có | Đổi thành |
|---|---|
| `currentReg.building.concat(' - Phòng ').concat(currentReg.roomNumber)` | `${currentReg.roomText}` |
| `currentReg.checkInDate.concat(' - ').concat(currentReg.checkOutDate)` | `${currentReg.stayText}` (`LocalDate` không có hàm `concat` → lỗi) |
| `currentReg.priceFormatted` | `${currentReg.priceText}` |
| `currentPeriod` | `${payment.label}` |
| `periodFeeFormatted` | `${payment.feeText}` |
| `deadlineDisplay` | `${payment.deadlineText}` |
| JS `paymentDeadlineIso` | `${payment.deadlineIso}` |

`payment` rỗng khi đơn **chưa duyệt** → bọc phần tiền bằng `<c:if test="${not empty payment}">`, trường hợp còn lại in `Đơn đang chờ duyệt (${currentReg.statusLabel})`. `${payment.last}` = `true` → thay dòng "Hạn đóng tiền đợt tiếp theo" bằng "Đây là đợt đóng tiền cuối". JS đếm ngược: chỉ chạy khi có hạn:

```js
const deadlineStr = "${payment.deadlineIso}";
if (deadlineStr) { /* ... code dem nguoc dang co ... */ }
```

Bảng yêu cầu: `${req.typeLabel}` (đã có trong bean), `${req.requestedDateText}`, `<c:out value="${req.reason}" />`, `<c:out value="${req.adminNote}" />`.

Form gửi yêu cầu:

```jsp
<form id="requestForm" action="${ctx}/user/RegistrationServlet" method="POST">
    <input type="hidden" name="action" value="request">
    <input type="hidden" name="registrationId" value="${currentReg.id}">
    ... select name="type", input type="date" name="requestedDate", textarea name="reason" ...
```

Nút "+ Gửi yêu cầu" chỉ hiện khi `${not empty currentReg and currentReg.status == 'approved' and empty pendingRequest}`. (Tùy chọn) nút hủy đơn khi `${canCancel}`: form POST `action=cancel`, `registrationId`.

### 5.8. `user/room_register.jsp` — nhận `roomList`, `activeRegistration`

- Form đăng ký: `action="${ctx}/user/RoomServlet"`, `name="room_id"` → `name="roomId"`.
- Giá: `${r.priceText} / tháng`; mô tả `<c:out value="${r.description}" />`.
- Xóa 2 thẻ phòng mẫu trong `<c:if test="${empty roomList}">`, thay bằng `<p>Hiện không còn phòng phù hợp với giới tính của bạn.</p>`.
- Đã có đơn còn hiệu lực thì không cho đăng ký thêm:

```jsp
<c:if test="${not empty activeRegistration}">
    <p>Bạn đang có đơn #${activeRegistration.id} (${activeRegistration.statusLabel}) — xem ở Trang chủ.</p>
</c:if>
...
<c:if test="${empty activeRegistration}">
    <button type="button" class="btn btn-blue btn-full" onclick="openRegModal('${r.id}', '${r.roomNumber}')">Đăng ký phòng này</button>
</c:if>
```

### 5.9. `user/feedback_user.jsp` — nhận `feedbackList`

- `action="${ctx}/user/FeedbackServlet"` + `<input type="hidden" name="action" value="send">`; giữ `name="title"`, `name="content"`.
- Gửi lỗi → Servlet gọi lại `doGet` (forward) nên giữ được chữ đã gõ: `value="${fn:escapeXml(param.title)}"`, `<textarea ...><c:out value="${param.content}" /></textarea>`.
- Thêm bảng "Góp ý của tôi" dưới form:

```jsp
<c:forEach var="f" items="${feedbackList}">
    <div class="dash-card" style="margin-top:15px;">
        <strong><c:out value="${f.title}" /></strong> · <small>${f.createdAtText}</small>
        <p><c:out value="${f.content}" /></p>
        <c:choose>
            <c:when test="${f.replied}"><p><em>Ban quản lý (${f.repliedAtText}): <c:out value="${f.reply}" /></em></p></c:when>
            <c:otherwise>
                <form method="post" action="${ctx}/user/FeedbackServlet" onsubmit="return confirm('Xóa góp ý này?')">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="${f.id}">
                    <button type="submit" class="btn">Xóa (chưa được trả lời)</button>
                </form>
            </c:otherwise>
        </c:choose>
    </div>
</c:forEach>
```

### 5.10. `user/profile_user.jsp`, `admin/profile_admin.jsp`

- `action="${ctx}/account/ProfileServlet"`.
- Mọi `${not empty sessionScope.user ? sessionScope.user.xxx : 'mẫu'}` → `${fn:escapeXml(currentUser.xxx)}`; `gender` chọn sẵn: `${currentUser.gender == 'male' ? 'selected' : ''}`.
- Đổi `name` theo 3.3; thêm ô địa chỉ và 2 ô mật khẩu:

```jsp
<div class="form-group">
    <label>Địa chỉ thường trú</label>
    <input type="text" name="address" maxlength="255" value="${fn:escapeXml(currentUser.address)}">
</div>
<div class="form-group">
    <label>Mật khẩu hiện tại (chỉ nhập khi muốn đổi mật khẩu)</label>
    <input type="password" name="oldPassword">
</div>
<%-- o "mat khau moi" co san: doi name="new_password" thanh name="newPassword" --%>
<div class="form-group">
    <label>Nhập lại mật khẩu mới</label>
    <input type="password" name="confirmPassword">
</div>
```

### 5.11. `admin/room_manager.jsp` — mẫu đầy đủ cho các trang quản lý (nhận `roomList`)

**Thanh lọc** → biến thành form GET (backend lọc được theo tòa, giới tính, trạng thái; ô "tìm số phòng" bỏ đi hoặc giữ làm lọc bằng JS):

```jsp
<form class="filter-bar" method="get" action="${ctx}/admin/RoomServlet">
    <select name="building"> <option value="">-- Lọc theo Tòa nhà --</option> ... </select>
    <select name="genderType"> ... </select>
    <select name="status"> ... </select>
    <input type="submit" value="Tìm kiếm" class="btn find-btn">
</form>
```

**`<tbody>`** — xóa 2 dòng mẫu, thay bằng:

```jsp
<c:forEach var="r" items="${roomList}">
    <tr>
        <td><strong><c:out value="${r.roomNumber}" /></strong></td>
        <td><c:out value="${r.building}" /></td>
        <td>${r.genderText}</td>
        <td>${r.occupied} / ${r.capacity}</td>
        <td><strong>${r.available}</strong></td>
        <td class="text-price">${r.priceText}</td>
        <td>
            <c:choose>
                <c:when test="${r.status == 'open'}"><span class="badge badge-available">Đang mở</span></c:when>
                <c:otherwise><span class="badge badge-maintenance">Đang đóng</span></c:otherwise>
            </c:choose>
        </td>
        <td><c:out value="${r.description}" /></td>
        <td class="action-btns">
            <button type="button" class="btn-sm btn-edit"
                    data-id="${r.id}"
                    data-roomnumber="${fn:escapeXml(r.roomNumber)}"
                    data-building="${fn:escapeXml(r.building)}"
                    data-gendertype="${r.genderType}"
                    data-capacity="${r.capacity}"
                    data-price="${r.price}"
                    data-status="${r.status}"
                    data-description="${fn:escapeXml(r.description)}"
                    onclick="openEditRoom(this)">Sửa</button>
            <form method="post" action="${ctx}/admin/RoomServlet" style="display:inline"
                  onsubmit="return confirm('Xóa phòng ${fn:escapeXml(r.roomNumber)}?')">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="${r.id}">
                <button type="submit" class="btn-sm btn-delete">Xóa</button>
            </form>
        </td>
    </tr>
</c:forEach>
<c:if test="${empty roomList}">
    <tr><td colspan="9" style="text-align:center;">Không có phòng nào.</td></tr>
</c:if>
```

**Form trong hộp thoại**:

```jsp
<form id="roomForm" method="POST" action="${ctx}/admin/RoomServlet">
    <input type="hidden" name="action" value="save">
    <input type="hidden" name="id" id="room_id">      <%-- rong = them moi --%>
    ... name="roomNumber" ... name="genderType" ... (cac o khac giu nguyen name)
```

**JS**: xóa 2 dòng `form.action = '.../admin/add-room'` và `form.action = '.../admin/update-room'` (action đã cố định trên thẻ form; thêm hay sửa phân biệt bằng `id` rỗng hay có số). Hàm `openEditRoom` đọc `btn.dataset...` giữ nguyên.

> 4 trang quản lý còn lại làm **đúng khuôn này**: `<c:forEach>` thay dòng mẫu → nút Sửa mang `data-*` → hộp thoại có `action` cố định + `<input type="hidden" name="action" value="...">` → nút Xóa là form POST.

### 5.12. `admin/register_manager.jsp` — nhận `registrationList`, `requestList`

**Bảng 1 — đơn** (`<c:forEach var="g" items="${registrationList}">`):

| Cột | In |
|---|---|
| Mã đơn | `#${g.id}` |
| Sinh viên (MSSV) | `<strong><c:out value="${g.fullName}" /></strong> (${g.studentCode})` |
| Phòng | `${g.roomText}` |
| Ngày nhận – trả | `${g.stayText}` |
| Ghi chú SV | `<c:out value="${empty g.note ? '—' : g.note}" />` |
| Trạng thái | `${g.statusLabel}` (badge: `pending` → `badge-maintenance`, `approved` → `badge-available`, còn lại `badge-full`) |
| Thao tác | chỉ hiện nút khi đơn còn hiệu lực `${g.activeToday}` (đơn đã duyệt nhưng đã hết hạn thì không hủy được); `data-id="${g.id}"`, `data-status="${g.status}"`, `data-checkin="${g.checkInDate}"`, `data-checkout="${g.checkOutDate}"` (`LocalDate` in ra `2026-12-01` — đúng dạng `<input type="date">` cần) |

Hộp thoại duyệt:

```jsp
<form id="approveRegForm" action="${ctx}/admin/RegistrationServlet" method="POST">
    <input type="hidden" name="id" id="reg_id">
    <select name="action" id="regStatus" onchange="toggleRegDates()" required>
        <option value="approve">Duyệt đơn</option>
        <option value="reject">Từ chối đơn</option>
        <option value="cancel">Hủy đơn</option>
    </select>
    ... name="checkInDate" ... name="checkOutDate" ... name="adminNote" ...
```

JS `toggleRegDates` / `openRegModal`: đổi các so sánh `'approved'` → `'approve'`, `'rejected'` → `'reject'`, `'cancelled'` → `'cancel'`. Gợi ý trong `openRegModal`: đơn `approved` thì chọn sẵn `cancel` (đơn đã duyệt chỉ hủy được, không duyệt lại).

**Bảng 2 — yêu cầu** (`<c:forEach var="q" items="${requestList}">`): `#${q.id}`, `<c:out value="${q.fullName}" />`, `${q.roomNumber}`, `${q.typeLabel}`, `${q.requestedDateText}` (rỗng với `cancel`), `<c:out value="${q.reason}" />`, trạng thái; nút xử lý chỉ khi `${q.status == 'pending'}`.

```jsp
<form id="processReqForm" action="${ctx}/admin/RequestServlet" method="POST">
    <input type="hidden" name="id" id="req_id">
    <select name="action" id="req_status" required>
        <option value="approve">Đồng ý</option>
        <option value="reject">Từ chối</option>
    </select>
    <input type="text" name="adminNote" ...>
```

### 5.13. `admin/user_manager.jsp` — nhận `userList`, `keyword`

- Thanh tìm kiếm → `<form class="filter-bar" method="get" action="${ctx}/admin/UserServlet">`, ô tìm `name="keyword" value="${fn:escapeXml(keyword)}"`. Lọc giới tính: backend không lọc, có thể lọc ngay trong vòng lặp `<c:if test="${empty param.gender or u.gender == param.gender}">` (đặt `name="gender"` cho select).
- Dòng: `${u.id}`, `<c:out value="${u.username}" />`, `${u.studentCode}`, `<c:out value="${u.fullName}" />`, `${u.genderText}`, `<c:out value="${u.email}" />`, `${u.phone}`; nút Sửa với `data-*` như mẫu (`data-fullname="${fn:escapeXml(u.fullName)}"`…). Admin không xóa được chính mình → ẩn nút xóa khi `${u.id == currentUser.id}`.
- Hộp thoại: `action="${ctx}/admin/UserServlet"` + `<input type="hidden" name="action" value="update">`, đổi `name` theo 3.3. (Tùy chọn) thêm ô `name="address"` — không có ô này thì địa chỉ được giữ nguyên.
- Xóa: form POST `action=delete`, `id` (BO chặn xóa người đã có đơn / đã viết bài).

### 5.14. `admin/notice_manager.jsp` — nhận `postList` (chỉ tin tức, thông báo, nội quy)

- Dòng: `${p.id}`, `${p.categoryLabel}`, `<c:out value="${p.title}" />`, badge `${p.published ? 'Công khai' : 'Bản nháp'}`, `${p.createdAtText}`; nút Sửa: `data-id`, `data-title="${fn:escapeXml(p.title)}"`, `data-category="${p.category}"`, `data-content="${fn:escapeXml(p.content)}"`, `data-published="${p.published}"`.
- Nút Xóa (đang là `<button>` không làm gì) → form POST `action=delete`, `id`.
- Hộp thoại: `<form id="postForm" method="POST" action="${ctx}/admin/PostServlet">` + `<input type="hidden" name="action" value="save">`; checkbox `name="is_published"` → `name="published"`.
- Thanh lọc chuyên mục: backend không lọc trang admin → bỏ, hoặc lọc trong vòng lặp `<c:if test="${empty param.category or p.category == param.category}">`.

### 5.15. `admin/form_manager.jsp` — nhận `postList` (chỉ biểu mẫu)

- Dòng: `<c:forEach var="p" items="${postList}" varStatus="loop">` → `${loop.index + 1}`, `<c:out value="${p.title}" />`, `<c:out value="${p.content}" />`, link `<a href="${ctx}/${p.fileUrl}" target="_blank" class="pdf-link">Xem file ↗</a>`; nút Sửa `data-id`, `data-title`, `data-desc="${fn:escapeXml(p.content)}"`.
- Xóa: form POST `action=delete`, `id` **và** `<input type="hidden" name="type" value="form">` (để xóa xong quay về đúng trang Biểu mẫu).
- Hộp thoại:

```jsp
<form id="pdfForm" method="POST" enctype="multipart/form-data" action="${ctx}/admin/PostServlet">
    <input type="hidden" name="action" value="save">
    <input type="hidden" name="category" value="form">
    <input type="hidden" name="published" value="on">
    <input type="hidden" name="id" id="form_id">
    ... <textarea name="content" id="form_desc" ...> ...
    <input type="file" name="file" id="form_file" accept=".pdf,.doc,.docx">   <%-- bo "required" --%>
```

- JS: xóa `form.action = 'add-form'` / `'update-form'`; `openAddForm` đặt `document.getElementById('form_file').required = true;`, `openEditForm` đặt `= false` (sửa mà không chọn file = giữ file cũ).

### 5.16. `admin/feedback_manager.jsp` — trang mới (nhận `feedbackList`, `status`)

Tạo file mới, dùng đúng class CSS của các trang admin khác:

```jsp
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${ctx}/assets/css/base.css">
    <link rel="stylesheet" href="${ctx}/assets/css/admin.css">
</head>
<body>

<div class="page-wrapper">
    <div class="page-header">
        <h3>Góp Ý Của Sinh Viên (Feedbacks)</h3>
    </div>

    <jsp:include page="/layouts/message.jsp" />

    <%-- bo loc: status = new | replied | "" (tat ca) --%>
    <div class="filter-bar">
        <a href="${ctx}/admin/FeedbackServlet?status=new" class="btn ${status == 'new' ? 'btn-blue' : ''}">Chưa trả lời</a>
        <a href="${ctx}/admin/FeedbackServlet?status=replied" class="btn ${status == 'replied' ? 'btn-blue' : ''}">Đã trả lời</a>
        <a href="${ctx}/admin/FeedbackServlet?status=" class="btn ${empty status ? 'btn-blue' : ''}">Tất cả</a>
    </div>

    <div class="table-card">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Sinh viên (MSSV)</th>
                    <th>Tiêu đề / Nội dung</th>
                    <th>Gửi lúc</th>
                    <th>Trả lời của Admin</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
            <c:forEach var="f" items="${feedbackList}">
                <tr>
                    <td>${f.id}</td>
                    <td><strong><c:out value="${f.fullName}" /></strong> (<c:out value="${f.studentCode}" />)</td>
                    <td><strong><c:out value="${f.title}" /></strong><br><c:out value="${f.content}" /></td>
                    <td>${f.createdAtText}</td>
                    <td><em><c:out value="${not empty f.reply ? f.reply : '—'}" /></em></td>
                    <td>
                        <c:choose>
                            <c:when test="${f.replied}"><span class="badge badge-available">Đã trả lời</span></c:when>
                            <c:otherwise><span class="badge badge-maintenance">Chưa trả lời</span></c:otherwise>
                        </c:choose>
                        <c:if test="${f.published}"><br><span class="badge badge-available">Công khai</span></c:if>
                    </td>
                    <td class="action-btns">
                        <button type="button" class="btn-sm btn-edit"
                                data-id="${f.id}" data-reply="${fn:escapeXml(f.reply)}"
                                onclick="openReply(this)">Trả lời</button>

                        <%-- cong khai / an: chi gop y da tra loi moi cong khai duoc (FeedbackBO kiem tra) --%>
                        <form method="post" action="${ctx}/admin/FeedbackServlet" style="display:inline">
                            <input type="hidden" name="id" value="${f.id}">
                            <input type="hidden" name="status" value="${fn:escapeXml(status)}">
                            <input type="hidden" name="action" value="${f.published ? 'hide' : 'publish'}">
                            <button type="submit" class="btn-sm btn-edit">${f.published ? 'Ẩn' : 'Công khai'}</button>
                        </form>

                        <form method="post" action="${ctx}/admin/FeedbackServlet" style="display:inline"
                              onsubmit="return confirm('Xóa góp ý #${f.id}?')">
                            <input type="hidden" name="id" value="${f.id}">
                            <input type="hidden" name="status" value="${fn:escapeXml(status)}">
                            <input type="hidden" name="action" value="delete">
                            <button type="submit" class="btn-sm btn-delete">Xóa</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty feedbackList}">
                <tr><td colspan="7" style="text-align:center;">Không có góp ý nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="modal-backdrop" id="replyModal">
    <div class="modal-box">
        <div class="modal-header">
            <h4 id="replyTitle">Trả Lời Góp Ý</h4>
            <button type="button" class="btn-close" onclick="closeModal('replyModal')">✕</button>
        </div>
        <form method="post" action="${ctx}/admin/FeedbackServlet">
            <input type="hidden" name="action" value="reply">
            <input type="hidden" name="id" id="reply_id">
            <input type="hidden" name="status" value="${fn:escapeXml(status)}">
            <div class="form-group">
                <label>Nội dung trả lời *</label>
                <textarea name="reply" id="reply_text" rows="4" maxlength="1000" required></textarea>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn" onclick="closeModal('replyModal')">Hủy</button>
                <button type="submit" class="btn btn-blue">Gửi trả lời</button>
            </div>
        </form>
    </div>
</div>

<script>
    function closeModal(id) { document.getElementById(id).classList.remove('show'); }

    function openReply(btn) {
        document.getElementById('replyTitle').innerText = 'Trả Lời Góp Ý #' + btn.dataset.id;
        document.getElementById('reply_id').value = btn.dataset.id;
        document.getElementById('reply_text').value = btn.dataset.reply || '';
        document.getElementById('replyModal').classList.add('show');
    }
</script>

</body>
</html>
```

---

## 6. Kiểm thử sau khi ghép

Build → Publish → mở `http://localhost:8080/Website_KTX/guest/index_guest.html`.

| Tài khoản | Làm gì | Kết quả đúng |
|---|---|---|
| guest | Trang chủ | 3 tin thật từ CSDL (không có biểu mẫu), góp ý #1 kèm trả lời |
| guest | Menu Biểu mẫu | 2 biểu mẫu, bấm tải được `.docx` |
| guest | Gõ thẳng `/Website_KTX/admin/RoomServlet` | Bị đẩy về trang đăng nhập |
| guest | Đăng ký `sv006`, mật khẩu nhập lại sai | Báo đỏ "Mật khẩu nhập lại không khớp!", các ô đã gõ vẫn còn |
| `sv001` / `123456` | Đăng nhập | Vào `index_user.jsp`, chào "Nguyễn Văn An" |
| `sv001` | Trang chủ (dashboard) | A101, 01/09/2026 - 20/12/2026, 500.000đ / tháng, Đợt 1, **2.000.000đ**, có yêu cầu #4 đang chờ → không hiện nút gửi yêu cầu |
| `sv005` (Hùng) | Trang chủ | "Đơn đang chờ duyệt", không có phần tiền |
| `sv004` (Dung, nữ) | Đăng ký phòng | Chỉ thấy B101 → gửi đơn → báo xanh |
| `sv002` | Feedback: gửi tiêu đề `<b>test</b>` | Lưu được; ở trang admin hiện **nguyên chữ** `<b>test</b>` (không in đậm) → chống XSS đúng |
| `sv001` | Hồ sơ: đổi mật khẩu, nhập sai mật khẩu cũ | "Mật khẩu cũ không đúng!" |
| `admin` | Đăng nhập | Vào `index_admin.jsp`, trang đầu là danh sách người dùng thật |
| `admin` | Phòng: thêm A103 sức chứa 0 | Báo đỏ "Sức chứa phải từ 1 đến 20!" |
| `admin` | Đơn: duyệt đơn #7 vào 01/12/2026 → 30/06/2027 | Báo xanh, A101 còn 2 chỗ |
| `admin` | Đơn: hủy đơn #1 để trống lý do | "Vui lòng nhập lý do hủy đơn!" |
| `admin` | Yêu cầu #4: đồng ý | Đơn #1 có ngày trả 30/06/2027 |
| `admin` | Biểu mẫu: thêm, chọn file `.pdf` | Có trong danh sách, guest tải được |
| `admin` | Góp ý: công khai #2 khi chưa trả lời | "Chỉ công khai được góp ý đã trả lời!" |
| `admin` | Người dùng: sửa MSSV của sv002 trùng sv001 | "MSSV đã được dùng cho tài khoản khác!" |
| `admin` | Bấm Đăng xuất | Thoát cả khung, về trang guest |

---

## 7. Lỗi thường gặp khi ghép

| Lỗi | Nguyên nhân / cách sửa |
|---|---|
| Trang hiện nhưng bảng **trống** / toàn dữ liệu mẫu | Menu hoặc iframe đang trỏ thẳng tới `.jsp` → trỏ tới Servlet (mục 3.2) |
| `The absolute uri: [jakarta.tags.core] cannot be resolved` | Thiếu 2 file JSTL trong `WEB-INF/lib` (mục 0) |
| `PropertyNotFoundException: Property [priceText] not found on type [model.bean.Room]` | Chưa thêm getter ở mục 4.3, hoặc chưa build + Publish lại |
| `MethodNotFoundException: concat` | EL gọi `.concat` trên `LocalDate` → dùng `${currentReg.stayText}` |
| Đăng nhập xong vẫn chào "Sinh viên" | JSP còn dùng `${sessionScope.user...}` → `${currentUser...}` (mục 3.4) |
| Bấm Lưu mà Servlet nhận toàn `null` / "Thao tác không hợp lệ!" | Thiếu `<input type="hidden" name="action" ...>`, hoặc `name` còn kiểu `full_name` (mục 3.3) |
| Lưu bài thông báo báo "File tải lên tối đa 5MB!" | Đang dùng `AdminPostServlet` bản cũ (gọi `getPart` với form không có file) → thay bằng bản ở 4.6b |
| Upload biểu mẫu: mọi ô `null` | Form thiếu `enctype="multipart/form-data"` |
| Phiên hết hạn, trang login hiện lọt trong iframe | Thêm dòng script ở mục 5.4 |
| Chữ `<script>` người dùng gõ chạy được | Quên `<c:out>` / `fn:escapeXml` (mục 3.6) |
