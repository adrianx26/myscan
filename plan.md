# Full SDD workflow

## Configuration
- **Artifacts Path**: {@artifacts_path} → `.zenflow/tasks/{task_id}`

---

## Workflow Steps

### [x] Step: Requirements
<!-- chat-id: 2972ae14-5fc1-427c-bef9-b6de41bfb787 -->

Create a Product Requirements Document (PRD) based on the feature description.

1. Review existing codebase to understand current architecture and patterns
2. Analyze the feature definition and identify unclear aspects
3. Ask the user for clarifications on aspects that significantly impact scope or user experience
4. Make reasonable decisions for minor details based on context and conventions
5. If user can't clarify, make a decision, state the assumption, and continue

Save the PRD to `{@artifacts_path}/requirements.md`.

### [x] Step: Technical Specification
<!-- chat-id: 0748e25c-a7d1-4701-93a8-ac35a19deb56 -->

Create a technical specification based on the PRD in `{@artifacts_path}/requirements.md`.

1. Review existing codebase architecture and identify reusable components
2. Define the implementation approach

Save to `{@artifacts_path}/spec.md` with:
- Technical context (language, dependencies)
- Implementation approach referencing existing code patterns
- Source code structure changes
- Data model / API / interface changes
- Delivery phases (incremental, testable milestones)
- Verification approach using project lint/test commands

### [x] Step: Planning
<!-- chat-id: c1983ac0-8603-436c-8831-55d7393c43f3 -->

Create a detailed implementation plan based on `{@artifacts_path}/spec.md`.

1. Break down the work into concrete tasks
2. Each task should reference relevant contracts and include verification steps
3. Replace the Implementation step below with the planned tasks

Rule of thumb for step size: each step should represent a coherent unit of work (e.g., implement a component, add an API endpoint, write tests for a module). Avoid steps that are too granular (single function) or too broad (entire feature).

If the feature is trivial and doesn't warrant full specification, update this workflow to remove unnecessary steps and explain the reasoning to the user.

Save to `{@artifacts_path}/plan.md`.

---

## Implementation Tasks

### Phase 1: Project Setup & Foundation

#### [ ] Task 1.1: Initialize Project Structure
Create the base project structure with all directories and configuration files.

**Actions**:
- Create directory structure as per spec.md section 2.1
- Initialize `.gitignore` with Python, IDE, and build artifacts
- Create `requirements.txt` and `requirements-dev.txt` with dependencies from spec.md section 9
- Create `setup.py` for package configuration

**Verification**:
- All directories exist
- `.gitignore` includes: `__pycache__/`, `*.pyc`, `*.pyo`, `.pytest_cache/`, `dist/`, `build/`, `*.spec`

**References**: spec.md sections 2.1, 9

#### [ ] Task 1.2: Implement Data Models
Create the core data models for Device, Port, Service, and ScanResult.

**Actions**:
- Implement `models/device.py` with Device dataclass (spec.md section 2.2.5)
- Implement `models/scan_result.py` with Port, Service, ScanResult dataclasses
- Add `__init__.py` exports

**Verification**:
- Models can be instantiated with correct attributes
- Data validation works as expected
- Run pytest on model tests

**References**: spec.md section 2.2.5

#### [ ] Task 1.3: Implement Utility Modules
Create utility functions for privilege checking, MAC lookup, and input validation.

**Actions**:
- Implement `utils/privileges.py` with `is_admin()` and `require_admin()` (spec.md section 2.5)
- Implement `utils/validators.py` for IP range and port validation
- Create placeholder for `utils/mac_lookup.py` (will integrate with database later)

**Verification**:
- `is_admin()` correctly detects Windows admin status
- Validators reject invalid IPs and port ranges
- Validators accept valid inputs

**References**: spec.md sections 2.5, 2.6

### Phase 2: Host Discovery Implementation

#### [ ] Task 2.1: Network Interface Module
Implement network interface enumeration and subnet detection.

**Actions**:
- Implement `scanner/network.py` with `NetworkScanner` class (spec.md section 2.2.1)
- Use `netifaces` to enumerate interfaces
- Calculate CIDR notation from IP/netmask
- Filter loopback and disabled interfaces

**Verification**:
- Lists all active network interfaces
- Correctly identifies default gateway interface
- Calculates subnet in CIDR notation (e.g., 192.168.1.0/24)

