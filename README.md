# Đồ án: Phát triển hệ thống thông tin giải trí ô tô tích hợp AI, giao tiếp ECU qua CAN và chẩn đoán UDS

## 1. Tổng quan

### Tên đề tài

**Phát triển hệ thống thông tin giải trí ô tô tích hợp AI, giao tiếp ECU
qua CAN và chẩn đoán UDS**

### Mục tiêu

Xây dựng một mô hình hệ thống điện tử ô tô thu nhỏ, trong đó:

-   Raspberry Pi đóng vai trò **IVI (In-Vehicle Infotainment)**.
-   Qt/QML được sử dụng để xây dựng giao diện người dùng trên màn hình
    cảm ứng.
-   AI được tích hợp để tạo trợ lý thông minh/điều khiển bằng giọng nói
    và hỗ trợ diễn giải thông tin xe.
-   2 STM32 đóng vai trò **ECU**.
-   Các ECU giao tiếp qua **CAN Bus**.
-   Raspberry Pi giao tiếp với ECU thông qua CAN interface.
-   Raspberry Pi đóng vai trò **Diagnostic Tester/Client** để thực hiện
    chẩn đoán UDS.
-   ECU có thể được tổ chức theo tư duy **AUTOSAR Classic** ở phía
    embedded.

Mục tiêu cuối cùng là tạo một hệ thống có thể trình diễn theo chuỗi:

``` text
Người dùng
    ↓
Qt/QML IVI
    ↓
AI Assistant
    ↓
C++ Backend
    ↓
CAN / UDS
    ↓
CAN Bus
    ↓
STM32 ECU
    ↓
Sensor / Actuator
```

------------------------------------------------------------------------

# 2. Kiến trúc tổng thể

``` text
                         AUTOMOTIVE SYSTEM
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│                    RASPBERRY PI 4 / 4B                      │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐  │
│  │                    Qt / QML IVI                       │  │
│  │                                                       │  │
│  │ Home | Music | Phone | Navigation | Bluetooth        │  │
│  │ Vehicle | Diagnostics | Settings | AI Assistant      │  │
│  └─────────────────────────┬─────────────────────────────┘  │
│                            │                                │
│                      C++ Backend                            │
│                            │                                │
│             ┌──────────────┼──────────────┐                 │
│             │              │              │                 │
│           Audio         Bluetooth       AI                  │
│             │              │              │                 │
│             └──────────────┼──────────────┘                 │
│                            │                                │
│                       CAN / UDS                             │
└────────────────────────────┼────────────────────────────────┘
                             │
                         CAN Interface
                             │
═════════════════════════════╪═════════════════════════════════
                             │
                          CAN BUS
                             │
            ┌────────────────┼─────────────────┐
            │                │                 │
            ▼                ▼                 ▼
      ┌──────────┐    ┌──────────┐      ┌──────────┐
      │ ECU #1   │    │ ECU #2   │      │ ECU #3   │
      │ Powertrain│    │ Body/Safety│    │ Other ECU│
      │ STM32     │    │ STM32     │    │ STM32    │
      └──────────┘    └──────────┘      └──────────┘
            │                │                 │
       Sensors/          Switches/        Diagnostics
       Actuators         Actuators
```

------------------------------------------------------------------------

# 3. Vai trò của từng nền tảng

## 3.1 Raspberry Pi

Raspberry Pi 4/4B là máy tính trung tâm của IVI.

Nhiệm vụ:

-   Chạy Linux.
-   Chạy Qt/QML.
-   Hiển thị giao diện trên màn hình 7 inch.
-   Xử lý touch.
-   Chạy audio/media.
-   Bluetooth.
-   Kết nối mạng.
-   Chạy AI client/backend.
-   Giao tiếp CAN.
-   Thực hiện UDS diagnostic.
-   Hiển thị trạng thái xe và thông tin chẩn đoán.

Raspberry Pi **không cần chạy AUTOSAR Classic**.

Trong kiến trúc của đồ án:

``` text
STM32 = ECU embedded / automotive control
Raspberry Pi = IVI + Diagnostic Tester
```

------------------------------------------------------------------------

# 4. Màn hình IVI

Màn hình mục tiêu đã thống nhất là màn hình khoảng **7 inch, độ phân
giải 1024×600**, cảm ứng điện dung và hỗ trợ nhiều điểm chạm.

