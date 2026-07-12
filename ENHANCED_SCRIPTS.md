# CODEX MK3 - Enhanced Scripts Usage Guide

This guide covers the enhanced PowerShell scripts (`*_enhanced.ps1`) that wrap the Python backend with structured logging, error handling, and flexible output formatting.

## Overview

| Script | Purpose | Modes |
|--------|---------|-------|
| `run_mk3_enhanced.ps1` | Execute MK3 orchestrator pipeline | Text, JSON, with diagnostics |
| `run_diagnostics_enhanced.ps1` | Run health checks | Text, JSON, verbose |
| `run_server_enhanced.ps1` | Start HTTP API server | Text, JSON, on custom host/port |

All enhanced scripts support:
- **`-Json`** flag for machine-readable output
- **`-Verbose`** flag for detailed logging (where applicable)
- **Structured logging** with ISO 8601 timestamps
- **Error handling** with stack traces and exit codes
- **Execution metrics** (pipeline ID, elapsed time)

---

## 1. run_mk3_enhanced.ps1

Executes the MK3 component orchestration pipeline.

### Usage

```powershell
# Text output (human-readable)
.\scripts\run_mk3_enhanced.ps1

# JSON output (machine-readable)
.\scripts\run_mk3_enhanced.ps1 -Json

# With execution policy bypass
powershell -ExecutionPolicy Bypass -File .\scripts\run_mk3_enhanced.ps1 -Json
```

### Output (Text Mode)

```
[INFO] 14:32:05 - MK3 orchestrator starting (output mode: text)
[DEBUG] 14:32:05 - Using Python runtime
  Executable: C:\Python312\python.exe
  Version: Python 3.12.0
[INFO] 14:32:05 - Starting component orchestration...
[INFO] 14:32:05 - Pipeline completed
  Status: MODULE_ONLINE
  Package: CODEX_MK3_STRUCTURAL_UPDATE
  Version: 3.0.1
  Components: 6
[INFO] 14:32:05 - MK3 orchestrator completed successfully
  PipelineId: a1b2c3d4-e5f6-47g8-h9i0-j1k2l3m4n5o6
  ElapsedMs: 125.34
```

### Output (JSON Mode)

```json
{"timestamp":"2026-07-12T21:32:05Z","level":"INFO","message":"MK3 orchestrator starting","PipelineId":"...","Mode":"json","Directory":"C:\\repo\\..."}
{"timestamp":"2026-07-12T21:32:05Z","level":"DEBUG","message":"Using Python runtime","Executable":"C:\\Python312\\python.exe","Version":"Python 3.12.0"}
{"timestamp":"2026-07-12T21:32:05Z","level":"INFO","message":"Pipeline completed","Status":"MODULE_ONLINE","Package":"CODEX_MK3_STRUCTURAL_UPDATE","Version":"3.0.1","Components":6}
{"timestamp":"2026-07-12T21:32:05Z","level":"INFO","message":"MK3 orchestrator completed successfully","PipelineId":"...","ElapsedMs":125.34}
```

### Features

- **Structured logging** with `timestamp`, `level`, `message`, and optional data fields
- **Python runtime detection** with fallback chain (native → `py -3` → bundled)
- **Pipeline metrics** including execution ID (GUID) and elapsed milliseconds
- **Flexible output** (text or JSON based on `-Json` flag)
- **Error propagation** with exception details and non-zero exit code on failure

### Integration with CI/CD

```yaml
# GitHub Actions example
- name: Run MK3 Pipeline
  shell: pwsh
  run: ./scripts/run_mk3_enhanced.ps1 -Json | Tee-Object -FilePath pipeline_output.json
```

---

## 2. run_diagnostics_enhanced.ps1

Runs MK3 health checks (autonomy loop, memory, security boundary, primitives, etc.).

### Usage

```powershell
# Text output (human-readable)
.\scripts\run_diagnostics_enhanced.ps1

# JSON output (machine-readable)
.\scripts\run_diagnostics_enhanced.ps1 -Json

# Verbose mode (with detailed data output)
.\scripts\run_diagnostics_enhanced.ps1 -Verbose

# Combined
.\scripts\run_diagnostics_enhanced.ps1 -Json -Verbose
```

### Output (Text Mode)

```
[INFO] 14:35:22 - MK3 diagnostics starting (output mode: text)
[INFO] 14:35:22 - Initializing MK3 diagnostics...
[DEBUG] 14:35:22 - Using Python runtime
  Executable: C:\Python312\python.exe
[INFO] 14:35:22 - Running health checks...
CODEX MK3 Diagnostics
Status: DIAGNOSTICS_PASS
Elapsed: 12.345 ms

Checks:
 - [PASS] autonomy_loop: True
 - [PASS] memory_write_read: True
 - [PASS] api_latency: True
 - [PASS] security_boundary: True
 - [PASS] creator_primitives_a_j: True
 - [INFO] stress_100_to_500_users: planned

Attention required: none

[INFO] 14:35:22 - MK3 diagnostics completed
  PipelineId: b2c3d4e5-f6g7-48h9-i0j1-k2l3m4n5o6p7
  ElapsedMs: 145.67
```

