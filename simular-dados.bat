@echo off
setlocal
cd /d "%~dp0"
title Dados simulados - Monitor OBD-II
set "URL=http://localhost:3000"
set "USUARIO=painel"
set "SENHA="
if exist ".env" (
  for /f "usebackq tokens=1,* delims==" %%a in (".env") do (
    if /i "%%a"=="PAINEL_SENHA" set "SENHA=%%b"
    if /i "%%a"=="PAINEL_USUARIO" set "USUARIO=%%b"
  )
)
where curl >nul 2>&1
if errorlevel 1 goto sem_curl

:menu
cls
echo ============================================
echo   Dados simulados no monitor OBD-II
echo ============================================
echo   Tudo que for criado aqui aparece no painel marcado como SIMULADO.
echo   Dados REAIS so chegam pelo ESP32 conectado ao carro.
echo.
echo   [1] Ligar a simulacao
echo   [2] Desligar a simulacao
echo   [3] Ver o estado da comunicacao
echo   [4] Abrir o painel no navegador
echo   [0] Sair
echo.
set "op="
set /p op=Escolha uma opcao: 
if "%op%"=="1" goto ligar
if "%op%"=="2" goto desligar
if "%op%"=="3" goto estado
if "%op%"=="4" goto abrir
if "%op%"=="0" exit /b 0
goto menu

:ligar
echo.
curl -sf -m 10 -u "%USUARIO%:%SENHA%" -X POST "%URL%/api/simulacao" -H "Content-Type: application/json" -d "{\"ativo\":true}"
if errorlevel 1 goto sem_api
echo.
echo.
echo Simulacao LIGADA. Uma leitura simulada e criada a cada 2 segundos.
echo Ela continua ate voce desligar ou parar o servidor.
echo Ao conectar o carro, DESLIGUE a simulacao para nao misturar com os dados reais.
pause
goto menu

:desligar
echo.
curl -sf -m 10 -u "%USUARIO%:%SENHA%" -X POST "%URL%/api/simulacao" -H "Content-Type: application/json" -d "{\"ativo\":false}"
if errorlevel 1 goto sem_api
echo.
echo.
echo Simulacao DESLIGADA.
pause
goto menu

:estado
echo.
curl -sf -m 10 -u "%USUARIO%:%SENHA%" "%URL%/api/status"
if errorlevel 1 goto sem_api
echo.
echo.
echo Como ler: "simulacao" true = simulacao ligada.
echo   ultima.origem "real" = a ultima leitura veio do ESP32; "simulado" = veio da simulacao.
echo   reais_ultimo_minuto maior que 0 = o ESP32 esta enviando dados agora.
pause
goto menu

:abrir
start "" "%URL%"
goto menu

:sem_api
echo.
echo [ERRO] Nao foi possivel falar com a API em %URL%.
echo   - Confira se o iniciar-obd2.bat esta rodando (janela OBD2-API aberta).
echo   - Se o painel tem senha, confira PAINEL_SENHA no arquivo .env.
pause
goto menu

:sem_curl
echo [ERRO] O programa curl nao foi encontrado. Ele vem no Windows 10 e 11; atualize o Windows.
pause
exit /b 1