Màn hình có thể kết nối Raspberry Pi qua HDMI cho hình ảnh và USB/GPIO
tùy loại controller cho touch.

Mục tiêu UI:

``` text
Resolution: 1024 × 600
Aspect ratio: ~16:9
Touch: Capacitive
Target: Automotive IVI
```

Giao diện phải được thiết kế để thao tác bằng ngón tay:

-   Nút đủ lớn.
-   Khoảng cách giữa các nút hợp lý.
-   Không đặt control quan trọng quá sát mép.
-   Thông tin quan trọng dễ đọc khi nhìn nhanh.
-   Hạn chế text quá nhỏ.
-   Navigation giữa các page rõ ràng.

------------------------------------------------------------------------

# 5. Phần mềm IVI

## 5.1 Qt/QML

Qt/QML chịu trách nhiệm giao diện.

Các page chính:

``` text
Home
Music
Phone
Navigation
Bluetooth
Settings
```

Có thể mở rộng:

``` text
Vehicle
Diagnostics
AI Assistant
Camera
Climate
```

### Home

Hiển thị:

-   Thời gian.
-   Ngày.
-   Tình trạng Bluetooth.
-   Media đang phát.
-   Thông tin xe.
-   Speed.
-   RPM.
-   Nhiệt độ.
-   Các cảnh báo.
-   Shortcut đến các chức năng.

### Music

Chức năng:

-   Play/pause.
-   Next/previous.
-   Progress.
-   Volume.
-   Playlist.
-   Album/artwork.

### Phone

Chức năng dự kiến:

-   Bluetooth phone connection.
-   Contacts.
-   Recent calls.
-   Incoming call.
-   Call UI.
-   End call.

### Navigation

Ban đầu có thể tập trung vào UI:

-   Map.
-   Current position.
-   Route.
-   Destination.
-   Navigation information.

Nếu chưa có map engine hoàn chỉnh, có thể dùng mock data để trình diễn
UI.

### Bluetooth

Hiển thị:

-   Bluetooth ON/OFF.
-   Device scan.
-   Paired devices.
-   Connection state.
-   Connected phone.

### Settings

Các nhóm:

-   Display.
-   Audio.
-   Bluetooth.
-   Network.
-   Vehicle.
-   Diagnostics.
-   System information.

------------------------------------------------------------------------

# 6. Splash / Loader

Khi IVI khởi động:

``` text
Raspberry Pi boot
       ↓
Qt application
       ↓
Automotive Splash
       ↓
Initialize services
       ↓
CAN
Bluetooth
Audio
AI
       ↓
Home
```

Loader có thể mang phong cách automotive:

``` text
          CAR SYSTEM

             🚗
        ───────────────>

        SYSTEM LOADING

        CAN          ✓
        AUDIO        ✓
        BLUETOOTH    ✓
        AI           ✓
```

Animation đơn giản có thể làm trực tiếp bằng QML.

Animation phức tạp có thể sử dụng Lottie hoặc asset animation.

------------------------------------------------------------------------

# 7. Kiến trúc source code IVI

Đề xuất:

``` text
automotive-ivi/
│
├── CMakeLists.txt
├── README.md
│
├── src/
│   ├── main.cpp
│   │
│   ├── controllers/
│   │   ├── VehicleController.cpp
│   │   ├── VehicleController.h
│   │   ├── MusicController.cpp
│   │   ├── MusicController.h
│   │   ├── BluetoothController.cpp
│   │   ├── BluetoothController.h
│   │   ├── PhoneController.cpp
│   │   ├── PhoneController.h
│   │   ├── NavigationController.cpp
│   │   └── NavigationController.h
│   │
│   ├── can/
│   │   ├── CanManager.cpp
│   │   ├── CanManager.h
│   │   ├── CanMessage.cpp
│   │   └── CanMessage.h
│   │
│   ├── uds/
│   │   ├── UdsClient.cpp
│   │   ├── UdsClient.h
│   │   ├── UdsSession.cpp
│   │   └── UdsSession.h
│   │
│   ├── ai/
│   │   ├── AiAssistant.cpp
│   │   ├── AiAssistant.h
│   │   └── VoicePipeline.cpp
│   │
│   └── services/
│       ├── AudioService.cpp
│       ├── AudioService.h
│       ├── BluetoothService.cpp
│       ├── BluetoothService.h
│       └── NetworkService.cpp
│
├── qml/
│   ├── Main.qml
│   │
│   ├── pages/
│   │   ├── HomePage.qml
│   │   ├── MusicPage.qml
│   │   ├── PhonePage.qml
│   │   ├── NavigationPage.qml
│   │   ├── BluetoothPage.qml
│   │   ├── SettingsPage.qml
│   │   ├── VehiclePage.qml
│   │   └── DiagnosticsPage.qml
│   │
│   ├── components/
│   ├── overlays/
│   ├── animations/
│   └── theme/
│
├── assets/
│   ├── icons/
│   ├── images/
│   ├── fonts/
│   ├── animations/
│   └── sounds/
│
├── config/
│   ├── can/
│   ├── uds/
│   └── system/
│
├── tests/
│
└── docs/
```