### Output (JSON Mode)

```json
{"timestamp":"2026-07-12T21:35:22Z","level":"INFO","message":"MK3 diagnostics starting","PipelineId":"...","Mode":"json","Directory":"C:\\repo\\..."}
{"timestamp":"2026-07-12T21:35:22Z","level":"DEBUG","message":"Using Python runtime","Executable":"C:\\Python312\\python.exe"}
{"timestamp":"2026-07-12T21:35:22Z","status":"DIAGNOSTICS_PASS","elapsed_ms":12.345,"checks":{"autonomy_loop":true,"memory_write_read":true,...},"failed":[]}
{"timestamp":"2026-07-12T21:35:22Z","level":"INFO","message":"MK3 diagnostics completed","PipelineId":"...","ElapsedMs":145.67}
```

### Health Checks

| Check | Verifies |
|-------|----------|
| `autonomy_loop` | CORE module online |
| `memory_write_read` | core_manifest.json exists and not empty |
| `api_latency` | Always pass (placeholder) |
| `security_boundary` | permissions.map exists |
| `creator_primitives_a_j` | Primitives A-J unlocked |
| `stress_100_to_500_users` | Always "planned" (info-level) |

### Integration with Pre-Deployment

```powershell
# Run diagnostics and fail on any FAIL status
$report = .\scripts\run_diagnostics_enhanced.ps1 -Json | ConvertFrom-Json
if ($report.status -ne "DIAGNOSTICS_PASS" -or $report.failed.Count -gt 0) {
    Write-Error "Diagnostics failed: $($report.failed -join ', ')"
    exit 1
}
```

---

## 3. run_server_enhanced.ps1

Starts the MK3 HTTP API server.

### Usage

```powershell
# Default binding (127.0.0.1:8080)
.\scripts\run_server_enhanced.ps1

# Custom host and port
.\scripts\run_server_enhanced.ps1 -Host 0.0.0.0 -Port 3000

# JSON logging
.\scripts\run_server_enhanced.ps1 -Json

# Verbose mode
.\scripts\run_server_enhanced.ps1 -Verbose

# Combined
.\scripts\run_server_enhanced.ps1 -Host 0.0.0.0 -Port 3000 -Json -Verbose
```

### Output (Text Mode)

```
[INFO] 14:40:10 - MK3 API server starting (output mode: text)
[DEBUG] 14:40:10 - Using Python runtime
  Executable: C:\Python312\python.exe
  Host: 127.0.0.1
  Port: 8080
[INFO] 14:40:10 - Binding to address
  Address: 127.0.0.1:8080
[INFO] 14:40:10 - Starting HTTP server...
Codex MK3 API listening on http://127.0.0.1:8080

[ Server runs indefinitely until Ctrl+C ]

[INFO] 14:42:15 - Server stopped
  ExitCode: 0
[INFO] 14:42:15 - MK3 API server stopped
  ServerId: c3d4e5f6-g7h8-49i0-j1k2-l3m4n5o6p7q8
  ElapsedMs: 125034.56
```

### Output (JSON Mode)

```json
{"timestamp":"2026-07-12T21:40:10Z","level":"INFO","message":"MK3 API server starting","ServerId":"...","Mode":"json","Directory":"C:\\repo\\..."}
{"timestamp":"2026-07-12T21:40:10Z","level":"DEBUG","message":"Using Python runtime","Executable":"C:\\Python312\\python.exe","Host":"127.0.0.1","Port":8080}
{"timestamp":"2026-07-12T21:40:10Z","level":"INFO","message":"Binding to address","Address":"127.0.0.1:8080"}
{"timestamp":"2026-07-12T21:40:10Z","level":"INFO","message":"Starting HTTP server..."}
[Server output from Python backend...]
{"timestamp":"2026-07-12T21:42:15Z","level":"INFO","message":"MK3 API server stopped","ServerId":"...","ElapsedMs":125034.56}
```

### Server Endpoints

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/status` | GET | Module health across five categories |
| `/mk3/info` | GET | System metadata and services |
| `/auth/creator` | GET | Creator auth policy status |
| `/auth/primitives` | GET | Primitive access status (A-J) |
| `/auth/primitives/invoke` | POST | Invoke a primitive with audit logging |
| `/submit` | POST | Accept packet submission |

### Testing the Server

```powershell
# In another terminal while server runs:
.\scripts\health_check.ps1

