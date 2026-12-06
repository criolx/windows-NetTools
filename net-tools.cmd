@setlocal DisableDelayedExpansion
@echo off
title Net-Tools v1.0 - criolx
mode con: cols=82 lines=32
color 07

:: ==========================================================================
:: AUTO-ELEVACAO PARA ADMINISTRADOR
:: ==========================================================================
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo  Solicitando privilegios de Administrador...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs" >nul 2>&1
    exit /b
)

:MAIN_MENU
cls
echo.
echo      ________________________________________________________________________
echo.
echo         Net-Tools v1.0                                           by criolx
echo      ________________________________________________________________________
echo.
echo         [1] Gerenciar Placas de Rede   (Ativar / Desativar / Reiniciar)
echo         [2] Reparo Rapido de Rede      (FlushDNS / Renew IP / Reset Winsock)
echo         [3] Diagnostico e Latencia     (Configuracao IP / Teste de Ping)
echo         [4] Configuracoes do Windows   (Abrir Painel de Adaptadores ncpa.cpl)
echo         ____________________________________________________________________
echo.
echo         [0] Sair
echo      ________________________________________________________________________
echo.
choice /C:12340 /N /M "     Digite uma opcao de menu no teclado [1,2,3,4,0] : "

if errorlevel 5 exit /b
if errorlevel 4 (
    start ncpa.cpl
    goto MAIN_MENU
)
if errorlevel 3 goto DIAG_MENU
if errorlevel 2 goto REPARO_MENU
if errorlevel 1 goto ADAPTADORES_MENU
goto MAIN_MENU

:: ==========================================================================
:: MENU 1: DETECCAO AUTOMATICA E ATIVADOR DE PLACAS DE REDE
:: ==========================================================================
:ADAPTADORES_MENU
setlocal EnableDelayedExpansion
cls
echo.
echo      ________________________________________________________________________
echo.
echo         Gerenciador de Adaptadores de Rede
echo      ________________________________________________________________________
echo.

set count=0
for /f "skip=3 tokens=1,2,3*" %%A in ('netsh interface show interface') do (
    if not "%%D"=="" (
        set /a count+=1
        set "state_!count!=%%A"
        set "conn_!count!=%%B"
        set "name_!count!=%%D"
        set "stLabel=ATIVADA   "
        if /i "%%A"=="Disabled" set "stLabel=DESATIVADA"
        if /i "%%A"=="Desabilitado" set "stLabel=DESATIVADA"
        echo         [!count!] !stLabel! ^| %%D
    )
)

if !count!==0 (
    echo         [!] Nenhuma placa de rede detectada pelo sistema.
)

echo         ____________________________________________________________________
echo.
echo         [0] Voltar ao Menu Principal
echo      ________________________________________________________________________
echo.
set /p "sel=     Escolha o numero da placa para configurar [0-%count%] : "

if "%sel%"=="0" (
    endlocal
    goto MAIN_MENU
)

if not defined name_%sel% (
    endlocal
    goto ADAPTADORES_MENU
)

set "targetName=!name_%sel%!"
set "targetState=!state_%sel%!"

cls
echo.
echo      ________________________________________________________________________
echo.
echo         Placa Selecionada : %targetName%
echo         Status Atual      : %targetState%
echo      ________________________________________________________________________
echo.
echo         [1] ATIVAR Placa de Rede
echo         [2] DESATIVAR Placa de Rede
echo         [3] REINICIAR Placa de Rede (Desliga e Religar)
echo         ____________________________________________________________________
echo.
echo         [0] Voltar
echo      ________________________________________________________________________
echo.
choice /C:1230 /N /M "     Escolha uma acao [1,2,3,0] : "

