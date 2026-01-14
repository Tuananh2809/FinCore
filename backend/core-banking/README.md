# Module A: Core Banking Service 🏦

Dịch vụ lõi (Core Domain) chịu trách nhiệm quản lý Sổ cái (Ledger), Tài khoản và xử lý Giao dịch tài chính.

## 🛠️ Tech Stack & Dependencies

Dự án được khởi tạo với **Spring Boot 3.5.9** (Stable LTS).

| Công nghệ | Thư viện (Artifact) | Mục đích sử dụng (Why?) |
| :--- | :--- | :--- |
| **Language** | Java 21 | Sử dụng Virtual Threads và Record patterns mới nhất. |
| **Database** | `spring-boot-starter-data-jpa` | ORM để thao tác với PostgreSQL. |
| **Migration** | `flyway-core` | Quản lý version DB (Versioning), tự động chạy script SQL khi start app. |
| **Messaging** | `spring-kafka` | Giao tiếp bất đồng bộ (Async) với Payment Gateway. |
| **Cache/Lock** | `spring-boot-starter-data-redis` | Dùng Redis để Distributed Lock (chống Race Condition) và Cache số dư. |
| **Utils** | `lombok` | Giảm boilerplate code (Getter/Setter/Constructor). |
| **Validation** | `spring-boot-starter-validation` | Kiểm tra input đầu vào (Amount > 0, NotNull...). |

## 🚀 Getting Started

### 1. Prerequisites (Yêu cầu)
* Java 21 SDK
* Docker (để chạy Postgres, Kafka, Redis)

### 2. Environment Setup
Copy file cấu hình mẫu và điền thông số môi trường của bạn:
```bash
cp .env.example .env

# Chạy trực tiếp bằng Maven Wrapper
./mvnw spring-boot:run
```

---

## 🧪 Testing
* Unit Test: ./mvnw test

* Health Check: GET http://localhost:8080/actuator/health


---

### 3. Xử lý file `HELP.md` (Rác của quá trình generate) 🗑️

Khi bạn generate xong, Spring Initializr thường tặng kèm 1 file tên là `HELP.md`.
* **Hành động của Senior:** Mở nó ra, thấy link nào hay (ví dụ link trỏ đến docs của Kafka) thì copy dán vào phần "Reference" ở cuối file `README.md` bên trên.
* Sau đó: **XÓA THẲNG TAY file `HELP.md`**. Đừng để rác trong nhà.

### ✅ Tóm lại

Bạn chỉ cần tạo duy nhất file **`backend/core-banking/README.md`** với nội dung như trên.
Đó là cách làm chuyên nghiệp: **Gọn gàng, Đủ ý, và Gắn liền với Code.**