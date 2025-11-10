#!/bin/bash

# XPath解析器构建脚本
# 支持构建多个操作系统和架构的可执行文件

# 设置项目信息
PROJECT_NAME="xpath-parser"
VERSION="v1.0.0"
BUILD_DIR="build"
SOURCE_DIR="src/xpath"

# 颜色输出函数
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查Go环境
check_go_env() {
    if ! command -v go &> /dev/null; then
        print_error "Go环境未安装，请先安装Go语言环境"
        exit 1
    fi
    
    GO_VERSION=$(go version | awk '{print $3}')
    print_status "检测到Go版本: $GO_VERSION"
}

# 创建构建目录
setup_build_dir() {
    if [ -d "$BUILD_DIR" ]; then
        print_warning "清理旧的构建目录"
        rm -rf "$BUILD_DIR"
    fi
    
    mkdir -p "$BUILD_DIR"
    print_status "创建构建目录: $BUILD_DIR"
}

# 构建单个平台
build_platform() {
    local goos=$1
    local goarch=$2
    local output_name="$PROJECT_NAME"
    
    if [ "$goos" = "windows" ]; then
        output_name="${output_name}.exe"
    fi
    
    local output_path="$BUILD_DIR/${goos}-${goarch}/$output_name"
    local build_info="${goos}/${goarch}"
    
    print_status "正在构建 $build_info..."
    
    # 创建目标目录
    mkdir -p "$BUILD_DIR/${goos}-${goarch}"
    
    # 设置环境变量并构建
    env GOOS=$goos GOARCH=$goarch CGO_ENABLED=0 go build \
        -ldflags "-s -w -X main.Version=$VERSION" \
        -o "$output_path" \
        "./$SOURCE_DIR"
    
    if [ $? -eq 0 ]; then
        # 获取文件大小
        if command -v du &> /dev/null; then
            size=$(du -h "$output_path" | cut -f1)
            print_success "构建完成 $build_info (大小: $size)"
        else
            print_success "构建完成 $build_info"
        fi
        
        # 复制示例文件
        if [ -f "$SOURCE_DIR/example.html" ]; then
            cp "$SOURCE_DIR/example.html" "$BUILD_DIR/${goos}-${goarch}/"
        fi
        
        return 0
    else
        print_error "构建失败 $build_info"
        return 1
    fi
}

# 创建压缩包
create_archive() {
    local platform=$1
    local archive_name="${PROJECT_NAME}-${VERSION}-${platform}"
    
    # 检查平台目录是否存在
    if [ ! -d "$BUILD_DIR/$platform" ]; then
        print_warning "平台目录不存在: $BUILD_DIR/$platform"
        return 1
    fi

    cd "$BUILD_DIR"
    
    if command -v tar &> /dev/null; then
        tar -czf "${archive_name}.tar.gz" "$platform"
        if [ $? -eq 0 ]; then
            print_success "创建压缩包: ${archive_name}.tar.gz"
        else
            print_warning "创建tar压缩包失败"
        fi
    fi
    
    if command -v zip &> /dev/null && ( [ "$platform" = "windows-amd64" ] || [ "$platform" = "windows-arm64" ] ); then
        zip -r "${archive_name}.zip" "$platform" > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            print_success "创建压缩包: ${archive_name}.zip"
        else
            print_warning "创建zip压缩包失败"
        fi
    fi
    
    cd - > /dev/null
}

# 主构建函数
main_build() {
    local build_all=$1
    local failed_builds=0
    local total_builds=0
    
    # 定义支持的平台（兼容 bash 3.x）
    local platforms="linux-amd64:linux:amd64 linux-arm64:linux:arm64 darwin-amd64:darwin:amd64 darwin-arm64:darwin:arm64 windows-amd64:windows:amd64 windows-arm64:windows:arm64 freebsd-amd64:freebsd:amd64 openbsd-amd64:openbsd:amd64"

    if [ "$build_all" = "all" ]; then
        print_status "开始构建所有支持的平台..."
        
        for platform_info in $platforms; do
            # 解析平台信息：platform-key:goos:goarch
            platform_key=$(echo "$platform_info" | cut -d: -f1)
            goos=$(echo "$platform_info" | cut -d: -f2)
            goarch=$(echo "$platform_info" | cut -d: -f3)

            total_builds=$((total_builds + 1))
            
            if build_platform "$goos" "$goarch"; then
                create_archive "$platform_key"
            else
                failed_builds=$((failed_builds + 1))
            fi
        done
    else
        # 构建当前平台
        current_os=$(go env GOOS)
        current_arch=$(go env GOARCH)
        print_status "构建当前平台: ${current_os}/${current_arch}"
        
        total_builds=1
        if build_platform "$current_os" "$current_arch"; then
            create_archive "${current_os}-${current_arch}"
        else
            failed_builds=1
        fi
    fi
    
    # 构建总结
    echo
    print_status "========== 构建总结 =========="
    print_status "总计构建: $total_builds 个平台"
    if [ $failed_builds -eq 0 ]; then
        print_success "全部构建成功!"
    else
        print_warning "成功: $((total_builds - failed_builds)) 个，失败: $failed_builds 个"
    fi
    
    # 显示构建产物
    if [ -d "$BUILD_DIR" ]; then
        echo
        print_status "构建产物位置: $BUILD_DIR/"
        ls -la "$BUILD_DIR"
    fi
}

# 清理构建产物
clean_build() {
    if [ -d "$BUILD_DIR" ]; then
        rm -rf "$BUILD_DIR"
        print_success "清理构建目录完成"
    else
        print_warning "构建目录不存在"
    fi
}

# 显示帮助信息
show_help() {
    echo "XPath解析器构建脚本"
    echo
    echo "用法:"
    echo "  $0 [命令]"
    echo
    echo "命令:"
    echo "  build       构建当前平台的可执行文件"
    echo "  build-all   构建所有支持平台的可执行文件"
    echo "  clean       清理构建产物"
    echo "  help        显示此帮助信息"
    echo
    echo "示例:"
    echo "  $0 build        # 构建当前平台"
    echo "  $0 build-all    # 构建所有平台"
    echo "  $0 clean        # 清理构建目录"
}

# 主函数
main() {
    case "${1:-build}" in
        "build")
            check_go_env
            setup_build_dir
            main_build "current"
            ;;
        "build-all")
            check_go_env
            setup_build_dir
            main_build "all"
            ;;
        "clean")
            clean_build
            ;;
        "help"|"-h"|"--help")
            show_help
            ;;
        *)
            print_error "未知命令: $1"
            show_help
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"