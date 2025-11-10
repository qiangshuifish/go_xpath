# XPath Parser - 强大的HTML/XML解析器

[![Go Version](https://img.shields.io/badge/Go-1.21+-blue.svg)](https://golang.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20Windows%20%7C%20macOS-lightgrey.svg)]()

一个高性能、跨平台的HTML/XML解析器，支持XPath表达式解析和灵活的配置化解析。提供了命令行工具和Web API两种使用方式。

## 📋 目录

- [特性](#特性)
- [安装](#安装)
- [快速开始](#快速开始)
- [使用指南](#使用指南)
- [API文档](#api文档)
- [构建说明](#构建说明)
- [示例](#示例)
- [贡献](#贡献)

## ✨ 特性

- 🚀 **高性能解析**: 基于`antchfx/htmlquery`和`antchfx/xmlquery`库
- 🔧 **双解析模式**: 支持HTML和XML两种解析模式，提高兼容性
- 📝 **灵活配置**: 支持JSON配置化解析和单个XPath表达式解析
- 🌐 **多种接口**: 提供命令行工具和Web API服务
- 🎯 **结果处理**: 支持对解析结果进行二次处理和转换
- 📦 **跨平台**: 支持Linux、Windows、macOS等主流操作系统
- 🔄 **多种输出**: 支持HTML、文本内容、属性值等多种输出格式
- 💾 **多种输入**: 支持文件输入、标准输入、Base64编码等

## 🛠️ 安装

### 方式一：下载预编译版本 (推荐)

从[Releases页面](https://github.com/your-repo/xpath-parser/releases)下载对应平台的预编译版本。

### 方式二：从源码构建

确保安装了Go 1.21+版本：

```bash
# 克隆仓库
git clone https://github.com/your-repo/xpath-parser.git
cd xpath-parser

# 构建当前平台
./build.sh build

# 或构建所有平台
./build.sh build-all

# Windows用户使用
build.bat build
```

## 🚀 快速开始

### 命令行使用

```bash
# 基本XPath解析
./xpath-parser -e "//title" -h "<html><head><title>测试</title></head></html>"

# 使用配置文件解析
./xpath-parser -c '{"title":"//title","content":"//p"}' -h "<html><body><title>标题</title><p>内容</p></body></html>"

# 从文件读取HTML
./xpath-parser -e "//a/@href" -f example.html

# 启动Web服务器
./xpath-parser -s -p :8080
```

### Web API使用

启动服务器后，向`/parse`端点发送POST请求：

```bash
curl -X POST http://localhost:8080/parse \
  -H "Content-Type: application/json" \
  -d '{
    "html": "<html><body><h1>标题</h1><p>内容</p></body></html>",
    "xpath": "//h1",
    "config": "",
    "resultHandle": ""
  }'
```

## 📖 使用指南

### 命令行参数

| 参数 | 短名 | 描述 | 示例 |
|------|------|------|------|
| `--exp` | `-e` | XPath表达式 | `"//title"` |
| `--config` | `-c` | JSON配置 | `'{"title":"//title"}'` |
| `--html` | `-h` | HTML内容 | `"<html>..."` |
| `--file` | `-f` | HTML文件路径 | `"example.html"` |
| `--resultHandle` | `-r` | 结果处理器 | `'{"text":"//text()"}'` |
| `--enableBase64` | `-b` | 启用Base64解码 | `false` |
| `--server` | `-s` | 启动Web服务器 | `false` |
| `--port` | `-p` | 服务器端口 | `":8080"` |

### 配置格式

#### 基本配置

```json
{
  "title": "//title",
  "links": ["//a/@href"],
  "content": "//p"
}
```

#### 高级配置

```json
{
  "title_content": "//title",
  "title_html": "//title", 
  "link_attr": ["//a"],
  "nested": {
    "subtitle": "//h2",
    "paragraphs": ["//p"]
  }
}
```

#### 数据类型说明

- `key`: 单个元素，返回第一个匹配的结果
- `key[]`: 数组格式，返回所有匹配的结果
- `key_content`: 获取元素的文本内容
- `key_html`: 获取元素的HTML代码
- `key_attr`: 获取元素的属性值（需要在XPath中指定属性名）

### 结果处理器

当使用XPath表达式获取多个HTML片段时，可以使用结果处理器对每个片段进行二次解析：

```bash
# 第一步：获取所有链接元素
xpath-parser -e "//a" -h "$HTML" -r '{"text_content":"//text()","href_attr":"///@href"}'
```

这会对每个`<a>`标签执行结果处理器中的配置。

### 输入方式

#### 1. 直接输入HTML
```bash
xpath-parser -e "//title" -h "<html><head><title>测试</title></head></html>"
```

#### 2. 从文件读取
```bash
xpath-parser -e "//title" -f example.html
```

#### 3. 从标准输入读取
```bash
cat example.html | xpath-parser -e "//title"
# 或者
echo "<html>...</html>" | xpath-parser -e "//title"
```

#### 4. Base64编码输入
```bash
xpath-parser -b -e "Ly90aXRsZQ==" -h "PGh0bWw+Li4uPC9odG1sPg=="
```

## 🌐 API文档

### POST /parse

解析HTML内容的主要接口。

#### 请求参数

```json
{
  "html": "必需，要解析的HTML内容",
  "config": "可选，JSON配置字符串",
  "xpath": "可选，XPath表达式",
  "resultHandle": "可选，结果处理器配置"
}
```

#### 响应格式

```json
{
  "success": true,
  "msg": "",
  "data": {
    // 解析结果
  }
}
```

### GET /health

健康检查接口。

#### 响应

```json
{
  "status": "ok",
  "service": "xpath-parser"
}
```

## 🔨 构建说明

### 支持的平台

- Linux (amd64, arm64)
- macOS (amd64, arm64) 
- Windows (amd64, arm64)
- FreeBSD (amd64)
- OpenBSD (amd64)

### 构建脚本

#### Linux/macOS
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

#### Windows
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

### 构建输出

构建完成后，产物位于`build/`目录：

```
build/
├── linux-amd64/
│   ├── xpath-parser
│   └── example.html
├── windows-amd64/
│   ├── xpath-parser.exe
│   └── example.html
└── darwin-amd64/
    ├── xpath-parser
    └── example.html
```

## 💡 示例

### 示例1: 提取网页标题和链接

```bash
# HTML内容
HTML='<html><head><title>示例页面</title></head><body><a href="http://example.com">链接1</a><a href="http://test.com">链接2</a></body></html>'

# 使用配置解析
./xpath-parser -c '{"title":"//title","links":["//a/@href"]}' -h "$HTML"
```

输出：
```json
{
  "success": true,
  "msg": "",
  "data": {
    "title": "示例页面",
    "links": ["http://example.com", "http://test.com"]
  }
}
```

### 示例2: 使用结果处理器

```bash
# 获取所有链接，然后提取每个链接的文本和href属性
./xpath-parser -e "//a" -h "$HTML" -r '{"text_content":"//text()","url_attr":"///@href"}'
```

输出：
```json
{
  "success": true,
  "msg": "",
  "data": [
    {
      "text": "链接1",
      "url": "http://example.com"
    },
    {
      "text": "链接2", 
      "url": "http://test.com"
    }
  ]
}
```

### 示例3: Web API使用

```javascript
// 使用fetch API
fetch('http://localhost:8080/parse', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    html: '<div><h1>标题</h1><p>段落1</p><p>段落2</p></div>',
    config: '{"title":"//h1","paragraphs":["//p"]}'
  })
})
.then(response => response.json())
.then(data => console.log(data));
```

### 示例4: 处理复杂HTML结构

```bash
# 复杂的嵌套结构解析
CONFIG='{
  "header": {
    "title": "//h1",
    "subtitle": "//h2" 
  },
  "content": {
    "paragraphs": ["//p"],
    "images": ["//img/@src"]
  },
  "footer": {
    "links": ["//footer//a/@href"]
  }
}'

./xpath-parser -c "$CONFIG" -f complex.html
```

## 🔧 高级功能

### XML解析模式

对于一些特殊的HTML片段，程序会自动切换到XML解析模式以提高兼容性。这在使用结果处理器时特别有用。

### 错误处理

程序提供了详细的错误信息，包括：
- XPath表达式语法错误
- HTML解析失败
- 配置格式错误
- 文件读取错误

### 性能优化

- 使用了高效的HTML/XML解析库
- 支持流式处理大文件
- 内存使用优化，适合处理大型HTML文档

## ⚠️ 注意事项

1. **XPath语法**: 确保使用正确的XPath 1.0语法
2. **HTML格式**: 程序对格式不完整的HTML有一定的容错能力
3. **内存使用**: 处理大型HTML文件时注意内存消耗
4. **字符编码**: 默认使用UTF-8编码

## 🤝 贡献

欢迎贡献代码！请遵循以下步骤：

1. Fork 这个仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 打开Pull Request

## 📄 许可证

本项目采用MIT许可证 - 查看[LICENSE](LICENSE)文件了解详情。

## 📞 支持

如果遇到问题或有建议，请通过以下方式联系：

- 创建[Issue](https://github.com/your-repo/xpath-parser/issues)
- 发送邮件到: your-email@example.com

## 🔖 版本历史

### v1.0.0
- 初始版本发布
- 支持基本的XPath解析功能
- 提供命令行和Web API接口
- 支持多平台构建