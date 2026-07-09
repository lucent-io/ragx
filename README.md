# RAGX

RAGX 是 Faber RAG 的总仓库，通过 Git 子模块统一管理后端与前端项目。

## 子仓库

| 目录 | 仓库 | 作用 |
| --- | --- | --- |
| `faber-rag/faber-rag/` | `git@github.com:luyunix/faber-rag.git` | Python 后端，提供文档处理、混合检索、评估、追踪和 FastAPI 接口 |
| `faber-rag-ui/` | `git@github.com:luyunix/faber-rag-ui.git` | React 前端，提供数据浏览、文档处理、智能查询、评估面板和系统原理页面 |

总仓库只记录两个子仓库当前使用的提交版本。后端和前端仍保留各自独立的提交历史与远程仓库。

## 首次获取项目

推荐在克隆总仓库时同时拉取子模块：

```bash
git clone --recurse-submodules git@github.com:luyunix/ragx.git
cd ragx
```

如果已经克隆但子仓库目录为空，执行：

```bash
git submodule update --init --recursive
```

## 环境准备

### 后端

需要 Python 3.10 或更高版本。进入后端目录后创建虚拟环境并安装依赖：

```bash
cd faber-rag/faber-rag
python3 -m venv .venv
.venv/bin/pip install -e .
cp .env.example .env
```

然后在 `.env` 中填写实际使用的模型 API Key。

### 前端

需要 Node.js 和 npm：

```bash
cd faber-rag-ui
npm install
cp .env.example .env
```

## 一键启动

在总仓库根目录执行：

```bash
./start.sh
```

脚本会同时启动：

- 后端 API：`http://localhost:8000`
- API 文档：`http://localhost:8000/docs`
- 前端页面：`http://localhost:3001`

运行日志保存在根目录 `.logs/backend.log` 和 `.logs/frontend.log`。按 `Ctrl+C` 会停止由脚本启动的两个服务。

可以通过环境变量修改端口：

```bash
API_PORT=8100 UI_PORT=3100 ./start.sh
```

如果目标端口已经被其他进程监听，脚本会保留现有进程并跳过对应服务，不会主动结束它。

## 日常开发

修改子仓库代码后，应先在子仓库中提交，再回到总仓库更新子模块指针：

```bash
cd faber-rag-ui
git add -A
git commit -m "描述本次前端修改"

cd ..
git add faber-rag-ui
git commit -m "更新前端子模块"
```

后端操作方式相同，只需将目录替换为 `faber-rag/faber-rag`。

拉取总仓库最新代码后，使用下面的命令同步子模块版本：

```bash
git pull
git submodule update --init --recursive
```
