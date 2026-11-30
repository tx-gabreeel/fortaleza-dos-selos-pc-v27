@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================================
echo FORTALEZA DOS SELOS V27 - REEXPORTAR E TESTAR WEB
echo ============================================================
echo.
echo Isto substitui a build Web antiga pela versao corrigida.
echo.
call "%~dp0EXPORTAR_WEB.bat"
if errorlevel 1 (
    echo.
    echo A exportacao falhou. Leia a mensagem acima e corrija o erro antes de continuar.
    pause
    exit /b 1
)
echo.
echo Exportacao concluida. Iniciando servidor HTTP local...
echo.
call "%~dp0ABRIR_JOGO_WEB.bat"
endlocal
