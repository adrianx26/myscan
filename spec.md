# Technical Specification: Network Scanner

## 1. Technical Context

### 1.1 Technology Stack
- **Language**: Python 3.9+
  - Rationale: Excellent networking libraries (scapy), cross-platform support, rapid development
- **Core Dependencies**:
  - `scapy` - Packet manipulation and network scanning
  - `python-nmap` - Nmap integration for advanced scanning
  - `netifaces` - Network interface enumeration
  - `mac-vendor-lookup` - MAC address vendor identification
  - `rich` - Terminal UI with tables, progress bars, and colorization
  - `click` - CLI argument parsing and command structure
- **Windows-Specific**:
  - `Npcap` - Packet capture driver (WinPcap successor)
  - `pywin32` - Windows API access for privilege checks
- **Packaging**:
  - `PyInstaller` - Create standalone .exe for distribution

### 1.2 System Requirements
- Windows 10/11 (64-bit)
- Administrator privileges for scanning operations
- Npcap driver installed
- 100MB disk space
- 256MB RAM minimum

### 1.3 External Dependencies
- **Npcap Driver**: Required for packet capture (user must install separately)
- **MAC Vendor Database**: IEEE OUI list (bundled with application, ~2MB)
- **Service Signatures**: Port-to-service mapping database (embedded JSON)

## 2. Implementation Approach

### 2.1 Architecture Overview

```
fing-clone/
├── src/
│   ├── main.py              # Entry point, CLI setup
│   ├── scanner/
│   │   ├── __init__.py
│   │   ├── network.py       # Network interface discovery
│   │   ├── host.py          # Host discovery (ping, ARP)
│   │   ├── port.py          # Port scanning logic
│   │   └── service.py       # Service detection and banner grabbing
│   ├── models/
│   │   ├── __init__.py
│   │   ├── device.py        # Device data model
│   │   └── scan_result.py   # Scan result container
│   ├── utils/
│   │   ├── __init__.py
│   │   ├── mac_lookup.py    # MAC vendor resolution
│   │   ├── privileges.py    # Check/request admin rights
│   │   └── validators.py    # Input validation (IPs, ports)
│   ├── output/
│   │   ├── __init__.py
│   │   ├── console.py       # Rich-formatted console output
│   │   ├── csv_export.py    # CSV export functionality
│   │   └── json_export.py   # JSON export functionality
│   └── config/
│       ├── __init__.py
│       ├── settings.py      # Configuration management
│       └── services.json    # Port-to-service mapping
├── data/
│   └── mac-vendors.txt      # IEEE OUI database
├── tests/
│   ├── test_scanner.py
│   ├── test_models.py
│   └── test_utils.py
├── requirements.txt
├── requirements-dev.txt
├── setup.py
├── .gitignore
└── README.md
```

### 2.2 Module Design

#### 2.2.1 Network Discovery Module (`scanner/network.py`)
```python
class NetworkScanner:
    def get_interfaces() -> List[NetworkInterface]
    def get_default_interface() -> NetworkInterface
    def get_subnet(interface: NetworkInterface) -> str
```

**Implementation**:
- Use `netifaces` to enumerate network adapters
- Parse interface info (IP, netmask, gateway)
- Calculate CIDR subnet from IP/netmask
- Filter out loopback and disabled interfaces

#### 2.2.2 Host Discovery Module (`scanner/host.py`)
```python
class HostDiscovery:
    def __init__(self, subnet: str, timeout: int = 2)
    def ping_sweep(self) -> List[str]
    def arp_scan(self) -> List[Tuple[str, str]]
    def scan_hosts(self) -> List[Device]
```

**Implementation**:
- **Ping Sweep**: Use scapy ICMP echo requests in parallel (ThreadPoolExecutor)
- **ARP Scan**: Send ARP requests to all IPs in subnet, collect responses
- Combine results: Union of ping + ARP for maximum coverage
- Return Device objects with IP, MAC, online status

**Performance**: 
- Parallel scanning: 50 concurrent threads
- Timeout: 2 seconds per host
- Expected: 254-host subnet in ~10-15 seconds

#### 2.2.3 Port Scanning Module (`scanner/port.py`)
```python
class PortScanner:
    PRESET_PORTS = {
        'quick': [top 20 ports],
        'common': [top 100 ports],
        'full': range(1, 65536)
    }
    
    def __init__(self, target_ip: str, ports: List[int], timeout: float = 1.0)
    def syn_scan(self) -> Dict[int, str]
    def connect_scan(self) -> Dict[int, str]
    def scan(self) -> Dict[int, str]
```

