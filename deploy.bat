@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul

REM ===== 配置区（按需修改）=====
set "VENV_DIR=.venv"
set "REQUIREMENTS=requirements.txt"
set "MAIN_SCRIPT=main.py"
set "OLLAMA_MODEL=llama3.2"
set "PIP_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple"
REM ============================

pushd "%~dp0"
echo.
echo ========================================
echo   RAG 应用一键部署
echo   项目目录: %CD%
echo ========================================
echo.


REM ---------- [1/6] 检查 Python ----------
echo [1/6] 检查 Python...
python --version >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到 Python。
    echo 请先安装 Python 3.10+，安装时务必勾选 "Add Python to PATH"。
    echo 下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)
for /f "tokens=2" %%v in ('python --version 2^>^&1') do set "PY_VER=%%v"
echo   已找到 Python %PY_VER%


REM ---------- [2/6] 创建并激活虚拟环境 ----------
echo.
echo [2/6] 准备虚拟环境...
if not exist "%VENV_DIR%\Scripts\activate.bat" (
    echo   创建 venv: %VENV_DIR%
    python -m venv "%VENV_DIR%"
    if errorlevel 1 (
        echo [错误] 虚拟环境创建失败。
        pause
        exit /b 1
    )
) else (
    echo   检测到已有虚拟环境，跳过创建。
)
call "%VENV_DIR%\Scripts\activate.bat"
if errorlevel 1 (
    echo [错误] 虚拟环境激活失败。
    pause
    exit /b 1
)
echo   当前 Python: 
where python


REM ---------- [3/6] 安装依赖 ----------
echo.
echo [3/6] 安装依赖（使用国内镜像加速）...
python -m pip install --upgrade pip --quiet
python -m pip install -r "%REQUIREMENTS%" -i %PIP_INDEX% --quiet
if errorlevel 1 (
    echo [错误] 依赖安装失败。
    echo 请手动检查 %REQUIREMENTS% 中的版本组合，或先执行：
    echo    pip install "sentence-transformers>=5.2.0"
    echo 再重新运行本脚本。
    pause
    exit /b 1
)
echo   依赖安装完成。


REM ---------- [4/6] 检查并启动 Ollama ----------
echo.
echo [4/6] 检查 Ollama 服务...
where ollama >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到 Ollama。
    echo 请先安装 Ollama: https://ollama.com/download
    echo 安装后重新打开终端，再运行本脚本。
    pause
    exit /b 1
)

REM 先检查 11434 端口是否已在监听
netstat -ano | findstr ":11434" | findstr "LISTENING" >nul 2>&1
if errorlevel 1 (
    echo   Ollama 服务未运行，正在后台启动...
    start "Ollama" /B ollama serve >nul 2>&1
    echo   等待 Ollama 就绪...
    set "OLLAMA_READY=0"
    for /l %%i in (1,1,30) do (
        timeout /t 2 /nobreak >nul
        curl -s http://localhost:11434 >nul 2>&1
        if not errorlevel 1 (
            set "OLLAMA_READY=1"
            goto :ollama_ready
        )
    )
    :ollama_ready
    if "!OLLAMA_READY!"=="0" (
        echo [错误] Ollama 在 60 秒内未能就绪。
        echo 请手动执行 "ollama serve" 查看日志，或检查 11434 端口是否被占用。
        pause
        exit /b 1
    )
    echo   Ollama 已启动并就绪。
) else (
    echo   Ollama 服务已在运行。
)


REM ---------- [5/6] 拉取所需模型 ----------
echo.
echo [5/6] 检查模型: %OLLAMA_MODEL%
ollama list | findstr /I "%OLLAMA_MODEL%" >nul 2>&1
if errorlevel 1 (
    echo   模型 %OLLAMA_MODEL% 不存在，开始拉取...
    echo   首次拉取可能需要较长时间，请耐心等待。
    ollama pull %OLLAMA_MODEL%
    if errorlevel 1 (
        echo [错误] 模型拉取失败。请检查网络或手动执行: ollama pull %OLLAMA_MODEL%
        pause
        exit /b 1
    )
) else (
    echo   模型 %OLLAMA_MODEL% 已存在，跳过拉取。
)


REM ---------- [6/6] 启动 Streamlit ----------
echo.
echo [6/6] 启动应用...
echo   浏览器将自动打开 http://localhost:8501
echo   关闭此窗口或按 Ctrl+C 可停止应用。
echo.
python -m streamlit run "%MAIN_SCRIPT%"

pause