Nguyên tắc:

``` text
qml/      → UI
src/      → C++ logic
can/      → CAN
uds/      → UDS
ai/       → AI
assets/   → resource
config/   → configuration
tests/    → testing
docs/     → documentation
```

------------------------------------------------------------------------

# 8. Workflow phát triển

Không cần lập trình trực tiếp trên Raspberry Pi.

Workflow:

``` text
Developer PC
    │
    ├── Qt Creator
    ├── C++
    ├── QML
    └── Git
         │
         ▼
      GitHub
         │
         ▼
 Raspberry Pi
```

Phần lớn UI có thể phát triển trên host PC.

Raspberry Pi được dùng để test:

-   Resolution 1024×600.
-   Touch.
-   GPU rendering.
-   Audio.
-   Bluetooth.
-   CAN.
-   Boot.
-   Performance.
-   Full-screen kiosk mode.

------------------------------------------------------------------------

# 9. CAN Bus

CAN là backbone giao tiếp giữa các ECU.

Ví dụ:

``` text
ECU Powertrain
      │
      │
      ├──── Speed
      ├──── RPM
      └──── Engine temperature
               │
               ▼
              CAN
               │
               ▼
          Raspberry Pi
```

ECU Body:

``` text
Door
Light
Fan
Window
```

ECU Safety:

``` text
Seatbelt
Airbag status
Safety warnings
```

------------------------------------------------------------------------

# 10. CAN hardware

Có thể xây dựng CAN interface theo hai hướng.

## 10.1 MCP2515

MCP2515 là **CAN controller**.

Nó cần CAN transceiver đi kèm hoặc bên ngoài.

``` text
Raspberry Pi SPI
      ↓
MCP2515 CAN Controller
      ↓
CAN Transceiver
      ↓
CANH / CANL
```

## 10.2 SN65HVD230 / TJA1050

Đây là CAN transceiver.

Kiến trúc:

``` text
MCU / CAN Controller
        ↓
CAN Transceiver
        ↓
CANH / CANL
```

Cần chú ý logic voltage của module khi kết nối với Raspberry Pi/STM32.

------------------------------------------------------------------------

# 11. CAN Bus topology

Không nối kiểu star tùy ý.

Mô hình demo:

``` text
120Ω                         120Ω
 │                             │
ECU #1 ───── ECU #2 ───── ECU #3 ───── Raspberry Pi
 │
CANH
CANL
```

Hai đầu bus cần termination phù hợp.

Các node giữa bus không cần thêm termination 120Ω nếu toàn mạng chỉ có
hai đầu được terminate.

------------------------------------------------------------------------

# 12. ECU STM32

STM32 được sử dụng để mô phỏng ECU thực tế.

Có thể chia:

## ECU #1 --- Powertrain ECU

Chức năng:

-   Vehicle speed.
-   RPM.
-   Engine temperature.
-   Engine status.
-   Các signal powertrain khác.

Ví dụ:

``` text
Speed = 72 km/h
RPM = 2100
Coolant = 87°C
```

## ECU #2 --- Body/Safety ECU

Chức năng:

-   Door status.
-   Seatbelt.
-   Light.
-   Fan.
-   Safety state.

Ví dụ:

``` text
Door = CLOSED
Seatbelt = ON
Fan = ON
```

## ECU #3 --- Diagnostic ECU

Có thể dùng một ECU thực hiện UDS server, hoặc UDS server được tích hợp
vào một ECU hiện có.

------------------------------------------------------------------------

# 13. AUTOSAR Classic

