# 本地 RAG 知识库问答应用

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.10%2B-blue.svg)](https://www.python.org/)
[![Streamlit](https://img.shields.io/badge/Streamlit-App-FF4B4B.svg)](https://streamlit.io/)
[![Ollama](https://img.shields.io/badge/LLM-Ollama-black.svg)](https://ollama.com/)

一个基于 **Streamlit + LangChain + Ollama + HuggingFace Embeddings + FAISS** 的本地 RAG 知识库问答应用。  
支持上传文档、本地向量化、检索增强生成，并在本机通过 Ollama 运行大语言模型，数据不出本地。

---

## ✨ 功能特性

- 📄 支持上传文档并自动切分、向量化
- 🔍 基于 FAISS 的本地向量检索
- 🧠 使用 `BAAI/bge-m3` 生成文本嵌入
- 🦙 通过 Ollama 调用本地大模型进行问答
- 🖥️ Streamlit 提供简洁的 Web 交互界面
- 🔒 本地运行，无需将知识库上传到第三方服务
- ⚡ 提供 Windows 一键部署脚本 `deploy.bat`

---

## 🏗️ 技术栈

| 组件 | 用途 |
|---|---|
| Streamlit | Web 前端与交互 |
| LangChain | RAG 流程编排 |
| Ollama | 本地大语言模型运行时 |
| HuggingFace Embeddings | 文本向量化 |
| FAISS | 本地向量数据库 |
| BAAI/bge-m3 | 嵌入模型 |
| python-dotenv | 环境变量管理 |

---

## 📁 项目结构

```text
.
├── main.py                 # Streamlit 应用入口
├── requirements.txt        # Python 依赖
├── deploy.bat              # Windows 一键部署脚本
├── .env.example            # 环境变量示例（可选）
├── README.md
└── data/                   # 本地文档/索引目录（可选）
如果你的入口文件不是 main.py，请同步修改 deploy.bat 中的 MAIN_SCRIPT 变量。

✅ 前置条件
Python 3.10+

Ollama：https://ollama.com/download

Windows 用户建议使用 PowerShell 或 CMD 运行脚本

首次运行需要下载嵌入模型，建议保持网络畅通

如需 GPU 加速，请自行安装对应版本的 PyTorch/CUDA

检查 Python：

bash
python --version
检查 Ollama：

bash
ollama --version
🚀 快速开始（Windows 一键部署）
安装 Ollama 并确保 ollama 命令可用。

将项目文件放在同一目录，确认存在：

main.py

requirements.txt

deploy.bat

双击 deploy.bat，或在项目目录执行：

bat
deploy.bat
脚本会自动完成：

检查 Python

创建并激活 .venv

安装 requirements.txt 依赖

检查并启动 Ollama 服务

检查并拉取所需模型

启动 Streamlit

启动成功后访问：

text
http://localhost:8501
首次运行会安装依赖并拉取模型，耗时较长；后续运行会跳过已完成的步骤。

🧑‍💻 手动部署
方式一：venv + pip（推荐，与一键脚本一致）
bash
# 1. 创建虚拟环境
python -m venv .venv

# 2. 激活虚拟环境
# Windows CMD
.venv\Scripts\activate.bat
# Windows PowerShell
.venv\Scripts\Activate.ps1
# macOS / Linux
source .venv/bin/activate

# 3. 安装依赖（国内可使用镜像）
python -m pip install --upgrade pip
python -m pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple

# 4. 启动 Ollama（另开一个终端）
ollama serve

# 5. 拉取模型（按 main.py 中实际使用的模型修改）
ollama pull llama3.2

# 6. 启动应用
python -m streamlit run main.py
请使用 python -m streamlit run main.py，不要直接使用全局的 streamlit 命令，避免 Python 环境混用。

方式二：使用 uv
如果项目已维护 pyproject.toml，可以使用 uv：

bash
# 安装 uv（macOS / Linux）
curl -LsSf https://astral.sh/uv/install.sh | sh

# Windows PowerShell 安装 uv
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"

# 同步依赖
uv sync

# 启动应用
uv run streamlit run main.py
如果只有 requirements.txt，也可以：

bash
uv venv
uv pip install -r requirements.txt
uv run streamlit run main.py
⚙️ 配置说明
建议在项目根目录创建 .env，或在 main.py 中直接修改对应配置。

env
# HuggingFace 镜像（国内网络建议开启）
HF_ENDPOINT=https://hf-mirror.com

# Ollama 服务地址
OLLAMA_BASE_URL=http://localhost:11434

# Ollama 模型名称，需与 main.py 中调用一致
OLLAMA_MODEL=llama3.2

# 嵌入模型
EMBEDDING_MODEL=BAAI/bge-m3
常见配置位置：

配置	位置	说明
Ollama 模型	main.py / .env	改成你已 ollama pull 的模型
嵌入模型	main.py	默认 BAAI/bge-m3，注意大小写
HuggingFace 镜像	main.py 顶部或 .env	os.environ["HF_ENDPOINT"] = "https://hf-mirror.com"
入口文件	deploy.bat 的 MAIN_SCRIPT	默认 main.py
pip 镜像	deploy.bat 的 PIP_INDEX	默认清华源
🧠 关于嵌入模型
默认使用 BAAI/bge-m3。注意模型 ID 是 BAAI（大写字母 I），不是 BAAl（小写字母 l）。

代码中推荐写法：

python
import os
os.environ["HF_ENDPOINT"] = "https://hf-mirror.com"

from langchain_huggingface import HuggingFaceEmbeddings

embeddings = HuggingFaceEmbeddings(
    model_name="BAAI/bge-m3",
    model_kwargs={"device": "cpu"},  # 有 GPU 可改为 "cuda"
    encode_kwargs={"normalize_embeddings": True},
)
如需从 ModelScope 下载到本地：

bash
modelscope download --model BAAI/bge-m3 --local_dir ./bge-m3
然后在代码中将 model_name 改为 "./bge-m3"。

🦙 关于 Ollama
启动服务：

bash
ollama serve
拉取模型：

bash
ollama pull llama3.2
# 或
ollama pull qwen2.5
ollama pull deepseek-r1
确认服务可用：

bash
curl http://localhost:11434
如果 main.py 中使用的模型不是 llama3.2，请同步修改：

main.py 中的模型名

deploy.bat 中的 OLLAMA_MODEL

🖥️ 使用方式
启动应用后打开 http://localhost:8501

上传知识库文档

等待文档切分和向量化完成

在对话框中提问

应用会检索相关片段并调用本地 Ollama 模型生成回答

🛠️ 常见问题
1. ModuleNotFoundError: No module named 'langchain_huggingface'
依赖没有安装在当前虚拟环境中，或 Streamlit 使用了全局 Python。

解决：

bash
# 确认已激活 .venv
where python

# 重新安装依赖
python -m pip install -r requirements.txt

# 使用当前环境启动
python -m streamlit run main.py
2. LangChain 导入报错
新版 LangChain 已拆分子包，请使用以下导入：

python
from langchain_text_splitters import CharacterTextSplitter
from langchain_huggingface import HuggingFaceEmbeddings
from langchain_community.vectorstores import FAISS
不要继续使用：

python
from langchain.text_splitter import ...
from langchain.embeddings import ...
from langchain.vectorstores import ...
3. ModelScope 404 / record not found
模型 ID 写错了。请使用：

text
BAAI/bge-m3
而不是 BAAl/bge-m3。

4. IndentationError: unexpected indent
检查 main.py 第一行，删除行首空格或 Tab，确保 from dotenv import load_dotenv 顶格。

5. Ollama 未启动或端口占用
bash
ollama serve
检查 11434 端口：

bat
netstat -ano | findstr ":11434"
如果被占用，请结束占用进程或修改 Ollama 服务端口。

6. 首次启动很慢
首次运行需要：

安装 Python 依赖

下载 BAAI/bge-m3 嵌入模型

拉取 Ollama 模型

请耐心等待。后续启动会复用缓存。

7. sentence-transformers 安装冲突
先单独安装兼容版本，再重新安装依赖：

bash
python -m pip install "sentence-transformers>=5.2.0"
python -m pip install -r requirements.txt
🧩 自定义与扩展
替换嵌入模型：修改 main.py 中的 model_name

替换 Ollama 模型：修改 main.py 与 deploy.bat 中的模型名

调整文档切分参数：修改 CharacterTextSplitter 的 chunk_size、chunk_overlap

更换向量库：将 FAISS 替换为 Chroma、Milvus 等

增加文档格式：在文档加载部分增加对应 Loader

📄 许可证
本项目基于 Apache License 2.0 开源。

你可以自由使用、修改和分发本项目，但需保留版权声明和许可证声明。
完整许可证文本请参见 LICENSE 文件。