**Implementation**:
- **SYN Scan**: Use scapy to send TCP SYN packets, check for SYN-ACK
  - Requires admin privileges
  - Faster and stealthier
- **Connect Scan**: Standard TCP socket connection (fallback)
  - Works without admin
  - Slower but reliable
- Auto-select scan method based on privileges
- Parallel port scanning: 100 concurrent connections
- Return dict: {port: state} where state = 'open', 'closed', 'filtered'

#### 2.2.4 Service Detection Module (`scanner/service.py`)
```python
class ServiceDetector:
    def __init__(self, services_db_path: str)
    def identify_service(self, port: int, banner: str = None) -> Service
    def grab_banner(self, ip: str, port: int, timeout: float = 2.0) -> str
```

**Implementation**:
- Load services.json mapping: {port: service_name, protocol}
- Banner grabbing:
  - Connect to port, send appropriate probe (HTTP GET, empty string, etc.)
  - Read response (first 256 bytes)
  - Parse banner for version info
- Pattern matching against known signatures
- Return Service object with name, version, protocol

#### 2.2.5 Data Models (`models/`)
```python
@dataclass
class Device:
    ip: str
    mac: str = None
    hostname: str = None
    vendor: str = None
    is_online: bool = True
    open_ports: List[Port] = field(default_factory=list)

@dataclass
class Port:
    number: int
    state: str
    service: Service = None

@dataclass
class Service:
    name: str
    version: str = None
    protocol: str = 'tcp'

@dataclass
class ScanResult:
    scan_time: datetime
    subnet: str
    interface: str
    devices: List[Device]
    scan_duration: float
```

### 2.3 CLI Interface Design

#### Command Structure
```bash
# Basic scan
netscan

# Scan specific interface
netscan --interface "Ethernet"

# Scan custom IP range
netscan --range 192.168.1.0/24

# Port scanning presets
netscan --ports quick
netscan --ports common
netscan --ports full

# Custom port list
netscan --ports 80,443,8080

# Export results
netscan --export results.csv
netscan --export results.json --format json

# Verbose output
netscan --verbose

# Show help
netscan --help
```

#### Implementation with Click
```python
@click.command()
@click.option('--interface', '-i', help='Network interface to scan')
@click.option('--range', '-r', help='IP range (CIDR or start-end)')
@click.option('--ports', '-p', default='common', help='Port scan preset or list')
@click.option('--export', '-e', type=click.Path(), help='Export file path')
@click.option('--format', '-f', type=click.Choice(['csv', 'json']), default='csv')
@click.option('--verbose', '-v', is_flag=True, help='Verbose output')
@click.option('--no-ports', is_flag=True, help='Skip port scanning')
def main(interface, range, ports, export, format, verbose, no_ports):
    # Main scanning logic
```

### 2.4 Output Design

#### Console Output (Rich)
```
Network Scanner v1.0
════════════════════════════════════════════════════════════

Interface: Ethernet (192.168.1.100/24)
Scanning: 192.168.1.0/24

[■■■■■■■■■■■■■■■■■■■■] 100% | Discovered 12 devices

Devices Found:
┏━━━━━━━━━━━━━━━┳━━━━━━━━━━━━━━━━━━┳━━━━━━━━━━━━━━━┳━━━━━━━━━━━━━━━━┳━━━━━━━━━━━┓
┃ IP            ┃ MAC              ┃ Hostname      ┃ Vendor         ┃ Ports     ┃
┡━━━━━━━━━━━━━━━╇━━━━━━━━━━━━━━━━━━╇━━━━━━━━━━━━━━━╇━━━━━━━━━━━━━━━━╇━━━━━━━━━━━┩
│ 192.168.1.1   │ AA:BB:CC:DD:EE:FF│ router        │ TP-Link        │ 80, 443   │
│ 192.168.1.10  │ 11:22:33:44:55:66│ desktop-pc    │ Intel Corp.    │ 22, 445   │
└───────────────┴──────────────────┴───────────────┴────────────────┴───────────┘

Scan completed in 18.5 seconds
```

#### CSV Export Format
```csv
IP,MAC,Hostname,Vendor,Online,OpenPorts,Services
192.168.1.1,AA:BB:CC:DD:EE:FF,router,TP-Link,True,"80,443","HTTP,HTTPS"
192.168.1.10,11:22:33:44:55:66,desktop-pc,Intel Corp.,True,"22,445","SSH,SMB"
```