AUTOSAR Classic phù hợp nhất với phía ECU embedded.

Kiến trúc conceptual:

``` text
STM32
→ ECU
→ AUTOSAR Classic concept

Raspberry Pi
→ IVI
→ Linux + Qt/QML + C++
```

------------------------------------------------------------------------

# 14. UDS

UDS = Unified Diagnostic Services.

Raspberry Pi đóng vai trò Diagnostic Tester/Client.

STM32 ECU đóng vai trò Diagnostic Server.

``` text
Raspberry Pi
Diagnostic Tester
       │
       │ UDS
       │
       ▼
     CAN
       │
       ▼
STM32 ECU
Diagnostic Server
```

Các service ưu tiên:

  SID    Service                        Mục đích
  ------ ------------------------------ ---------------------------
  0x10   Diagnostic Session Control     Chuyển diagnostic session
  0x11   ECU Reset                      Reset ECU
  0x14   Clear Diagnostic Information   Xóa DTC
  0x19   Read DTC Information           Đọc DTC
  0x22   Read Data By Identifier        Đọc dữ liệu
  0x27   Security Access                Cơ chế security
  0x2E   Write Data By Identifier       Ghi dữ liệu

Không nhất thiết phải triển khai tất cả ngay từ đầu.

MVP:

``` text
0x10
0x19
0x22
0x14
```

Sau đó mở rộng:

``` text
0x11
0x27
0x2E
```

------------------------------------------------------------------------

# 15. CAN + UDS

UDS không phải là một physical bus riêng.

Trong đồ án:

``` text
UDS
 ↓
ISO-TP
 ↓
CAN
 ↓
CANH / CANL
```

Với các message UDS dài hơn một CAN frame, ISO-TP được dùng để phân mảnh
và ghép message.

Kiến trúc:

``` text
UDS Application
       ↓
    ISO-TP
       ↓
     CAN
       ↓
   CAN Driver
```

------------------------------------------------------------------------

# 16. Diagnostic flow

Ví dụ người dùng vào:

``` text
Diagnostics
```

Sau đó chọn:

``` text
Read DTC
```

Luồng:

``` text
QML
 ↓
UdsClient
 ↓
ISO-TP
 ↓
CAN
 ↓
STM32
 ↓
UDS Server
 ↓
DTC
 ↓
CAN
 ↓
ISO-TP
 ↓
UdsClient
 ↓
QML
```

UI:

``` text
┌──────────────────────────────────┐
│          DIAGNOSTICS             │
│                                  │
│ ECU: Body ECU                    │
│                                  │
│ DTC: 0x1234                      │
│ Status: ACTIVE                   │
│                                  │
│ Description: Door signal error  │
│                                  │
│ [Clear DTC]      [Read Again]    │
└──────────────────────────────────┘
```

------------------------------------------------------------------------

# 17. AI Assistant

AI là lớp tương tác thông minh trên IVI.

Một pipeline có thể là:

``` text
Microphone
    ↓
Speech-to-Text
    ↓
LLM
    ↓
Intent / Tool
    ↓
Vehicle / CAN / UDS / Media
    ↓
Result
    ↓
Text-to-Speech
```

Ví dụ:

``` text
User:
"Xe đang chạy bao nhiêu?"

        ↓

STT

        ↓

LLM / Intent

        ↓

VehicleStatus.getSpeed()

        ↓

CAN signal

        ↓

72 km/h

        ↓

TTS

        ↓

"Xe đang chạy 72 km/h."
```

------------------------------------------------------------------------

# 18. AI + UDS

Đây là một demo nổi bật.

Người dùng:

> "Xe có lỗi gì không?"

AI:

``` text
Intent = CHECK_DIAGNOSTIC
```

Backend:

``` text
UdsClient.readDtc()
```

ECU:

``` text
DTC = ...
```

AI nhận kết quả và giải thích cho người dùng.

``` text
ECU raw data
      ↓
Diagnostic parser
      ↓
DTC information
      ↓
AI
      ↓
Human-readable explanation
```

AI không nên tự quyết định dữ liệu chẩn đoán. Dữ liệu gốc phải đến từ
UDS/ECU; AI chủ yếu làm lớp hiểu ngôn ngữ và giải thích.

------------------------------------------------------------------------

# 19. AI + CAN

AI cũng có thể truy vấn vehicle signals.

Ví dụ:

