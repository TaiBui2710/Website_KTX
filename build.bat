@echo off
setlocal
if exist "%~dp0local.env.bat" call "%~dp0local.env.bat"

if not defined JAVA_RELEASE set "JAVA_RELEASE=21"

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

set "RESOLVED_TOMCAT="
if defined TOMCAT_HOME if exist "%TOMCAT_HOME%\lib\servlet-api.jar" set "RESOLVED_TOMCAT=%TOMCAT_HOME%"
if not defined RESOLVED_TOMCAT if exist "%~dp0.tomcat\lib\servlet-api.jar" set "RESOLVED_TOMCAT=%~dp0.tomcat"
if not defined RESOLVED_TOMCAT if defined CATALINA_HOME if exist "%CATALINA_HOME%\lib\servlet-api.jar" set "RESOLVED_TOMCAT=%CATALINA_HOME%"
if not defined RESOLVED_TOMCAT if exist "C:\xampp\tomcat\lib\servlet-api.jar" set "RESOLVED_TOMCAT=C:\xampp\tomcat"

if not defined RESOLVED_TOMCAT (
    echo [ERROR] Khong tim thay Tomcat 10.1+ ^(lib\servlet-api.jar^).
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

pushd "%~dp0" || exit /b 1
if not exist "WebContent\WEB-INF\classes" mkdir "WebContent\WEB-INF\classes"
"%JAVAC_EXE%" --release %JAVA_RELEASE% -encoding UTF-8 -cp "%SERVLET_API%;WebContent\WEB-INF\lib\*" -d "WebContent\WEB-INF\classes" ^
    src\controller\*.java src\model\bean\*.java src\model\bo\*.java src\model\dao\*.java src\util\*.java
set "BUILD_RESULT=%ERRORLEVEL%"
popd
if not "%BUILD_RESULT%"=="0" exit /b %BUILD_RESULT%
echo Java compilation completed.