#### JSON Export Format
```json
{
  "scan_time": "2024-01-25T10:30:00Z",
  "subnet": "192.168.1.0/24",
  "interface": "Ethernet",
  "scan_duration": 18.5,
  "devices": [
    {
      "ip": "192.168.1.1",
      "mac": "AA:BB:CC:DD:EE:FF",
      "hostname": "router",
      "vendor": "TP-Link",
      "is_online": true,
      "open_ports": [
        {"number": 80, "state": "open", "service": {"name": "HTTP", "version": "nginx/1.18"}},
        {"number": 443, "state": "open", "service": {"name": "HTTPS"}}
      ]
    }
  ]
}
```

### 2.5 Privilege Management

#### Windows Administrator Check
```python
def is_admin() -> bool:
    try:
        import ctypes
        return ctypes.windll.shell32.IsUserAnAdmin() != 0
    except:
        return False

def require_admin():
    if not is_admin():
        print("[!] Administrator privileges required for full scanning capabilities")
        print("    - Run as Administrator for SYN scanning and ARP requests")
        print("    - Continuing with limited functionality (connect scan only)")
```

**Behavior**:
- Check on startup
- Warn user if not admin
- Gracefully degrade: Use connect scan instead of SYN scan
- Still functional but slower without privileges

### 2.6 Error Handling Strategy

```python
class ScanError(Exception):
    pass

class NetworkInterfaceError(ScanError):
    pass

class InvalidRangeError(ScanError):
    pass

class PrivilegeError(ScanError):
    pass
```

**Error Handling**:
- Catch network timeout exceptions → Mark host as offline, continue
- Invalid IP range → Show error, suggest valid format
- No network interfaces → Check network connection
- Npcap not installed → Show installation instructions
- Firewall blocking → Suggest firewall configuration
- Graceful degradation: Never crash, always provide partial results

## 3. Data Model Changes

Since this is a new project, initial data models defined in section 2.2.5.

**Key Relationships**:
- `ScanResult` contains multiple `Device` objects
- `Device` contains multiple `Port` objects
- `Port` optionally contains a `Service` object

## 4. API/Interface Changes

### 4.1 Public API (for library use)
```python
from src.scanner import HostDiscovery, PortScanner, ServiceDetector
from src.models import ScanResult

# Programmatic usage
scanner = HostDiscovery(subnet="192.168.1.0/24")
devices = scanner.scan_hosts()

for device in devices:
    port_scanner = PortScanner(device.ip, ports=[80, 443, 22])
    device.open_ports = port_scanner.scan()
```

### 4.2 Configuration File
Location: `%USERPROFILE%\.netscan\config.json`

```json
{
  "default_scan": "common",
  "timeout": 2.0,
  "max_threads": 50,
  "output_format": "table",
  "color_output": true,
  "check_vendor": true,
  "dns_lookup": true
}
```

## 5. Delivery Phases

### Phase 1: MVP - Host Discovery (Week 1)
**Deliverables**:
- Network interface enumeration
- Subnet detection
- Ping sweep + ARP scan
- Basic CLI with `--range` option
- Console output with device list (IP, MAC, online status)

**Verification**:
- Scan local network successfully
- Detect at least 95% of online devices
- Complete 254-host scan in < 2 minutes

### Phase 2: Port Scanning (Week 1-2)
**Deliverables**:
- Port scanning module (SYN + connect)
- Common port presets (quick, common, full)
- Custom port list support
- Admin privilege detection
- Enhanced console output with port info

**Verification**:
- Successfully scan top 100 ports on device in < 30 seconds
- Correctly identify open/closed states
- Handle privilege errors gracefully

### Phase 3: Service Detection (Week 2)
**Deliverables**:
- Service identification by port number
- Banner grabbing implementation
- Service database (services.json)
- Service version detection

**Verification**:
- Correctly identify common services (HTTP, SSH, FTP, SMB)
- Extract version information when available
- > 90% accuracy on top 20 services

### Phase 4: Export & Polish (Week 3)
**Deliverables**:
- CSV export functionality
- JSON export functionality
- MAC vendor lookup integration
- Hostname resolution (DNS reverse lookup)
- Configuration file support
- Error handling improvements
- Progress bars and colorized output
- Help documentation

**Verification**:
- Export to CSV/JSON successfully
- Vendor lookup accuracy > 95%
- All error conditions handled gracefully
- Help text complete and clear