``` text
"Đèn xe đang bật không?"

        ↓

AI Intent

        ↓

VehicleStatus

        ↓

CAN signal

        ↓

Light = ON

        ↓

AI response
```

Hoặc:

``` text
"Bật quạt."

        ↓

AI Intent

        ↓

Body ECU command

        ↓

CAN

        ↓

STM32

        ↓

Fan ON
```

Việc điều khiển thực tế phải được giới hạn bởi logic ECU và các điều
kiện an toàn; AI không được trực tiếp điều khiển actuator ở tầng thấp.

------------------------------------------------------------------------

# 20. Hardware tổng thể

## 20.1 Raspberry Pi

Thiết bị trung tâm:

-   Raspberry Pi 4 / 4B.
-   RAM tùy phiên bản.
-   microSD/SSD.
-   Nguồn 5V phù hợp.
-   HDMI display.
-   USB/Bluetooth/Wi-Fi.
-   CAN interface.

## 20.2 Display

-   7 inch.
-   1024×600.
-   Capacitive touch.
-   HDMI input.
-   Phù hợp Raspberry Pi.

## 20.3 STM32

Dùng cho:

-   ECU Body.
-   ECU Safety.
-   ECU Powertrain.
-   UDS Server.

## 20.4 CAN

Có thể sử dụng:

-   MCP2515 + CAN transceiver cho các thiết bị không có CAN controller.
-   SN65HVD230 hoặc transceiver tương đương.
-   TJA1050 trong các node phù hợp.

Cần kiểm tra voltage level và termination của từng module trước khi kết
nối.

------------------------------------------------------------------------

# 21. Thiết bị và phần cứng phụ trợ đã thảo luận

Một số phần cứng từng được thảo luận trong quá trình xây dựng hệ thống
embedded có thể dùng cho các module phụ trợ/prototype, nhưng không nhất
thiết thuộc core IVI.

## ESP32-S3

ESP32-S3 đã được dùng trong các prototype khác của hệ thống:

-   ESP32-S3 N16R8.
-   Flash 16 MB.
-   PSRAM 8 MB.
-   INMP441 microphone.
-   MAX98357 amplifier.
-   I2S 16 kHz.

Nếu dùng ESP32-S3 trong đồ án này, nó phù hợp làm **AI voice peripheral
/ audio prototype**, còn STM32 vẫn có thể giữ vai trò ECU automotive.

## Audio

Prototype audio đã sử dụng:

``` text
INMP441
   ↓
I2S
   ↓
ESP32-S3
   ↓
MAX98357
   ↓
Speaker
```

Phần này có thể được thay thế hoặc tích hợp với Raspberry Pi tùy kiến
trúc cuối cùng.

------------------------------------------------------------------------

# 22. Phần cứng ESP32-S3 khác đã thảo luận

Một board ESP32-S3 có các IC:

``` text
1. NA2204
   ADC 24-bit
   SPI

2. MB85RC256VPNF
   FRAM 256 Kbit
   I2C

3. PCF85063TP
   RTC
   I2C

4. MP2658GQ
   Battery Charger
```

Các IC này phù hợp để nghiên cứu một embedded board/power subsystem
riêng.

Chúng không bắt buộc cho core IVI/CAN/UDS.

------------------------------------------------------------------------

# 23. Raspberry Pi cooling

Đã xem xét quạt 3010 5V:

-   Kích thước khoảng 30×30×10 mm.
-   Điện áp khoảng 5V.
-   Dòng nhỏ.

Quạt có thể được dùng để làm mát Raspberry Pi nếu nhiệt độ khi chạy
IVI/AI cao.

Đối với quạt nhỏ loại này, cần xác định đúng dòng thực tế của quạt và
khả năng cấp dòng của nguồn/GPIO trước khi đấu trực tiếp.

Nếu chỉ cần bật/tắt quạt và dòng nằm trong khả năng GPIO/driver phù hợp
thì có thể điều khiển đơn giản; với tải vượt khả năng GPIO cần
transistor/MOSFET hoặc driver.

------------------------------------------------------------------------

# 24. Nguồn điện

Hệ thống prototype có thể có nhiều rail:

``` text
12V vehicle-like supply
        │
        ├── Raspberry Pi supply
        │       ↓
        │      5V
        │
        ├── STM32
        │       ↓
        │      3.3V
        │
        └── CAN / peripherals
```