**References**: spec.md section 2.2.1

#### [ ] Task 2.2: Host Discovery - Ping Sweep
Implement ICMP ping sweep functionality.

**Actions**:
- Implement `HostDiscovery.ping_sweep()` in `scanner/host.py` (spec.md section 2.2.2)
- Use scapy to send ICMP echo requests
- Implement ThreadPoolExecutor with 50 concurrent threads
- 2-second timeout per host

**Verification**:
- Detects online hosts via ping
- Completes 254-host scan in < 2 minutes
- Handles non-responsive hosts gracefully

**References**: spec.md section 2.2.2

#### [ ] Task 2.3: Host Discovery - ARP Scan
Implement ARP scanning for local network device discovery.

**Actions**:
- Implement `HostDiscovery.arp_scan()` in `scanner/host.py`
- Use scapy to send ARP requests to subnet
- Collect MAC addresses from ARP responses
- Combine with ping results

**Verification**:
- Retrieves MAC addresses from local network devices
- Discovers devices that don't respond to ping
- Requires admin privileges (graceful degradation if unavailable)

**References**: spec.md section 2.2.2

#### [ ] Task 2.4: Basic CLI Interface
Create initial CLI with basic scanning functionality.

**Actions**:
- Implement `main.py` with click framework (spec.md section 2.3)
- Add options: `--interface`, `--range`, `--verbose`
- Integrate network interface selection and host discovery
- Display basic device list (IP, MAC, online status)

**Verification**:
- `netscan` runs default scan on primary interface
- `netscan --range 192.168.1.0/24` scans specified range
- `netscan --help` displays usage information

**References**: spec.md section 2.3

#### [ ] Task 2.5: Console Output with Rich
Implement formatted console output using Rich library.

**Actions**:
- Implement `output/console.py` with table formatting (spec.md section 2.4)
- Add progress bars for scan operations
- Colorize output (green=online, red=offline, etc.)
- Display scan summary

**Verification**:
- Output displays in formatted table
- Progress bar shows during scan
- Results are readable and well-organized

**References**: spec.md section 2.4

### Phase 3: Port Scanning Implementation

#### [ ] Task 3.1: Port Scanner - SYN Scan
Implement TCP SYN scan using scapy.

**Actions**:
- Implement `PortScanner.syn_scan()` in `scanner/port.py` (spec.md section 2.2.3)
- Send TCP SYN packets using scapy
- Detect SYN-ACK responses for open ports
- Send RST to close connection (stealth)
- Parallel scanning: 100 concurrent ports

**Verification**:
- Correctly identifies open ports
- Requires admin privileges
- Faster than connect scan
- Run on test device with known open ports

**References**: spec.md section 2.2.3

#### [ ] Task 3.2: Port Scanner - Connect Scan
Implement TCP connect scan as fallback.

**Actions**:
- Implement `PortScanner.connect_scan()` in `scanner/port.py`
- Use standard socket connections
- Parallel scanning with ThreadPoolExecutor
- 1-second timeout per port

**Verification**:
- Works without admin privileges
- Correctly identifies open/closed ports
- Slower but reliable

**References**: spec.md section 2.2.3

#### [ ] Task 3.3: Port Scanning Presets
Add port scanning presets and custom port support.

**Actions**:
- Define port presets in `PortScanner` (quick, common, full)
- Quick: top 20 ports (22, 80, 443, etc.)
- Common: top 100 ports
- Full: all 65535 ports
- Parse custom port lists and ranges

**Verification**:
- `--ports quick` scans 20 ports
- `--ports 80,443,8080` scans specified ports
- `--ports 1-1000` scans range

**References**: spec.md sections 2.2.3, 2.3

#### [ ] Task 3.4: Integrate Port Scanning with CLI
Add port scanning options to the CLI and integrate with host discovery.

**Actions**:
- Add CLI options: `--ports`, `--no-ports`
- Auto-select SYN or connect scan based on privileges
- Display warning if not running as admin
- Update console output to show open ports per device

**Verification**:
- Scan discovers hosts and ports in one command
- Admin check displays appropriate warnings
- Results show device info + open ports

**References**: spec.md sections 2.3, 2.5

### Phase 4: Service Detection Implementation

