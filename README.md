# RAGX

RAGX 是 Faber RAG 的总仓库，通过 Git 子模块统一管理后端与前端项目。

## 子仓库

| 目录 | 仓库 | 作用 |
| --- | --- | --- |
| `faber-rag/` | `git@github.com:lucent-io/faber-rag.git` | Python 后端，提供文档处理、混合检索、评估、追踪和 FastAPI 接口 |
| `faber-rag-ui/` | `git@github.com:lucent-io/faber-rag-ui.git` | React 前端，提供流程画布、数据浏览、评估面板和系统原理页面 |

总仓库只记录两个子仓库当前使用的提交版本。后端和前端仍保留各自独立的提交历史与远程仓库。

## 首次获取项目

推荐在克隆总仓库时同时拉取子模块：

```bash
git clone --recurse-submodules git@github.com:lucent-io/ragx.git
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
cd faber-rag
python3 -m venv .venv
.venv/bin/pip install -e .
cp .env.example .env
```

使用服务端编码模型、大模型增强或生成回答时，在 `.env` 中填写对应的 API Key。流程画布的本地哈希编码和引用片段输出可直接使用。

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

未指定 `API_PORT` 时，脚本从 8000 开始寻找可用端口，或复用已经运行的 Faber RAG API。显式指定的后端端口被其他应用占用时，脚本会提示更换端口。

## 流程画布

启动后进入 [流程画布](http://localhost:3001/workflow)。两个流程都可以拖动节点布局，点击节点编辑参数，浏览器会保存参数和布局。

1. 在「索引构建」的「文档输入」载入示例。
2. 选中「切分片段」，选择递归切分、固定长度或语义切分，点击「预览分块」查看实际文本。
3. 选中「写入索引」填写目标集合，再点击「运行流程」。
4. 构建完成后点击「查询此集合」。在「合并候选」可切换混合、纯向量或纯关键词检索，在「查询输出」选择返回引用片段或生成回答。

画布参数只用于本次运行。索引构建和查询结束后，点击节点可以查看对应的运行输出、耗时和命中片段。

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

后端操作方式相同，只需将目录替换为 `faber-rag`。

拉取总仓库最新代码后，使用下面的命令同步子模块版本：

```bash
git pull
git submodule sync --recursive
git submodule update --init --recursive
```
