@echo off
setlocal
 title GRAMSURAKSHA Arduino Bridge
 echo ================================================
 echo       GRAMSURAKSHA - Arduino Bluetooth Bridge
 echo ================================================
 echo.
 set "SITE=https://gramsuraksha-11.onrender.com"
 set /p "SITE_INPUT=Render URL [%SITE%]: "
 if not "%SITE_INPUT%"=="" set "SITE=%SITE_INPUT%"
 set "COMPORT=COM5"
 set /p "PORT_INPUT=Arduino Bluetooth COM port [%COMPORT%]: "
 if not "%PORT_INPUT%"=="" set "COMPORT=%PORT_INPUT%"
 set "DEVICE=uno-tank-1"
 set /p "DEVICE_INPUT=Device ID [%DEVICE%]: "
 if not "%DEVICE_INPUT%"=="" set "DEVICE=%DEVICE_INPUT%"
 echo.
 echo Enter the exact GS_DEVICE_TOKEN configured in Render.
 set /p "TOKEN=Device token: "
 if "%TOKEN%"=="" (
   echo ERROR: Device token cannot be blank.
   pause
   exit /b 1
 )
 echo.
 where python >nul 2>nul
 if errorlevel 1 (
   echo ERROR: Python was not found. Install Python and enable Add Python to PATH.
   pause
   exit /b 1
 )
 cd /d "%~dp0gs_backend"
 if not exist "gs_bt_bridge.py" (
   echo ERROR: gs_bt_bridge.py was not found. Extract the complete project ZIP first.
   pause
   exit /b 1
 )
 echo Checking pyserial...
 python -c "import serial" >nul 2>nul
 if errorlevel 1 (
   echo Installing pyserial...
   python -m pip install pyserial
   if errorlevel 1 (
     echo ERROR: Could not install pyserial.
     pause
     exit /b 1
   )
 )
 echo.
 echo Starting bridge...
 echo Website: %SITE%
 echo Serial port: %COMPORT%
 echo Device ID: %DEVICE%
 echo Keep this window open. Press Ctrl+C to stop.
 echo.
 python gs_bt_bridge.py --port "%COMPORT%" --device "%DEVICE%" --token "%TOKEN%" --api "%SITE%"
 echo.
 echo Bridge stopped or exited. Read any error above.
 pause
