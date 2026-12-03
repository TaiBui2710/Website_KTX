# Website_KTX

## Yêu cầu môi trường

- **JDK 21** (`JAVA_HOME` hoặc có `javac` trong `PATH`).
- **Apache Tomcat 10.1+** (dùng `jakarta.servlet.*`; Tomcat 9 trở xuống dùng `javax.servlet.*` sẽ không chạy được).
- **MySQL / MariaDB** (cổng mặc định `3306`), đã import `database/dormitory.sql` để tạo cơ sở dữ liệu `dormitory` và dữ liệu mẫu.
  > Lưu ý: tệp `database/dormitory.sql` sẽ xóa và tạo lại cơ sở dữ liệu `dormitory` nếu đã tồn tại.

---

## Cách chạy dự án trên Windows

Dự án không ép buộc dùng chung một IDE hay một vị trí cài Tomcat. Bạn có thể chọn **1 trong 3 cách** dưới đây:

### Cách 1: Dùng Tomcat 10 cài sẵn bên ngoài *(khuyên dùng nếu máy cài nhiều bản Tomcat)*

1. Tạo tệp `local.env.bat` ở thư mục gốc dự án (tệp này đã nằm trong `.gitignore`, không đẩy lên Git):

   ```bat
   set "TOMCAT_HOME=D:\path\to\apache-tomcat-10.1.xx"
   rem Tuy chon:
   rem set "JAVA_HOME=C:\Program Files\Java\jdk-21"
   rem set "TOMCAT_HTTP_PORT=8180"
   rem set "TOMCAT_SHUTDOWN_PORT=8185"
   ```

2. Mở terminal tại thư mục `Website_KTX` và chạy:

   ```powershell
   .\start_tomcat.bat
   ```

3. Truy cập: <http://localhost:8180/Website_KTX/guest/index_guest.html>
4. Để dừng Tomcat:

   ```powershell
   .\start_tomcat.bat stop
   ```

> `build.bat` và `start_tomcat.bat` tự dò theo thứ tự: `TOMCAT_HOME` (`local.env.bat` / biến môi trường) → `.tomcat\` → `CATALINA_HOME` → `C:\xampp\tomcat`, đồng thời kiểm tra `servlet-api.jar` để chắc chắn đúng Tomcat 10+ (`jakarta.servlet`). Sau khi sửa code Java, dừng và chạy lại `.\start_tomcat.bat` để biên dịch lại.

---

### Cách 2: Dùng Tomcat 10 portable ngay trong thư mục `.tomcat`

1. Tải bản Core ZIP của [Tomcat 10.1](https://tomcat.apache.org/download-10.cgi) và giải nén vào thư mục `.tomcat\` bên cạnh `build.bat` (đảm bảo có `.tomcat\bin\catalina.bat` và `.tomcat\lib\servlet-api.jar`; `.tomcat/` đã được `.gitignore` bỏ qua).
2. Chạy `.\start_tomcat.bat` và mở <http://localhost:8180/Website_KTX/guest/index_guest.html>.

---

### Cách 3: Chạy trực tiếp qua IDE (VS Code / Eclipse / IntelliJ)

- Thư mục `.vscode/`, `.idea/`, `.settings/`, `.classpath`, `.project` đều đã nằm trong `.gitignore` để tránh xung đột đường dẫn giữa các máy.
- Bạn có thể tự cấu hình **Source path** là `src`, **Output path** là `WebContent/WEB-INF/classes`, thêm các file `.jar` trong `WebContent/WEB-INF/lib/` và `servlet-api.jar` + `jsp-api.jar` từ Tomcat 10.1 của máy bạn.
- Nếu dùng **VS Code**, bạn có thể tạo tệp `.vscode/settings.json` cục bộ theo mẫu:

  ```json
  {
  	"java.project.referencedLibraries": [
  		"D:/path/to/apache-tomcat-10.1.xx/lib/servlet-api.jar",
  		"D:/path/to/apache-tomcat-10.1.xx/lib/jsp-api.jar",
  		"WebContent/WEB-INF/lib/*.jar"
  	],
  	"java.project.sourcePaths": ["src"]
  }
  ```

---

## Cấu hình Database (nếu khác mặc định XAMPP)

Mặc định `DBConnect.java` kết nối tới:
- URL: `jdbc:mysql://localhost:3306/dormitory?characterEncoding=UTF-8`
- User: `root`
- Password: *(rỗng)*

Nếu máy bạn dùng cổng, user hoặc mật khẩu MySQL khác:
- **Cách 1 (file cục bộ)**: Sao chép [WebContent/WEB-INF/db.local.properties.example](WebContent/WEB-INF/db.local.properties.example) thành `WebContent/WEB-INF/db.local.properties` *(đã được `.gitignore` bỏ qua và nằm trong `WEB-INF` nên Tomcat chặn truy cập từ trình duyệt)* rồi chỉnh lại giá trị.
- **Cách 2 (biến môi trường)**: Đặt `DB_URL`, `DB_USER`, `DB_PASS` (ưu tiên cao hơn file `.properties`).

---

## Lưu ý cho thành viên nhóm khi `git pull`

- Tệp `.vscode/settings.json` đã được bỏ theo dõi khỏi Git (`git rm --cached`) và thư mục `.vscode/` đã đưa vào `.gitignore`.
- Khi bạn `git pull` lần đầu sau cập nhật này, Git sẽ xóa `.vscode/settings.json` cũ trong thư mục làm việc của bạn. Nếu bạn đang dùng VS Code, chỉ cần tạo lại `.vscode/settings.json` theo mẫu ở **Cách 3** ở trên (hoặc chạy bằng `.\start_tomcat.bat`).
