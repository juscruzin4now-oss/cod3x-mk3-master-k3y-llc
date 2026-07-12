param(
    [switch]$Json
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

# ============================================================================
# Logging & Utilities
# ============================================================================

function Write-Mk3Log {
    param(
        [string]$Level,
        [string]$Message,
        [hashtable]$Data = @{}
    )

    $logEntry = @{
        timestamp = (Get-Date).ToUniversalTime().ToString("o")
        level     = $Level
        message   = $Message
    }

    # Merge additional data if provided
    if ($Data.Count -gt 0) {
        $logEntry += $Data
    }

    if ($Json) {
        $logEntry | ConvertTo-Json -Compress
    } else {
        Write-Host "[$Level] $(Get-Date -Format 'HH:mm:ss') - $Message"
        if ($Data.Count -gt 0) {
            $Data.GetEnumerator() | ForEach-Object {
                Write-Host "  $($_.Key): $($_.Value)"
            }
        }
    }
}

function Find-PythonRuntime {
    <#
    .SYNOPSIS
    Locates a suitable Python runtime: native → launcher (py -3) → bundled
    #>
    $BundledPython = Join-Path $env:USERPROFILE ".cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
    $Python = Get-Command python -ErrorAction SilentlyContinue
    $PyLauncher = Get-Command py -ErrorAction SilentlyContinue

    if ($Python -and $Python.Source -notlike "*\WindowsApps\python.exe") {
        return @{
            Exe  = $Python.Source
            Args = @()
        }
    }
    
    if ($PyLauncher) {
        return @{
            Exe  = $PyLauncher.Source
            Args = @("-3")
        }
    }
    
    if (Test-Path $BundledPython) {
        return @{
            Exe  = $BundledPython
            Args = @()
        }
    }

    throw "No Python runtime found. Install Python or run from a Codex workspace with bundled dependencies."
}

# ============================================================================
# MK3 Pipeline Invocation
# ============================================================================

function Invoke-Mk3Pipeline {
    <#
    .SYNOPSIS
    Executes the MK3 orchestrator pipeline via Python backend.

    .DESCRIPTION
    Calls mk3_system.cli:main() which loads mk3_structural_update.json,
    instantiates six components, and returns a structured result.

    .OUTPUTS
    pscustomobject or JSON with pipeline status, components, and context.
    #>
    
    Write-Mk3Log -Level "INFO" -Message "Initializing MK3 orchestrator pipeline..."

    $pythonRuntime = Find-PythonRuntime
    Write-Mk3Log -Level "DEBUG" -Message "Using Python runtime" -Data @{
        Executable = $pythonRuntime.Exe
        Version    = (& $pythonRuntime.Exe --version 2>&1)
    }

    # Invoke Python CLI with appropriate arguments
    Write-Mk3Log -Level "INFO" -Message "Starting component orchestration..."
    
    $cliArgs = @($pythonRuntime.Args + @("-m", "mk3_system.cli"))
    if ($Json) {
        $cliArgs += "--json"
    }

    try {
        $output = & $pythonRuntime.Exe @cliArgs 2>&1
        $exitCode = $LASTEXITCODE

        if ($exitCode -ne 0) {
            Write-Mk3Log -Level "ERROR" -Message "MK3 CLI exited with code $exitCode" -Data @{
                Output = $output -join "; "
            }
            throw "MK3 orchestrator failed with exit code $exitCode"
        }

        if ($Json) {
            # Output is already JSON from Python
            $output
        } else {
            # Parse and display structured output
            if ($output -is [string]) {
                try {
                    $parsed = $output | ConvertFrom-Json
                    Write-Mk3Log -Level "INFO" -Message "Pipeline completed" -Data @{
                        Status     = $parsed.status
                        Package    = $parsed.package
                        Version    = $parsed.version
                        Components = $parsed.components.Count
                    }
                    $parsed
                } catch {
                    # Fallback: output as plain text
                    Write-Host $output
                }
            } else {
                Write-Host $output
            }
        }
    } catch {
        Write-Mk3Log -Level "ERROR" -Message "MK3 pipeline invocation failed" -Data @{
            Exception = $_.Exception.Message
        }
        throw
    }
}

# ============================================================================
# Diagnostics (Optional)
# ============================================================================

function Invoke-Mk3Diagnostics {
    <#
    .SYNOPSIS
    Runs MK3 diagnostics to verify system health.
    #>
    
    Write-Mk3Log -Level "INFO" -Message "Running MK3 diagnostics..."
    
    $pythonRuntime = Find-PythonRuntime
    $diagArgs = @($pythonRuntime.Args + @("-m", "mk3_system.diagnostics"))
    
    if ($Json) {
        $diagArgs += "--json"
    }

    $diagOutput = & $pythonRuntime.Exe @diagArgs 2>&1
    
    if ($LASTEXITCODE -ne 0) {
        Write-Mk3Log -Level "WARN" -Message "Diagnostics exited with code $LASTEXITCODE"
    } else {
        Write-Mk3Log -Level "INFO" -Message "Diagnostics completed"
    }

    if ($Json) {
        $diagOutput
    } else {
        Write-Host $diagOutput
    }
}

# ============================================================================
# Main Entry Point
# ============================================================================

function Main {
    $startTime = Get-Date
    $pipelineId = [guid]::NewGuid().ToString()

    if ($Json) {
        Write-Mk3Log -Level "INFO" -Message "MK3 orchestrator starting" -Data @{
            PipelineId = $pipelineId
            Mode       = "json"
            Directory  = $RepoRoot
        }
    } else {
        Write-Mk3Log -Level "INFO" -Message "MK3 orchestrator starting (output mode: text)"
    }

    try {
        # Invoke main pipeline
        Invoke-Mk3Pipeline

        # (Optional) Run diagnostics in sequence
        # Uncomment to include diagnostics after pipeline:
        # Write-Mk3Log -Level "INFO" -Message "Running post-pipeline diagnostics..."
        # Invoke-Mk3Diagnostics

        $elapsed = ((Get-Date) - $startTime).TotalMilliseconds
        Write-Mk3Log -Level "INFO" -Message "MK3 orchestrator completed successfully" -Data @{
            PipelineId     = $pipelineId
            ElapsedMs      = [math]::Round($elapsed, 2)
        }
        return 0
    } catch {
        $elapsed = ((Get-Date) - $startTime).TotalMilliseconds
        Write-Mk3Log -Level "ERROR" -Message "MK3 orchestrator failed" -Data @{
            PipelineId  = $pipelineId
            ElapsedMs   = [math]::Round($elapsed, 2)
            Exception   = $_.Exception.Message
            StackTrace  = $_.ScriptStackTrace
        }
        return 1
    }
}

# ============================================================================
# Execute
# ============================================================================

$exitCode = Main
exit $exitCode
