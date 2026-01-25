# Technical Specification: Cross-Platform Network Scanner

## 1. Technical Context

### 1.1 Technology Stack
- **Framework**: Flutter (Dart)
  - Rationale: Single codebase for Windows, Linux, Android, macOS. Modern UI capabilities.
- **Core Dependencies**:
  - `network_info_plus`: For retrieving device IP/Subnet.
  - `dart_ping` (or similar logic): For ping sweeps.
  - `pdf`: For PDF export.
  - `csv`: For CSV export.
  - `excel`: For XLS export.
  - `path_provider`: For file system access.
  - `file_picker`: For saving/loading files.
  - `shared_preferences` / `json_annotation`: For local persistence.

### 1.2 System Requirements
- Android 5.0+, Windows 10+, macOS 10.14+, Linux (Debian-based preferred).
- Network permission required.

## 2. Implementation Approach

### 2.1 Architecture Overview

```
netscan/
├── lib/
│   ├── main.dart            # Entry point
│   ├── core/
│   │   ├── models/          # Data models (Device, ScanResult)
│   │   ├── services/        # Logic (Scanner, Storage, Export)
│   │   └── utils/           # Helpers
│   ├── ui/
│   │   ├── screens/         # UI Screens (Home, Details)
│   │   └── widgets/         # Reusable widgets
│   └── app.dart             # App configuration
├── pubspec.yaml             # Dependencies
└── test/                    # Unit tests
```

### 2.2 Module Design

#### 2.2.1 Scanner Service (`core/services/scanner_service.dart`)
- **`scanNetwork(String subnet)`**:
  - Generates list of IPs in subnet.
  - Pings each IP (using system ping or TCP handshake to common port if ping fails/restricted).
  - Returns stream of `Device` objects.
- **`scanPorts(String ip, List<int> ports)`**:
  - Tries to open TCP socket to target IP:Port.
  - Returns list of open ports.

#### 2.2.2 Storage Service (`core/services/storage_service.dart`)
- **`saveScan(ScanResult result)`**: Serializes result to JSON and saves to local file/shared prefs.
- **`loadScans()`**: Retrieves list of saved scans.

#### 2.2.3 Export Service (`core/services/export_service.dart`)
- **`exportToCsv(ScanResult result)`**
- **`exportToJson(ScanResult result)`**
- **`exportToPdf(ScanResult result)`**
- **`exportToHtml(ScanResult result)`**
- **`exportToXls(ScanResult result)`**
- Uses `file_picker` to let user choose save location (Desktop) or `share_plus` (Mobile).

#### 2.2.4 Data Models
- **`Device`**: `String ip`, `String? hostname`, `List<int> openPorts`, `bool isOnline`.
- **`ScanResult`**: `DateTime timestamp`, `List<Device> devices`.

### 2.3 UI Design (Flutter)
- **Home Screen**:
  - Top bar: "Network Scanner".
  - Main area: List of found devices (IP, Icon, Status).
  - Bottom bar / Floating Action Button: "Scan", "Stop".
  - Drawer/Menu: "Export", "Load Scan", "Saved Scans".
- **Device Details**:
  - Shows IP, Hostname.
  - Button: "Scan Ports".
  - List of open ports/services.

## 3. Delivery Phases

### Phase 1: Project Setup & UI Skeleton
- Initialize Flutter project.
- Create UI layout (AppBar, List, Buttons).

### Phase 2: Core Scanning Logic
- Implement IP calculation.
- Implement Ping/Connect logic.
- Connect logic to UI.

### Phase 3: Port Scanning
- Implement Port Scanner.
- Update UI to show ports.

### Phase 4: Export & Storage
- Implement Export Service (CSV, JSON, etc.).
- Implement Storage Service (Save/Load).
- Add UI controls for these features.

### Phase 5: Testing & Polish
- Unit tests for logic.
- UI Polish (Icons, Colors).
- Verify on available platforms (Sandbox usually Linux environment).