# Or manual requests:
Invoke-RestMethod http://127.0.0.1:8080/status
Invoke-RestMethod http://127.0.0.1:8080/mk3/info
Invoke-RestMethod http://127.0.0.1:8080/auth/creator
Invoke-RestMethod http://127.0.0.1:8080/auth/primitives

# Invoke primitive (canary mode)
$body = @{primitive="F"; payload=@{scope="dev"; canary=$true}} | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8080/auth/primitives/invoke -Body $body -ContentType "application/json"

# Submit packet
$body = @{packet="demo"} | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8080/submit -Body $body -ContentType "application/json"
```

### Parameters

| Parameter | Type | Default | Purpose |
|-----------|------|---------|---------|
| `-Host` | string | `127.0.0.1` | HTTP server bind address |
| `-Port` | int | `8080` | HTTP server listen port |
| `-Json` | switch | False | Output JSON instead of text |
| `-Verbose` | switch | False | Include optional data fields in log output |

---

## Logging Format

### Text Mode

```
[LEVEL] HH:MM:SS - Message
  Optional: Key: Value (when -Verbose)
```

**Log levels:**
- `INFO` — Normal operation
- `DEBUG` — Detailed runtime information
- `WARN` — Non-fatal warnings
- `ERROR` — Fatal errors

### JSON Mode

```json
{
  "timestamp": "2026-07-12T21:32:05Z",
  "level": "INFO",
  "message": "MK3 orchestrator completed successfully",
  "PipelineId": "a1b2c3d4-e5f6-47g8-h9i0-j1k2l3m4n5o6",
  "ElapsedMs": 125.34
}
```

All log entries use ISO 8601 UTC timestamps and include `level` and `message` fields. Additional data fields are context-specific (e.g., `PipelineId`, `ElapsedMs`, `Status`, `Version`).

---

## Error Handling

All enhanced scripts implement structured error handling:

1. **Try/catch blocks** capture exceptions
2. **Error logs** include exception message and stack trace
3. **Non-zero exit codes** on failure
4. **Graceful degradation** if JSON parsing fails

### Example: Handling Script Failure

```powershell
$result = & .\scripts\run_mk3_enhanced.ps1 -Json
if ($LASTEXITCODE -ne 0) {
    Write-Error "MK3 pipeline failed with exit code $LASTEXITCODE"
    exit 1
}
```

---

## Integration with CI/CD

### GitHub Actions Example

```yaml
name: MK3 Build

on: [push, pull_request]

jobs:
  build:
    runs-on: windows-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: "3.12"

      - name: Install dependencies
        run: python -m pip install -r requirements.txt

      - name: Run MK3 Pipeline
        shell: pwsh
        run: ./scripts/run_mk3_enhanced.ps1 -Json | Tee-Object -FilePath mk3_output.json

      - name: Run Diagnostics
        shell: pwsh
        run: ./scripts/run_diagnostics_enhanced.ps1 -Json | Tee-Object -FilePath diag_output.json

      - name: Parse Diagnostics
        shell: pwsh
        run: |
          $report = Get-Content diag_output.json -Raw | ConvertFrom-Json
          if ($report.status -ne "DIAGNOSTICS_PASS") {
              Write-Error "Diagnostics failed: $($report.failed -join ', ')"
              exit 1
          }

      - name: Upload Logs
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: mk3-logs
          path: |
            mk3_output.json
            diag_output.json
```

---

## Troubleshooting

### "No Python runtime found"
- Install Python 3.10+ from python.org
- Or set `$env:USERPROFILE\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe`

### Execution policy blocked
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run_mk3_enhanced.ps1
```

### JSON parsing fails in pipeline
Check that Python output is valid JSON. Use `-Verbose` flag to see raw output.

### Server won't start on port 8080
- Port may be in use: `netstat -ano | findstr :8080`
- Use `-Port` parameter to bind to different port
- Use `-Host 0.0.0.0` to listen on all interfaces

---

## Comparison: Original vs. Enhanced

| Feature | Original | Enhanced |
|---------|----------|----------|
| Structured logging | No | Yes (JSON or text) |
| Timestamps | No | Yes (ISO 8601 UTC) |
| Execution metrics | No | Yes (ID, elapsed time) |
| Error details | Basic | Full (exception + stack trace) |
| Verbose mode | No | Yes (optional data fields) |
| JSON output | No | Yes (`-Json` flag) |
| Server configuration | Fixed | Configurable (`-Host`, `-Port`) |
| Diagnostics integration | Manual | Supported (commented-out) |

---

## Summary

The enhanced scripts provide production-grade logging, error handling, and flexible output formatting. Use them for:

- **Development** — Human-readable text output with `-Verbose`
- **CI/CD** — Machine-readable JSON output with `-Json` for parsing and logging
- **Troubleshooting** — Detailed stack traces and execution metrics for debugging
- **Custom integration** — Configurable host/port and extensible logging format