if errorlevel 4 (
    endlocal
    goto ADAPTADORES_MENU
)
if errorlevel 3 (
    echo.
    echo      [*] Desativando "%targetName%"...
    netsh interface set interface name="%targetName%" admin=disabled >nul 2>&1
    timeout /t 2 >nul
    echo      [*] Ativando "%targetName%"...
    netsh interface set interface name="%targetName%" admin=enabled >nul 2>&1
    echo      [OK] Placa reiniciada com sucesso!
    timeout /t 2 >nul
    endlocal
    goto ADAPTADORES_MENU
)
if errorlevel 2 (
    echo.
    echo      [*] Desativando "%targetName%"...
    netsh interface set interface name="%targetName%" admin=disabled >nul 2>&1
    echo      [OK] Placa desativada!
    timeout /t 2 >nul
    endlocal
    goto ADAPTADORES_MENU
)
if errorlevel 1 (
    echo.
    echo      [*] Ativando "%targetName%"...
    netsh interface set interface name="%targetName%" admin=enabled >nul 2>&1
    echo      [OK] Placa ativada!
    timeout /t 3 >nul
    endlocal
    goto ADAPTADORES_MENU
)
endlocal
goto ADAPTADORES_MENU

:: ==========================================================================
:: MENU 2: REPARO RAPIDO DE REDE
:: ==========================================================================
:REPARO_MENU
cls
echo.
echo      ________________________________________________________________________
echo.
echo         Reparo Rapido e Limpeza de Rede
echo      ________________________________________________________________________
echo.
echo         [1] Limpar Cache DNS           (ipconfig /flushdns)
echo         [2] Renovar Endereco IP        (release + renew)
echo         [3] Resetar Winsock e TCP/IP   (Reparo completo de pilha)
echo         [4] Executar TODOS os reparos acima
echo         ____________________________________________________________________
echo.
echo         [0] Voltar ao Menu Principal
echo      ________________________________________________________________________
echo.
choice /C:12340 /N /M "     Digite uma opcao [1,2,3,4,0] : "

if errorlevel 5 goto MAIN_MENU
if errorlevel 4 (
    echo.
    ipconfig /flushdns
    ipconfig /release
    ipconfig /renew
    netsh winsock reset
    netsh int ip reset
    echo.
    echo      [OK] Todos os reparos foram aplicados.
    pause
    goto REPARO_MENU
)
if errorlevel 3 (
    echo.
    netsh winsock reset
    netsh int ip reset
    echo.
    echo      [!] Recomendado reiniciar o Windows apos o reset.
    pause
    goto REPARO_MENU
)
if errorlevel 2 (
    echo.
    ipconfig /release
    ipconfig /renew
    echo.
    pause
    goto REPARO_MENU
)
if errorlevel 1 (
    echo.
    ipconfig /flushdns
    echo.
    pause
    goto REPARO_MENU
)
goto REPARO_MENU

:: ==========================================================================
:: MENU 3: DIAGNOSTICO E LATENCIA
:: ==========================================================================
:DIAG_MENU
cls
echo.
echo      ________________________________________________________________________
echo.
echo         Diagnostico de Rede e Teste de Latencia
echo      ________________________________________________________________________
echo.
echo         [1] Exibir IPv4, Gateway e DNS Ativos
echo         [2] Testar Ping Cloudflare     (1.1.1.1)
echo         [3] Testar Ping Google         (8.8.8.8)
echo         [4] Ping Continuo              (Ctrl+C para encerrar)
echo         ____________________________________________________________________
echo.
echo         [0] Voltar ao Menu Principal
echo      ________________________________________________________________________
echo.
choice /C:12340 /N /M "     Digite uma opcao [1,2,3,4,0] : "

if errorlevel 5 goto MAIN_MENU
if errorlevel 4 (
    echo.
    ping 8.8.8.8 -t
    goto DIAG_MENU
)
if errorlevel 3 (
    echo.
    ping 8.8.8.8 -n 5
    echo.
    pause
    goto DIAG_MENU
)
if errorlevel 2 (
    echo.
    ping 1.1.1.1 -n 5
    echo.
    pause
    goto DIAG_MENU
)
if errorlevel 1 (
    echo.
    ipconfig /all | findstr /C:"Adapter" /C:"Adaptador" /C:"IPv4" /C:"Gateway" /C:"DNS"
    echo.
    pause
    goto DIAG_MENU
)
goto DIAG_MENU
