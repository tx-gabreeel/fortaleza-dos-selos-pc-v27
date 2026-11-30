@echo off
setlocal
chcp 65001 >nul
set "PROJECT_DIR=%~dp0"

if not exist "%PROJECT_DIR%build\web\index.html" (
    echo.
    echo A exportacao Web ainda nao foi encontrada.
    echo Primeiro execute EXPORTAR_WEB.bat e aguarde a criacao de build\web\index.html.
    echo.
    pause
    exit /b 1
)

where powershell.exe >nul 2>nul
if errorlevel 1 (
    echo ERRO: Windows PowerShell nao foi encontrado.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PROJECT_DIR%tools\Servidor_Web_Local.ps1"
if errorlevel 1 (
    echo.
    echo O servidor local terminou com erro. Leia a mensagem acima.
    pause
)
endlocal
