@echo off
setlocal enabledelayedexpansion

REM XPath解析器Windows构建脚本
REM 支持构建多个操作系统和架构的可执行文件

REM 设置项目信息
set PROJECT_NAME=xpath-parser
set VERSION=v1.0.0
set BUILD_DIR=build
set SOURCE_DIR=src\xpath

echo [INFO] XPath解析器构建脚本 - Windows版本
echo.

REM 检查Go环境
go version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Go环境未安装，请先安装Go语言环境
    exit /b 1
)

for /f "tokens=3" %%i in ('go version') do (
    echo [INFO] 检测到Go版本: %%i
    goto :version_found
)
:version_found

REM 获取命令行参数
set COMMAND=%1
if "%COMMAND%"=="" set COMMAND=build

if "%COMMAND%"=="help" goto :show_help
if "%COMMAND%"=="-h" goto :show_help
if "%COMMAND%"=="--help" goto :show_help
if "%COMMAND%"=="clean" goto :clean_build
if "%COMMAND%"=="build" goto :build_current
if "%COMMAND%"=="build-all" goto :build_all

echo [ERROR] 未知命令: %COMMAND%
goto :show_help

:build_current
echo [INFO] 构建当前平台...
call :setup_build_dir
call :build_platform_current
goto :end

:build_all
echo [INFO] 构建所有支持的平台...
call :setup_build_dir

REM 构建所有平台
call :build_platform linux amd64
call :build_platform linux arm64
call :build_platform darwin amd64
call :build_platform darwin arm64
call :build_platform windows amd64
call :build_platform windows arm64
call :build_platform freebsd amd64

echo.
echo [INFO] ========== 构建总结 ==========
echo [INFO] 所有平台构建完成！
echo [INFO] 构建产物位置: %BUILD_DIR%\
dir %BUILD_DIR% /b
goto :end

:build_platform_current
for /f %%i in ('go env GOOS') do set current_os=%%i
for /f %%i in ('go env GOARCH') do set current_arch=%%i
echo [INFO] 当前平台: !current_os!/!current_arch!
call :build_platform !current_os! !current_arch!
goto :eof

:build_platform
set goos=%1
set goarch=%2
set output_name=%PROJECT_NAME%

if "%goos%"=="windows" (
    set output_name=%PROJECT_NAME%.exe
)

set output_dir=%BUILD_DIR%\%goos%-%goarch%
set output_path=%output_dir%\!output_name!

echo [INFO] 正在构建 %goos%/%goarch%...

if not exist "%output_dir%" mkdir "%output_dir%"

REM 设置环境变量并构建
set GOOS=%goos%
set GOARCH=%goarch%
set CGO_ENABLED=0

go build -ldflags "-s -w -X main.Version=%VERSION%" -o "%output_path%" ".\%SOURCE_DIR%"

if errorlevel 0 (
    echo [SUCCESS] 构建完成 %goos%/%goarch%
    REM 复制示例文件
    if exist "%SOURCE_DIR%\example.html" (
        copy "%SOURCE_DIR%\example.html" "%output_dir%\" >nul
    )
    call :create_archive %goos%-%goarch%
) else (
    echo [ERROR] 构建失败 %goos%/%goarch%
)
goto :eof

:create_archive
set platform=%1
set archive_name=%PROJECT_NAME%-%VERSION%-%platform%

cd %BUILD_DIR%
if exist "C:\Program Files\7-Zip\7z.exe" (
    "C:\Program Files\7-Zip\7z.exe" a "%archive_name%.zip" "%platform%" >nul
    echo [SUCCESS] 创建压缩包: %archive_name%.zip
) else if exist "C:\Windows\System32\tar.exe" (
    tar -czf "%archive_name%.tar.gz" "%platform%"
    echo [SUCCESS] 创建压缩包: %archive_name%.tar.gz
) else (
    echo [WARNING] 未找到压缩工具，跳过压缩包创建
)
cd ..
goto :eof

:setup_build_dir
if exist "%BUILD_DIR%" (
    echo [WARNING] 清理旧的构建目录
    rmdir /s /q "%BUILD_DIR%"
)
mkdir "%BUILD_DIR%"
echo [INFO] 创建构建目录: %BUILD_DIR%
goto :eof

:clean_build
if exist "%BUILD_DIR%" (
    rmdir /s /q "%BUILD_DIR%"
    echo [SUCCESS] 清理构建目录完成
) else (
    echo [WARNING] 构建目录不存在
)
goto :end

:show_help
echo XPath解析器构建脚本 - Windows版本
echo.
echo 用法:
echo   %0 [命令]
echo.
echo 命令:
echo   build       构建当前平台的可执行文件
echo   build-all   构建所有支持平台的可执行文件
echo   clean       清理构建产物
echo   help        显示此帮助信息
echo.
echo 示例:
echo   %0 build        # 构建当前平台
echo   %0 build-all    # 构建所有平台
echo   %0 clean        # 清理构建目录
goto :end

:end
pause