### Phase 5: Packaging & Distribution (Week 3-4)
**Deliverables**:
- PyInstaller build script
- Standalone .exe with bundled dependencies
- Installation instructions
- README with usage examples
- Disclaimer and legal notice

**Verification**:
- .exe runs on clean Windows 10/11 system
- Size < 50MB
- Startup time < 2 seconds
- No Python installation required

## 6. Verification Approach

### 6.1 Unit Testing
```bash
pytest tests/ -v
```

**Coverage**:
- `test_scanner.py`: Network, host, port scanner modules
- `test_models.py`: Data model validation
- `test_utils.py`: Validators, MAC lookup, privilege checks

**Target**: > 80% code coverage

### 6.2 Integration Testing
- Test on multiple network environments:
  - Home network (WiFi router + devices)
  - Enterprise network (larger subnet)
  - Multiple interfaces (WiFi + Ethernet)

### 6.3 Manual Testing Checklist
- [ ] Scan completes without crashes
- [ ] Discovers known devices on network
- [ ] Port scan identifies open services correctly
- [ ] Export functions produce valid files
- [ ] Runs without admin (degraded mode)
- [ ] Runs with admin (full functionality)
- [ ] Help text displays correctly
- [ ] Invalid inputs show clear error messages

### 6.4 Performance Testing
- Measure scan time for different subnet sizes:
  - /24 (254 hosts): < 2 minutes target
  - /28 (14 hosts): < 20 seconds target
- Port scan speed:
  - 100 ports: < 30 seconds per host
  - 1000 ports: < 5 minutes per host

### 6.5 Security Review
- Verify no credentials stored or logged
- Confirm non-destructive scanning only
- Check disclaimer is prominently displayed
- Ensure no unnecessary network traffic

## 7. Technical Risks & Mitigation

### Risk 1: Npcap Dependency
**Risk**: Users may not have Npcap installed  
**Mitigation**: 
- Check for Npcap on startup
- Provide clear installation link
- Fallback to connect scan if unavailable

### Risk 2: Firewall Interference
**Risk**: Windows Firewall may block scanning  
**Mitigation**:
- Document firewall configuration
- Detect firewall blocks and suggest solutions
- Use multiple scanning techniques (ping + ARP)

### Risk 3: Performance on Large Networks
**Risk**: Scanning /16 networks could take hours  
**Mitigation**:
- Warn user about large ranges
- Show progress indicators
- Allow scan cancellation (Ctrl+C)
- Suggest subnet segmentation

### Risk 4: False Positives/Negatives
**Risk**: Devices may not respond to ping/ARP  
**Mitigation**:
- Use multiple discovery methods
- Configurable timeouts
- Option to rescan specific IPs

## 8. Open Technical Decisions

### Decision 1: Nmap Integration vs Pure Python
**Options**:
- A) Use python-nmap wrapper (requires nmap.exe)
- B) Pure scapy implementation

**Chosen**: B - Pure scapy
**Rationale**: Fewer external dependencies, better Windows compatibility, more control

### Decision 2: Async vs Threading
**Options**:
- A) asyncio for concurrent scanning
- B) ThreadPoolExecutor

**Chosen**: B - ThreadPoolExecutor
**Rationale**: Scapy has better threading support, simpler implementation, adequate performance

### Decision 3: Database vs JSON for Services
**Options**:
- A) SQLite database
- B) JSON file

**Chosen**: B - JSON file
**Rationale**: Simpler, easier to bundle, sufficient for static data

## 9. Dependencies & Versions

```txt
# requirements.txt
scapy>=2.5.0
python-nmap>=0.7.1
netifaces>=0.11.0
mac-vendor-lookup>=0.1.12
rich>=13.0.0
click>=8.1.0
pywin32>=305; sys_platform == 'win32'

# requirements-dev.txt
pytest>=7.4.0
pytest-cov>=4.1.0
black>=23.0.0
flake8>=6.0.0
mypy>=1.5.0
pyinstaller>=5.13.0
```

## 10. Future Enhancements (Post-v1)

- GUI using PyQt or Tkinter
- IPv6 support
- OS detection and fingerprinting
- Continuous monitoring mode
- Network topology visualization
- Remote scan via SSH/WMI
- Integration with vulnerability databases
- Save scan history and comparison
- Scheduled scans with notifications

---

**Document Status**: Complete  
**Last Updated**: 2024-01-25  
**Author**: AI Technical Architect  
**Review Status**: Pending implementation
