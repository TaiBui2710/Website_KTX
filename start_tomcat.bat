@echo off
setlocal
if exist "%~dp0local.env.bat" call "%~dp0local.env.bat"

if not defined TOMCAT_HTTP_PORT set "TOMCAT_HTTP_PORT=8180"
if not defined TOMCAT_SHUTDOWN_PORT set "TOMCAT_SHUTDOWN_PORT=8185"

set "JAVAC_EXE="
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\javac.exe" set "JAVAC_EXE=%JAVA_HOME%\bin\javac.exe"
if not defined JAVAC_EXE (
    for /f "delims=" %%I in ('where javac 2^>nul') do if not defined JAVAC_EXE set "JAVAC_EXE=%%I"
)
if not defined JAVAC_EXE if exist "C:\Program Files\Java\jdk-21\bin\javac.exe" set "JAVAC_EXE=C:\Program Files\Java\jdk-21\bin\javac.exe"

if not defined JAVAC_EXE (
    echo [ERROR] Khong tim thay javac.exe. Hay dat bien moi truong JAVA_HOME tro toi JDK 21 hoac khai bao trong local.env.bat.
    exit /b 1
)

for %%I in ("%JAVAC_EXE%") do set "JDK_BIN=%%~dpI"
set "JAR_EXE=%JDK_BIN%jar.exe"
if not exist "%JAR_EXE%" (
    echo [ERROR] Khong tim thay jar.exe trong "%JDK_BIN%". Hay tro JAVA_HOME toi thu muc JDK day du.
    exit /b 1
)
if not defined JAVA_HOME (
    for %%I in ("%JDK_BIN%..") do set "JAVA_HOME=%%~fI"
)
set "JRE_HOME="

set "RESOLVED_TOMCAT="
if defined TOMCAT_HOME if exist "%TOMCAT_HOME%\bin\catalina.bat" if exist "%TOMCAT_HOME%\lib\servlet-api.jar" set "RESOLVED_TOMCAT=%TOMCAT_HOME%"
if not defined RESOLVED_TOMCAT if exist "%~dp0.tomcat\bin\catalina.bat" if exist "%~dp0.tomcat\lib\servlet-api.jar" set "RESOLVED_TOMCAT=%~dp0.tomcat"
if not defined RESOLVED_TOMCAT if defined CATALINA_HOME if exist "%CATALINA_HOME%\bin\catalina.bat" if exist "%CATALINA_HOME%\lib\servlet-api.jar" set "RESOLVED_TOMCAT=%CATALINA_HOME%"
if not defined RESOLVED_TOMCAT if exist "C:\xampp\tomcat\bin\catalina.bat" if exist "C:\xampp\tomcat\lib\servlet-api.jar" set "RESOLVED_TOMCAT=C:\xampp\tomcat"

if not defined RESOLVED_TOMCAT (
    echo [ERROR] Khong tim thay Tomcat 10.1+ ^(bin\catalina.bat va lib\servlet-api.jar^).
    echo Hay khai bao TOMCAT_HOME trong local.env.bat hoac giai nen Tomcat 10.1 vao thu muc .tomcat.
    exit /b 1
)
if "%RESOLVED_TOMCAT:~-1%"=="\" set "RESOLVED_TOMCAT=%RESOLVED_TOMCAT:~0,-1%"

set "SERVLET_API=%RESOLVED_TOMCAT%\lib\servlet-api.jar"
"%JAR_EXE%" tf "%SERVLET_API%" | findstr /C:"jakarta/servlet/http/HttpServlet.class" >nul
if errorlevel 1 (
    echo [ERROR] Tomcat tai "%RESOLVED_TOMCAT%" khong phai Tomcat 10+ ^(thieu jakarta.servlet^).
    echo Hay dat TOMCAT_HOME tro toi thu muc Tomcat 10.1+ trong local.env.bat.
    exit /b 1
)

set "CATALINA_HOME=%RESOLVED_TOMCAT%"
set "CATALINA_BASE=%RESOLVED_TOMCAT%"
set "CATALINA_TMPDIR=%CATALINA_BASE%\temp"
set "SERVER_CONFIG=%~dp0tomcat\server.xml"
set "APP_DOCBASE=%~dp0WebContent"
set JAVA_OPTS=%JAVA_OPTS% -Dtomcat.http.port=%TOMCAT_HTTP_PORT% -Dtomcat.shutdown.port=%TOMCAT_SHUTDOWN_PORT% "-Dapp.docBase=%APP_DOCBASE%"

if /i "%~1"=="stop" goto stop

call "%~dp0build.bat"
if errorlevel 1 exit /b %ERRORLEVEL%

echo Starting Tomcat from: %CATALINA_HOME%
echo Open: http://localhost:%TOMCAT_HTTP_PORT%/Website_KTX/guest/index_guest.html
call "%CATALINA_HOME%\bin\catalina.bat" run -config "%SERVER_CONFIG%"
exit /b %ERRORLEVEL%

:stop
echo Stopping Tomcat at: %CATALINA_HOME% ^(shutdown port %TOMCAT_SHUTDOWN_PORT%^)
call "%CATALINA_HOME%\bin\catalina.bat" stop -config "%SERVER_CONFIG%"
exit /b %ERRORLEVEL%