Nếu mô phỏng hệ thống ô tô bằng nguồn bench/adapter:

-   Không cấp 12V trực tiếp vào Raspberry Pi.
-   Dùng buck converter phù hợp.
-   Xác định dòng tối đa.
-   Tách nguồn logic và tải công suất khi cần.
-   Đảm bảo GND chung giữa các thiết bị theo kiến trúc CAN.

Đã từng xem xét buck converter điều chỉnh 0--36V, tối đa khoảng 5A cho
các prototype nguồn.

------------------------------------------------------------------------

# 25. Kiến trúc phần mềm hoàn chỉnh

``` text
┌───────────────────────────────────────────────────────┐
│                    Qt / QML UI                        │
│                                                       │
│ Home | Music | Phone | Nav | Bluetooth | Vehicle     │
│ Diagnostics | Settings | AI                           │
└───────────────────────────┬───────────────────────────┘
                            │
                       Qt/C++ API
                            │
┌───────────────────────────▼───────────────────────────┐
│                    Application                        │
│                                                       │
│ VehicleController                                     │
│ MusicController                                       │
│ BluetoothController                                   │
│ PhoneController                                       │
│ NavigationController                                  │
│ DiagnosticsController                                 │
│ AiAssistant                                           │
└───────────────┬─────────────────────┬─────────────────┘
                │                     │
                ▼                     ▼
        ┌───────────────┐     ┌───────────────┐
        │ CAN Manager   │     │ UDS Client    │
        └───────┬───────┘     └───────┬───────┘
                │                     │
                └──────────┬──────────┘
                           ▼
                        SocketCAN
                           │
                           ▼
                    CAN Interface
                           │
═══════════════════════════╪════════════════════════════
                           │
                         CAN BUS
                           │
              ┌────────────┼────────────┐
              ▼            ▼            ▼
          Powertrain     Body        Safety
            ECU          ECU          ECU
           STM32        STM32        STM32
```

------------------------------------------------------------------------

# 26. Data flow: vehicle signal

Ví dụ Speed:

``` text
Speed Sensor / Simulation
          ↓
      STM32 ECU
          ↓
    Application SWC
          ↓
        RTE
          ↓
        BSW/COM
          ↓
        CAN Driver
          ↓
        CAN Bus
          ↓
      Raspberry Pi
          ↓
      SocketCAN
          ↓
      CanManager
          ↓
  VehicleController
          ↓
          QML
          ↓
      72 km/h
```

------------------------------------------------------------------------

# 27. Data flow: UDS

``` text
User
 ↓
DiagnosticsPage.qml
 ↓
DiagnosticsController
 ↓
UdsClient
 ↓
ISO-TP
 ↓
SocketCAN
 ↓
CAN
 ↓
STM32 UDS Server
 ↓
DTC / DID data
 ↓
CAN
 ↓
ISO-TP
 ↓
UdsClient
 ↓
DiagnosticsController
 ↓
QML
```

------------------------------------------------------------------------

# 28. Data flow: AI

``` text
Microphone
    ↓
STT
    ↓
AI / LLM
    ↓
Intent
    ↓
Tool / Controller
    ├── VehicleController
    ├── MusicController
    ├── BluetoothController
    └── DiagnosticsController
             ↓
        CAN / UDS
             ↓
            ECU
```

------------------------------------------------------------------------

# 29. Mục tiêu MVP

Không nên làm toàn bộ hệ thống ngay lập tức.

## Phase 1 --- IVI UI

``` text
[ ] Qt/QML setup
[ ] 1024×600 UI
[ ] Home
[ ] Music
[ ] Phone
[ ] Navigation
[ ] Bluetooth
[ ] Settings
[ ] Splash/Loader
[ ] Dark theme
[ ] Light theme
```

## Phase 2 --- CAN

``` text
[ ] Raspberry Pi CAN interface
[ ] STM32 CAN node
[ ] CAN frame TX
[ ] CAN frame RX
[ ] Vehicle speed signal
[ ] RPM signal
[ ] Door signal
[ ] Fan signal
```

## Phase 3 --- Vehicle UI

``` text
[ ] Vehicle status page
[ ] Speed
[ ] RPM
[ ] Temperature
[ ] Door
[ ] Seatbelt
[ ] Fan
```

## Phase 4 --- UDS