#### [ ] Task 4.1: Service Database
Create port-to-service mapping database.

**Actions**:
- Create `config/services.json` with common services
- Map port numbers to service names and protocols
- Include top 100 most common services (HTTP, SSH, FTP, SMB, etc.)

**Verification**:
- JSON is valid and loadable
- Contains accurate port mappings
- Covers all common services

**References**: spec.md section 2.2.4

#### [ ] Task 4.2: Service Identification
Implement basic service identification by port number.

**Actions**:
- Implement `ServiceDetector` class in `scanner/service.py` (spec.md section 2.2.4)
- Load services.json on initialization
- Implement `identify_service()` to map port to service name
- Return Service objects with name and protocol

**Verification**:
- Port 80 → HTTP
- Port 443 → HTTPS
- Port 22 → SSH
- > 90% accuracy on top 20 services

**References**: spec.md section 2.2.4

#### [ ] Task 4.3: Banner Grabbing
Implement banner grabbing for service version detection.

**Actions**:
- Implement `ServiceDetector.grab_banner()` in `scanner/service.py`
- Connect to port and send appropriate probe
- Read first 256 bytes of response
- Parse for version information
- 2-second timeout per attempt

**Verification**:
- Detects HTTP server version (Apache, nginx)
- Detects SSH version
- Handles non-responsive services gracefully

**References**: spec.md section 2.2.4

#### [ ] Task 4.4: Integrate Service Detection
Integrate service detection with port scanning.

**Actions**:
- Call `ServiceDetector` for each open port
- Populate Service objects in Port model
- Update console output to display service names/versions
- Add `--no-service-detect` flag to skip this step

**Verification**:
- Services displayed alongside ports in output
- Version information shown when available
- Scan time remains reasonable

**References**: spec.md sections 2.2.4, 2.4

### Phase 5: Export & Data Enhancement

#### [ ] Task 5.1: MAC Vendor Lookup
Implement MAC address vendor identification.

**Actions**:
- Download IEEE OUI database to `data/mac-vendors.txt`
- Implement `utils/mac_lookup.py` to parse OUI database
- Look up vendor from MAC address prefix
- Cache results for performance

**Verification**:
- Correctly identifies device manufacturers
- > 95% accuracy on common vendors
- Fast lookup (< 100ms per MAC)

**References**: spec.md section 4.2

#### [ ] Task 5.2: Hostname Resolution
Add DNS reverse lookup for hostnames.

**Actions**:
- Implement hostname resolution in `scanner/host.py`
- Use socket.gethostbyaddr() for reverse DNS
- Timeout after 1 second
- Update Device model with hostname

**Verification**:
- Resolves hostnames for local devices
- Handles lookup failures gracefully
- Optional via config/flag

**References**: spec.md section 4.2

#### [ ] Task 5.3: CSV Export
Implement CSV export functionality.

**Actions**:
- Implement `output/csv_export.py` (spec.md section 2.4)
- Export format: IP, MAC, Hostname, Vendor, Online, OpenPorts, Services
- Write to file specified by `--export` option

**Verification**:
- Valid CSV format
- Opens correctly in Excel/LibreOffice
- All data exported accurately

**References**: spec.md section 2.4

#### [ ] Task 5.4: JSON Export
Implement JSON export functionality.

**Actions**:
- Implement `output/json_export.py` (spec.md section 2.4)
- Serialize ScanResult object to JSON
- Include metadata: scan_time, subnet, interface, duration
- Pretty-print with indentation

**Verification**:
- Valid JSON format
- Includes all scan data and metadata
- Can be re-imported programmatically

**References**: spec.md section 2.4

#### [ ] Task 5.5: Configuration File Support
Add configuration file for user preferences.

**Actions**:
- Implement `config/settings.py` to load/save config
- Location: `%USERPROFILE%\.netscan\config.json`
- Settings from spec.md section 4.2
- CLI arguments override config values

**Verification**:
- Config file created on first run
- Settings persist between runs
- CLI overrides work correctly

**References**: spec.md section 4.2

### Phase 6: Error Handling & Polish

#### [ ] Task 6.1: Error Handling
Implement comprehensive error handling throughout the application.

**Actions**:
- Define custom exceptions (spec.md section 2.6)
- Handle network timeouts gracefully
- Validate all user inputs (IP ranges, ports, file paths)
- Detect missing Npcap and show installation instructions
- Catch firewall blocks and suggest solutions

