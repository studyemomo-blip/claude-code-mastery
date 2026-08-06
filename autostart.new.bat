@echo off
REM ============================================================
REM  Boot autostart
REM  Order: wait network -> launch Unity -> wait MCP bridge (6400) -> launch Claude Code
REM  Rule: even if Unity or the bridge fails, ALWAYS launch Claude Code (remote lifeline)
REM ============================================================

REM --- wait for network ---
timeout /t 90 /nobreak

set "UNITY_EXE=C:\Program Files\Unity\Hub\Editor\6000.5.6f1\Editor\Unity.exe"
set "UNITY_PROJECT=C:\Users\USER\YemoMCP"

REM --- launch Unity (skip if already running) ---
tasklist /FI "IMAGENAME eq Unity.exe" | find /I "Unity.exe" >nul
if not errorlevel 1 (
    echo [autostart] Unity is already running.
    goto waitmcp
)

if not exist "%UNITY_EXE%" (
    echo [autostart] Unity not found: %UNITY_EXE%
    echo [autostart] Launching Claude Code without Unity.
    goto launch
)

echo [autostart] Launching Unity...
start "" "%UNITY_EXE%" -projectPath "%UNITY_PROJECT%"

REM --- wait for MCP bridge on 127.0.0.1:6400, max 180s ---
REM     Unity auto-starts the bridge via MCPForUnity.AutoStartOnLoad.
REM     Port 6400 is the Unity-side TCP bridge used by the stdio transport.
REM     (8080 was the old HTTP Local transport port and never opens now.)
REM     Measured boot-to-listening time: about 40s.
REM
REM     With stdio, Claude Code spawns the Python server itself and the server
REM     discovers Unity on its own, so this wait is no longer strictly required
REM     for correctness -- it just avoids a session that starts with no tools.
:waitmcp
set /a WAITED=0

:waitloop
netstat -ano | findstr /C:"127.0.0.1:6400" | findstr /I "LISTENING" >nul
if not errorlevel 1 goto mcpready
if %WAITED% GEQ 180 goto mcptimeout
REM ping is used instead of timeout: timeout aborts when stdin is redirected
ping -n 6 127.0.0.1 >nul
set /a WAITED+=5
goto waitloop

:mcptimeout
echo [autostart] MCP bridge wait timed out (180s). Continuing without Unity tools.
goto launch

:mcpready
echo [autostart] MCP bridge is ready (waited %WAITED%s).

:launch
cd /d C:\Users\USER\workspaces\claude-code-mastery
start "" powershell.exe -NoExit -Command "claude remote-control --name 'HomePC'"