``` text
[ ] ISO-TP
[ ] UDS 0x10
[ ] UDS 0x22
[ ] UDS 0x19
[ ] UDS 0x14
[ ] Diagnostics UI
```

## Phase 5 --- AI

``` text
[ ] Speech-to-text
[ ] LLM
[ ] Intent handling
[ ] Text-to-speech
[ ] Vehicle query
[ ] Music command
[ ] Diagnostic query
```

## Phase 6 --- Integration

``` text
[ ] AI → CAN
[ ] AI → UDS
[ ] IVI → ECU
[ ] ECU → IVI
[ ] Full demo scenario
```

------------------------------------------------------------------------

# 30. Demo cuối cùng

Một demo tốt có thể diễn ra như sau:

### Demo 1 --- Vehicle status

``` text
Raspberry Pi
    ↓
Vehicle page
    ↓
Read CAN
    ↓
STM32
    ↓
Speed = 72 km/h
    ↓
UI displays 72 km/h
```

### Demo 2 --- Control

``` text
User:
"Bật quạt."

    ↓

AI

    ↓

CAN command

    ↓

Body ECU

    ↓

Fan ON
```

### Demo 3 --- Diagnostic

``` text
User:
"Xe có lỗi không?"

    ↓

AI

    ↓

UDS 0x19

    ↓

ECU

    ↓

DTC

    ↓

AI explanation

    ↓

IVI displays diagnostic result
```

### Demo 4 --- Full integration

``` text
Voice
 ↓
AI
 ↓
Intent
 ↓
CAN / UDS
 ↓
STM32 ECU
 ↓
Vehicle state
 ↓
Qt/QML
 ↓
User
```

Đây là phần có giá trị nhất của đồ án vì chứng minh các subsystem thực
sự hoạt động cùng nhau.

------------------------------------------------------------------------

# 31. Testing

## CAN testing

Kiểm tra:

-   CAN bitrate.
-   CAN ID.
-   DLC.
-   Payload.
-   TX/RX.
-   Error frame.
-   Bus termination.
-   Multiple nodes.

## UDS testing

Kiểm tra:

-   Positive response.
-   Negative response.
-   Timeout.
-   Session.
-   DTC.
-   DID.
-   ISO-TP multi-frame.

## IVI testing

Kiểm tra:

-   Touch.
-   Resolution.
-   Page transition.
-   Startup.
-   Memory usage.
-   CPU/GPU usage.
-   Audio.
-   Bluetooth.

## AI testing

Kiểm tra:

-   STT accuracy.
-   Intent detection.
-   Tool calling.
-   Wrong commands.
-   Timeout.
-   Offline/error state.

------------------------------------------------------------------------

# 32. Những phần không nên trộn với nhau

### Không để QML truy cập CAN trực tiếp

Sai:

``` text
QML → CAN
```

Nên:

``` text
QML
 ↓
Controller
 ↓
CAN Manager
 ↓
SocketCAN
```

### Không để AI điều khiển hardware trực tiếp

Sai:

``` text
LLM → GPIO
```

Nên:

``` text
LLM
 ↓
Intent
 ↓
Controller
 ↓
Validated command
 ↓
CAN / UDS
 ↓
ECU
```

### Không đưa AUTOSAR Classic vào Raspberry Pi chỉ để "cho giống automotive"

Đúng:

``` text
STM32 → ECU → AUTOSAR Classic concept
Raspberry Pi → IVI → Linux + Qt/QML
```

------------------------------------------------------------------------

# 33. Phân chia repository

Có thể tách thành hai repository chính.

## Repository 1

``` text
automotive-ivi
```

Nội dung:

``` text
Raspberry Pi
Qt/QML
C++
AI
CAN client
UDS client
Bluetooth
Audio
IVI UI
```

## Repository 2

``` text
automotive-ecu
```

Nội dung:

``` text
STM32
ECU firmware
CAN
UDS server
Application
RTE-like layer
BSW-like layer
MCAL/HAL
```

Nếu nhiều ECU cần firmware khác nhau:

``` text
automotive-ecu/
├── common/
├── ecu-powertrain/
├── ecu-body/
├── ecu-safety/
└── uds/
```

------------------------------------------------------------------------

