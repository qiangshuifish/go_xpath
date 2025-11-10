# XPath Parser Makefile

# 项目信息
PROJECT_NAME := xpath-parser
VERSION := v1.0.0
SOURCE_DIR := src/xpath
BUILD_DIR := build

# Go相关变量
GOCMD := go
GOBUILD := $(GOCMD) build
GOCLEAN := $(GOCMD) clean
GOTEST := $(GOCMD) test
GOGET := $(GOCMD) get
GOMOD := $(GOCMD) mod

# 构建标志
LDFLAGS := -s -w -X main.Version=$(VERSION)
BUILD_FLAGS := -ldflags "$(LDFLAGS)"

# 目标操作系统和架构
PLATFORMS := \
	linux/amd64 \
	linux/arm64 \
	darwin/amd64 \
	darwin/arm64 \
	windows/amd64 \
	windows/arm64 \
	freebsd/amd64 \
	openbsd/amd64

# 默认目标
.PHONY: all
all: build

# 显示帮助信息
.PHONY: help
help:
	@echo "XPath Parser 构建工具"
	@echo ""
	@echo "可用的命令:"
	@echo "  build       构建当前平台的可执行文件"
	@echo "  build-all   构建所有支持平台的可执行文件"
	@echo "  test        运行测试"
	@echo "  clean       清理构建产物"
	@echo "  install     安装依赖"
	@echo "  run         运行程序"
	@echo "  server      启动Web服务器"
	@echo "  package     创建发布包"
	@echo "  lint        代码检查"
	@echo "  fmt         格式化代码"
	@echo "  help        显示此帮助信息"
	@echo ""
	@echo "示例:"
	@echo "  make build           # 构建当前平台"
	@echo "  make build-all       # 构建所有平台"
	@echo "  make test            # 运行测试"
	@echo "  make clean           # 清理构建目录"

# 检查所需工具
.PHONY: check-deps
check-deps:
	@which go >/dev/null 2>&1 || (echo "错误: 未找到Go语言环境，请先安装Go" && exit 1)
	@echo "✓ Go语言环境检查通过"

# 安装Go依赖
.PHONY: install
install: check-deps
	@echo "正在安装Go依赖..."
	cd $(SOURCE_DIR) && $(GOMOD) tidy && $(GOMOD) download
	@echo "✓ 依赖安装完成"

# 构建当前平台
.PHONY: build
build: check-deps
	@echo "构建当前平台..."
	@mkdir -p $(BUILD_DIR)
	cd $(SOURCE_DIR) && $(GOBUILD) $(BUILD_FLAGS) -o ../../$(BUILD_DIR)/$(PROJECT_NAME) .
	@if [ -f $(SOURCE_DIR)/example.html ]; then cp $(SOURCE_DIR)/example.html $(BUILD_DIR)/; fi
	@echo "✓ 构建完成: $(BUILD_DIR)/$(PROJECT_NAME)"

# 构建所有平台
.PHONY: build-all
build-all: check-deps
	@echo "构建所有支持的平台..."
	@mkdir -p $(BUILD_DIR)
	@$(MAKE) $(patsubst %,build-%,$(PLATFORMS))
	@echo "✓ 所有平台构建完成"

# 构建单个平台的模板
define build-platform-template
.PHONY: build-$(1)
build-$(1):
	@echo "构建 $(1)..."
	@GOOS=$(word 1,$(subst /, ,$(1))) GOARCH=$(word 2,$(subst /, ,$(1))) \
		CGO_ENABLED=0 cd $(SOURCE_DIR) && \
		$(GOBUILD) $(BUILD_FLAGS) -o ../../$(BUILD_DIR)/$(1)/$(PROJECT_NAME)$$(if $$(findstring windows,$(1)),.exe,) .
	@mkdir -p $(BUILD_DIR)/$(1)
	@if [ -f $(SOURCE_DIR)/example.html ]; then cp $(SOURCE_DIR)/example.html $(BUILD_DIR)/$(1)/; fi
	@echo "✓ $(1) 构建完成"
endef

# 为每个平台生成构建规则
$(foreach platform,$(PLATFORMS),$(eval $(call build-platform-template,$(platform))))

# 运行测试
.PHONY: test
test: check-deps
	@echo "运行测试..."
	cd $(SOURCE_DIR) && $(GOTEST) -v ./...
	@echo "✓ 测试完成"

# 运行基准测试
.PHONY: bench
bench: check-deps
	@echo "运行基准测试..."
	cd $(SOURCE_DIR) && $(GOTEST) -bench=. -benchmem ./...