**Verification**:
- Invalid IP shows clear error message
- Npcap check works correctly
- No crashes on network errors
- Partial results always returned

**References**: spec.md section 2.6

#### [ ] Task 6.2: Help Documentation
Create comprehensive help text and usage examples.

**Actions**:
- Expand `--help` output with examples
- Document all CLI options
- Add disclaimer about authorized use
- Create usage examples for common scenarios

**Verification**:
- `netscan --help` displays complete information
- Examples are clear and accurate
- Disclaimer is prominent

**References**: spec.md section 2.3

#### [ ] Task 6.3: Logging & Verbose Mode
Add logging functionality for debugging.

**Actions**:
- Implement logging with Python logging module
- `--verbose` flag enables detailed output
- Log file location: `%USERPROFILE%\.netscan\logs\`
- Different levels: INFO, DEBUG, ERROR

**Verification**:
- Verbose mode shows detailed scan progress
- Logs written to file
- No sensitive data logged

**References**: spec.md section 4.2

### Phase 7: Testing

#### [ ] Task 7.1: Unit Tests
Write unit tests for core modules.

**Actions**:
- Create `tests/test_scanner.py` for scanner modules
- Create `tests/test_models.py` for data models
- Create `tests/test_utils.py` for utilities
- Use pytest framework
- Target > 80% code coverage

**Verification**:
- Run `pytest tests/ -v`
- All tests pass
- Code coverage > 80%

**References**: spec.md section 6.1

#### [ ] Task 7.2: Integration Testing
Test on real networks with various configurations.

**Actions**:
- Test on home WiFi network
- Test on Ethernet connection
- Test with multiple interfaces
- Test various subnet sizes (/24, /28)
- Document results

**Verification**:
- Checklist from spec.md section 6.3
- Discovers known devices
- Identifies services correctly
- No crashes or errors

**References**: spec.md sections 6.2, 6.3

#### [ ] Task 7.3: Performance Testing
Measure and optimize scan performance.

**Actions**:
- Measure scan times for different subnet sizes
- Benchmark port scanning speed
- Profile for bottlenecks
- Optimize if needed

**Verification**:
- /24 subnet scan < 2 minutes
- /28 subnet scan < 20 seconds
- 100 ports scan < 30 seconds per host

**References**: spec.md section 6.4

### Phase 8: Packaging & Distribution

#### [ ] Task 8.1: PyInstaller Build
Create standalone executable using PyInstaller.

**Actions**:
- Create PyInstaller spec file
- Bundle all dependencies
- Include data files (services.json, mac-vendors.txt)
- Set icon and metadata
- Build with `--onefile` option

**Verification**:
- .exe runs on clean Windows system
- No Python installation required
- All features work in bundled exe
- Size < 50MB

**References**: spec.md section 5.5

#### [ ] Task 8.2: Documentation
Create README with usage instructions.

**Actions**:
- Installation instructions (Npcap requirement)
- Usage examples for common scenarios
- Troubleshooting guide
- Feature list
- License and disclaimer

**Verification**:
- README is clear and comprehensive
- Examples work as documented
- Installation steps are accurate

**References**: spec.md section 5.5

#### [ ] Task 8.3: Final Testing & Release
Perform final verification before release.

**Actions**:
- Run full test suite
- Test on fresh Windows 10 and Windows 11 systems
- Verify all features work
- Check startup time < 2 seconds
- Document any known issues

**Verification**:
- All manual tests pass (spec.md section 6.3)
- Performance targets met (spec.md section 6.4)
- Application ready for distribution

**References**: spec.md sections 5.5, 6

---

## Testing & Verification Commands

**Unit Tests**:
```bash
pytest tests/ -v --cov=src --cov-report=term-missing
```

**Linting**:
```bash
flake8 src/ tests/ --max-line-length=100
black src/ tests/ --check
mypy src/ --ignore-missing-imports
```

**Build**:
```bash
pyinstaller --onefile --name netscan src/main.py
```

---

## Notes
- Each task should be completed and verified before moving to the next
- Mark tasks as `[x]` when completed
- Update this plan if new tasks are discovered during implementation
- Record any blocking issues or deviations from the spec