# 34. Công nghệ dự kiến

  Thành phần           Công nghệ
  -------------------- --------------------------------------------------
  IVI hardware         Raspberry Pi 4/4B
  Display              7 inch, 1024×600, capacitive touch
  OS                   Linux
  UI                   Qt / QML
  Backend              C++
  Build                CMake
  Version control      Git / GitHub
  ECU                  STM32
  Automotive network   CAN
  CAN interface        MCP2515 + transceiver hoặc CAN interface phù hợp
  CAN transceiver      SN65HVD230 / TJA1050 tùy node
  Diagnostics          UDS
  Transport            ISO-TP over CAN
  AI                   STT + LLM + TTS
  Voice hardware       microphone/audio subsystem
  Bluetooth            Linux/Qt backend
  Audio                Linux/Qt multimedia hoặc backend phù hợp

------------------------------------------------------------------------

# 35. Kết quả mong đợi

Sau khi hoàn thành, hệ thống có thể:

1.  Khởi động thành một giao diện IVI automotive.
2.  Hiển thị UI trên màn hình 1024×600.
3.  Điều khiển bằng touch.
4.  Phát media.
5.  Kết nối Bluetooth.
6.  Hiển thị trạng thái xe.
7.  Nhận dữ liệu từ STM32 qua CAN.
8.  Gửi command đến ECU qua CAN.
9.  Thực hiện UDS diagnostic.
10. Đọc DTC.
11. Xóa DTC.
12. Đọc data identifier.
13. Tích hợp voice AI.
14. Cho phép AI truy vấn vehicle data.
15. Cho phép AI kích hoạt các chức năng hợp lệ thông qua controller.
16. Giải thích thông tin diagnostic bằng ngôn ngữ tự nhiên.

------------------------------------------------------------------------

# 36. Ý nghĩa kỹ thuật của đồ án

Đồ án kết hợp nhiều tầng kỹ thuật:

``` text
Application
     │
     ├── AI
     ├── IVI
     └── Diagnostics
            │
            ▼
Middleware
     │
     ├── Qt/QML
     ├── C++
     ├── CAN
     └── UDS
            │
            ▼
Embedded ECU
     │
     ├── STM32
     ├── CAN
     ├── UDS Server
     └── AUTOSAR concepts
            │
            ▼
Hardware
     │
     ├── CAN transceiver
     ├── Sensors
     └── Actuators
```

Điểm quan trọng là đồ án không chỉ xây dựng một giao diện đẹp mà tạo ra
một **hệ thống automotive có tương tác giữa HMI, AI, mạng ECU và
diagnostic**.

------------------------------------------------------------------------

# 37. Tóm tắt một câu

> **Raspberry Pi 4/4B chạy Qt/QML làm trung tâm IVI; STM32 đóng vai trò
> các ECU; CAN là mạng giao tiếp; UDS cung cấp chức năng chẩn đoán; AI
> tạo lớp trợ lý thông minh giúp người dùng tương tác với hệ thống xe
> bằng ngôn ngữ tự nhiên.**

------------------------------------------------------------------------

# 38. Roadmap đề xuất

``` text
                    PROJECT START
                         │
                         ▼
                ┌─────────────────┐
                │ Qt/QML IVI UI   │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ C++ Architecture│
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ Raspberry Pi CAN│
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ STM32 CAN ECU   │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ Multiple ECUs   │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ UDS + ISO-TP    │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ Diagnostics UI  │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ AI Assistant    │
                └────────┬────────┘
                         │
                         ▼
                ┌─────────────────┐
                │ Full Integration│
                └────────┬────────┘
                         │
                         ▼
                    FINAL DEMO
```

# 39. Kết luận

Hệ thống được định hướng theo mô hình automotive thực tế:

-   **STM32** đảm nhiệm ECU và các chức năng điều khiển embedded.
-   **CAN** kết nối các ECU.
-   **UDS** cung cấp diagnostic.
-   **Raspberry Pi** đảm nhiệm IVI và diagnostic tester.
-   **Qt/QML** cung cấp HMI.
-   **AI** cung cấp lớp tương tác thông minh.
-   **AUTOSAR Classic** được áp dụng ở phía ECU theo mức độ phù hợp với
    phạm vi đồ án.

Cấu trúc này giúp đồ án vừa có phần **embedded**, vừa có **automotive
communication**, vừa có **HMI**, **AI**, và **diagnostics**, đồng thời
giữ ranh giới kiến trúc rõ ràng giữa ECU và IVI.