# 清理构建产物
.PHONY: clean
clean:
	@echo "清理构建产物..."
	@rm -rf $(BUILD_DIR)
	@echo "✓ 清理完成"

# 清理Go缓存
.PHONY: clean-all
clean-all: clean
	@echo "清理Go缓存..."
	cd $(SOURCE_DIR) && $(GOCLEAN) -cache
	@echo "✓ 完全清理完成"

# 代码格式化
.PHONY: fmt
fmt: check-deps
	@echo "格式化代码..."
	cd $(SOURCE_DIR) && $(GOCMD) fmt ./...
	@echo "✓ 代码格式化完成"

# 代码检查
.PHONY: lint
lint: check-deps
	@echo "运行代码检查..."
	@which golangci-lint >/dev/null 2>&1 || (echo "提示: 建议安装golangci-lint进行更全面的检查" && exit 0)
	cd $(SOURCE_DIR) && golangci-lint run
	@echo "✓ 代码检查完成"

# 运行程序（开发模式）
.PHONY: run
run: check-deps
	@echo "运行程序..."
	cd $(SOURCE_DIR) && $(GOCMD) run . --help

# 启动Web服务器（开发模式）
.PHONY: server
server: check-deps
	@echo "启动Web服务器..."
	cd $(SOURCE_DIR) && $(GOCMD) run . -s -p :8080

# 创建发布包
.PHONY: package
package: build-all
	@echo "创建发布包..."
	@cd $(BUILD_DIR) && \
	for dir in */; do \
		platform=$$(basename "$$dir"); \
		if echo "$$platform" | grep -q "windows"; then \
			zip -r "$(PROJECT_NAME)-$(VERSION)-$$platform.zip" "$$dir" >/dev/null 2>&1; \
		fi; \
		tar -czf "$(PROJECT_NAME)-$(VERSION)-$$platform.tar.gz" "$$dir" >/dev/null 2>&1; \
	done
	@echo "✓ 发布包创建完成"

# 安装到系统
.PHONY: install-local
install-local: build
	@echo "安装到本地系统..."
	@mkdir -p ~/bin
	@cp $(BUILD_DIR)/$(PROJECT_NAME) ~/bin/
	@echo "✓ 已安装到 ~/bin/$(PROJECT_NAME)"
	@echo "请确保 ~/bin 在你的 PATH 中"

# 显示版本信息
.PHONY: version
version:
	@echo "$(PROJECT_NAME) $(VERSION)"

# 显示构建信息
.PHONY: info
info: check-deps
	@echo "项目信息:"
	@echo "  名称: $(PROJECT_NAME)"
	@echo "  版本: $(VERSION)"
	@echo "  源码目录: $(SOURCE_DIR)"
	@echo "  构建目录: $(BUILD_DIR)"
	@echo ""
	@echo "Go环境信息:"
	@$(GOCMD) version
	@echo ""
	@echo "支持的平台:"
	@echo "$(PLATFORMS)" | tr ' ' '\n' | sed 's/^/  - /'

# 快速测试构建的程序
.PHONY: test-binary
test-binary: build
	@echo "测试构建的程序..."
	@echo '<html><head><title>测试</title></head><body><p>内容</p></body></html>' | \
		./$(BUILD_DIR)/$(PROJECT_NAME) -e "//title/text()" | \
		grep -q "测试" && echo "✓ 程序测试通过" || echo "✗ 程序测试失败"

# Docker相关目标（如果需要）
.PHONY: docker-build
docker-build:
	@echo "构建Docker镜像..."
	@docker build -t $(PROJECT_NAME):$(VERSION) .
	@echo "✓ Docker镜像构建完成"

# 统计代码行数
.PHONY: stats
stats:
	@echo "代码统计:"
	@find $(SOURCE_DIR) -name "*.go" | xargs wc -l | tail -1
	@echo ""
	@echo "文件统计:"
	@find $(SOURCE_DIR) -name "*.go" | wc -l | sed 's/^/  Go文件: /'
	@find . -name "*.md" | wc -l | sed 's/^/  文档文件: /'

# 监视文件变化并自动重新构建（需要fswatch）
.PHONY: watch
watch:
	@which fswatch >/dev/null 2>&1 || (echo "需要安装fswatch: brew install fswatch" && exit 1)
	@echo "监视文件变化..."
	@fswatch -o $(SOURCE_DIR) | while read f; do \
		echo "检测到文件变化，重新构建..."; \
		$(MAKE) build; \
	done