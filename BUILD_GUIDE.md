# XPath Parser 构建指南

本文档详细说明了如何构建和部署 XPath Parser 项目。

## 📁 项目结构

```
godemo/
├── src/xpath/           # 源代码目录
│   ├── parser.go        # 核心解析器
│   ├── server.go        # Web服务器
│   ├── xpath.go         # 主程序入口
│   ├── example.html     # 示例HTML文件
│   └── xpath1_test.go   # 测试文件
├── build.sh             # Linux/macOS构建脚本
├── build.bat            # Windows构建脚本
├── Makefile            # Make构建工具
├── README.md           # 项目说明
├── EXAMPLES.md         # 使用示例
├── CHANGELOG.md        # 版本更新记录
├── BUILD_GUIDE.md      # 构建指南（本文档）
├── go.mod              # Go模块文件
└── go.sum              # Go依赖校验文件
```

## 🛠️ 构建工具

项目提供了三种构建方式：

### 1. 使用构建脚本（推荐）

#### Linux/macOS:
```bash
# 构建当前平台
./build.sh build

# 构建所有平台
./build.sh build-all

# 清理构建产物
./build.sh clean

# 查看帮助
./build.sh help
```

#### Windows:
```cmd
# 构建当前平台
build.bat build

# 构建所有平台
build.bat build-all

# 清理构建产物
build.bat clean

# 查看帮助
build.bat help
```

### 2. 使用Makefile

```bash
# 查看所有可用命令
make help

# 构建当前平台
make build

# 构建所有平台
make build-all

# 运行测试
make test

# 清理构建产物
make clean

# 创建发布包
make package

# 安装到本地系统
make install-local

# 启动开发服务器
make server
```

### 3. 手动构建

```bash
# 进入源码目录
cd src/xpath

# 构建当前平台
go build -ldflags "-s -w" -o ../../build/xpath-parser .

# 交叉编译示例（Windows amd64）
GOOS=windows GOARCH=amd64 go build -ldflags "-s -w" -o ../../build/windows-amd64/xpath-parser.exe .
```

## 📦 支持的平台

| 操作系统 | 架构 | 文件名 |
|---------|------|--------|
| Linux | amd64 | xpath-parser |
| Linux | arm64 | xpath-parser |
| macOS | amd64 | xpath-parser |
| macOS | arm64 | xpath-parser |
| Windows | amd64 | xpath-parser.exe |
| Windows | arm64 | xpath-parser.exe |
| FreeBSD | amd64 | xpath-parser |
| OpenBSD | amd64 | xpath-parser |

## 🔧 构建配置

### 构建标志
- `-s`: 去除符号表
- `-w`: 去除调试信息  
- `-X main.Version=v1.0.0`: 设置版本信息

### 环境变量
- `CGO_ENABLED=0`: 禁用CGO，确保静态编译
- `GOOS`: 目标操作系统
- `GOARCH`: 目标架构

## 📋 构建产物

构建完成后，产物位于 `build/` 目录：

```
build/
├── xpath-parser                    # 当前平台可执行文件
├── example.html                    # 示例文件
├── linux-amd64/
│   ├── xpath-parser
│   └── example.html
├── windows-amd64/
│   ├── xpath-parser.exe
│   └── example.html
├── darwin-amd64/
│   ├── xpath-parser
│   └── example.html
└── xpath-parser-v1.0.0-*.tar.gz   # 压缩包
```

## ⚡ 快速开始

### 构建并测试
```bash
# 使用构建脚本
./build.sh build

# 测试程序
echo '<html><head><title>测试</title></head></html>' | ./build/xpath-parser -e "//title/text()"

# 预期输出：
# {"success":true,"msg":"","data":["测试"]}
```

### 一键构建所有平台
```bash
# 使用Makefile（推荐）
make build-all package

# 或使用构建脚本
./build.sh build-all
```

## 🔍 故障排除

### 常见问题

#### 1. Go环境问题
```bash
# 检查Go版本
go version

# 确保为Go 1.19+
```

#### 2. 权限问题
```bash
# 为构建脚本添加执行权限
chmod +x build.sh
```

#### 3. 依赖问题
```bash
# 更新依赖
cd src/xpath && go mod tidy
```

#### 4. 交叉编译失败
```bash
# 确保目标平台支持
go tool dist list | grep -E "(linux|windows|darwin|freebsd|openbsd)"
```

### 调试构建

#### 查看详细构建信息
```bash
# 使用make的详细模式
make build VERBOSE=1

# 或查看Go构建详情
cd src/xpath && go build -x -v .
```

#### 检查构建产物
```bash
# 查看文件信息
file build/xpath-parser

# 查看文件大小
du -h build/xpath-parser

# 测试可执行性
./build/xpath-parser --help
```

## 📈 性能优化

### 构建优化
- 使用 `-ldflags "-s -w"` 减小文件大小
- 启用 `CGO_ENABLED=0` 生成静态二进制
- 使用 `go build -trimpath` 去除路径信息

### 示例：优化构建
```bash
CGO_ENABLED=0 go build -trimpath -ldflags "-s -w -X main.Version=v1.0.0" -o xpath-parser .
```

## 🚀 发布流程

### 1. 准备发布
```bash
# 更新版本号
export VERSION="v1.0.1"

# 更新CHANGELOG.md
# 提交代码变更
git add .
git commit -m "Release $VERSION"
git tag $VERSION
```

### 2. 构建发布版本
```bash
# 构建所有平台并创建压缩包
make clean
make build-all
make package

# 验证构建产物
ls -la build/
```

### 3. 上传发布包
```bash
# GitHub Release
gh release create $VERSION build/*.tar.gz build/*.zip

# 或手动上传到发布页面
```

## 📊 构建统计

### 查看项目信息
```bash
make info
```

### 代码统计
```bash
make stats
```

### 构建时间基准
```bash
# 测量构建时间
time make build

# 测量所有平台构建时间
time make build-all
```

## 🔒 安全考虑

### 构建安全
- 使用固定的Go版本
- 验证依赖的完整性
- 在隔离环境中构建

### 分发安全
- 提供SHA256校验和
- 使用签名验证
- 通过安全渠道分发

## 🤖 自动化构建

### GitHub Actions示例
```yaml
name: Build
on: [push, tag]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - uses: actions/setup-go@v3
      with:
        go-version: '1.19'
    - run: make build-all
    - run: make package
```

### Docker构建
```dockerfile
FROM golang:1.19-alpine AS builder
WORKDIR /app
COPY . .
RUN make build

FROM alpine:latest
RUN apk --no-cache add ca-certificates
WORKDIR /root/
COPY --from=builder /app/build/xpath-parser .
CMD ["./xpath-parser"]
```

---

**提示**: 如果遇到构建问题，请检查Go版本（需要1.19+）并确保所有依赖都已正确安装。更多帮助请参考README.md或EXAMPLES.md文档。