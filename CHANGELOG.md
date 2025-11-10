# 更新日志

这个文档记录了XPath Parser项目的所有重要变更。

格式基于[Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)，
并且本项目遵循[语义化版本](https://semver.org/lang/zh-CN/)。

## [未发布]

### 计划添加
- Docker支持
- 配置文件支持
- 插件系统
- GUI界面

## [1.0.0] - 2024-06-22

### 新增
- 初始版本发布
- 基本XPath表达式解析功能
- JSON配置化解析支持
- 结果处理器功能
- 命令行工具界面
- Web API服务
- 多平台构建支持
- 跨平台构建脚本（build.sh，build.bat）
- Makefile构建工具
- 详细的使用文档和示例

### 功能特性
- **解析模式**: 支持HTML和XML双解析模式
- **输入方式**: 支持文件输入、标准输入、直接输入、Base64编码输入
- **输出格式**: 支持HTML代码、文本内容、属性值等多种输出格式
- **结果处理**: 支持对解析结果进行二次处理和转换
- **Web服务**: 提供RESTful API接口
- **跨平台**: 支持Linux、Windows、macOS、FreeBSD、OpenBSD

### 支持的平台
- Linux (amd64, arm64)
- macOS (amd64, arm64)
- Windows (amd64, arm64)
- FreeBSD (amd64)
- OpenBSD (amd64)

### 依赖库
- github.com/antchfx/htmlquery - HTML解析
- github.com/antchfx/xmlquery - XML解析
- golang.org/x/net/html - HTML节点处理
- github.com/spf13/pflag - 命令行参数解析

### 性能特点
- 高效的HTML/XML解析
- 内存优化
- 支持大型文档处理
- 并发安全设计

### 安全特性
- 输入验证
- 错误处理
- 安全的文件读取
- CORS支持（Web API）

---

## 如何阅读此文档

- `新增` 表示新功能。
- `变更` 表示对现有功能的变更。
- `弃用` 表示即将删除的功能。
- `移除` 表示已在此版本中删除的功能。
- `修复` 表示bug修复。
- `安全` 表示安全相关的修复或改进。