@echo off
setlocal EnableExtensions
chcp 65001 >nul
set "PROJECT_DIR=%~dp0.."
for %%I in ("%PROJECT_DIR%") do set "PROJECT_DIR=%%~fI"
set "OUT_DIR=%PROJECT_DIR%\build\web"
set "WEB_ZIP=%PROJECT_DIR%\Fortaleza-dos-Selos-Web.zip"

echo ============================================================
echo       FORTALEZA DOS SELOS - EXPORTACAO WEB
echo ============================================================
echo.
echo Este script precisa do Godot 4.7.2 e dos Export Templates
echo da mesma versao instalados no Windows.
echo.

set "GODOT_EXE="
where godot.exe >nul 2>nul
if not errorlevel 1 (
    for /f "delims=" %%G in ('where godot.exe') do if not defined GODOT_EXE set "GODOT_EXE=%%G"
)
if not defined GODOT_EXE (
    where godot >nul 2>nul
    if not errorlevel 1 (
        for /f "delims=" %%G in ('where godot') do if not defined GODOT_EXE set "GODOT_EXE=%%G"
    )
)

if not defined GODOT_EXE (
    echo Nao encontrei godot.exe no PATH.
    echo Arraste o arquivo Godot_v4.7.2-stable_win64.exe para esta janela
    echo ou digite o caminho completo dele e pressione Enter.
    set /p GODOT_EXE=Executavel Godot: 
)
set "GODOT_EXE=%GODOT_EXE:"=%"

if not exist "%GODOT_EXE%" (
    echo.
    echo ERRO: nao encontrei o executavel informado:
    echo %GODOT_EXE%
    echo.
    pause
    exit /b 1
)

echo.
echo Versao do editor encontrado:
"%GODOT_EXE%" --version
if errorlevel 1 (
    echo ERRO: nao foi possivel executar o Godot.
    pause
    exit /b 1
)

echo.
echo [1/3] Importando/verificando os recursos do projeto...
"%GODOT_EXE%" --headless --editor --path "%PROJECT_DIR%" --quit
if errorlevel 1 (
    echo.
    echo ERRO: o Godot encontrou um problema ao importar/analisar o projeto.
    echo Abra o projeto no editor e consulte o painel Saida/Depurador.
    pause
    exit /b 1
)

echo.
echo [2/3] Exportando a preset Web para build\web\index.html...
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
"%GODOT_EXE%" --headless --path "%PROJECT_DIR%" --export-release "Web" "%OUT_DIR%\index.html"
if errorlevel 1 (
    echo.
    echo ERRO: a exportacao falhou.
    echo Confira se os Export Templates 4.7.2 estao instalados:
    echo Editor ^> Manage Export Templates ^> Download and Install.
    pause
    exit /b 1
)

if not exist "%OUT_DIR%\index.html" (
    echo ERRO: exportacao terminou sem criar index.html.
    pause
    exit /b 1
)

echo.
echo [3/3] Compactando os arquivos Web para hospedagem...
if exist "%WEB_ZIP%" del /q "%WEB_ZIP%"
set "WEB_OUT=%OUT_DIR%"
set "WEB_PACKAGE=%WEB_ZIP%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path (Join-Path $env:WEB_OUT '*') -DestinationPath $env:WEB_PACKAGE -Force"
if errorlevel 1 (
    echo ERRO: nao foi possivel compactar a exportacao Web.
    pause
    exit /b 1
)

if not exist "%WEB_ZIP%" (
    echo ERRO: o ZIP Web nao foi criado.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo EXPORTACAO WEB CONCLUIDA
echo ============================================================
echo Pasta exportada: %OUT_DIR%
echo ZIP para itch.io: %WEB_ZIP%
echo.
echo Antes de publicar, teste a pasta build\web em um servidor HTTP
echo local. Nao abra index.html com duplo clique (file://).
echo ============================================================
pause
exit /b 0
