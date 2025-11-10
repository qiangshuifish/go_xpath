# XPath Parser 使用示例

这个文档包含了 XPath Parser 的常用示例，帮助你快速上手使用。

## 基本用法示例

### 1. 提取HTML标题

```bash
# 直接输入HTML
./xpath-parser -e "//title" -h "<html><head><title>我的网页标题</title></head></html>"

# 输出：
# {"success":true,"msg":"","data":["<title>我的网页标题</title>"]}
```

### 2. 提取文本内容

```bash
# 使用 text() 函数提取纯文本
./xpath-parser -e "//title/text()" -h "<html><head><title>我的网页标题</title></head></html>"

# 输出：
# {"success":true,"msg":"","data":["我的网页标题"]}
```

### 3. 从文件读取HTML

```bash
# 从文件读取并解析
./xpath-parser -e "//h1" -f example.html
```

### 4. 提取链接URL

```bash
# 提取所有链接的href属性
./xpath-parser -e "//a/@href" -h '<div><a href="http://example.com">链接1</a><a href="http://test.com">链接2</a></div>'

# 输出：
# {"success":true,"msg":"","data":["http://example.com","http://test.com"]}
```

## 配置化解析示例

### 5. 多字段解析

```bash
# 使用JSON配置同时提取多个字段
CONFIG='{"title":"//title/text()","links":["//a/@href"],"content":"//p/text()"}'
HTML='<html><head><title>标题</title></head><body><p>段落内容</p><a href="http://example.com">链接</a></body></html>'

./xpath-parser -c "$CONFIG" -h "$HTML"

# 输出：
# {
#   "success": true,
#   "msg": "",
#   "data": {
#     "title": "标题",
#     "links": ["http://example.com"],
#     "content": "段落内容"
#   }
# }
```

### 6. 嵌套数据结构

```bash
# 创建嵌套的数据结构
CONFIG='{
  "header": {
    "title": "//h1/text()",
    "subtitle": "//h2/text()"
  },
  "content": {
    "paragraphs": ["//p/text()"],
    "images": ["//img/@src"]
  }
}'

HTML='<div><h1>主标题</h1><h2>副标题</h2><p>段落1</p><p>段落2</p><img src="image1.jpg"><img src="image2.jpg"></div>'

./xpath-parser -c "$CONFIG" -h "$HTML"
```

## 数据类型示例

### 7. 不同的数据提取方式

```bash
# HTML内容
HTML='<div><title id="main">网页标题</title><p class="content">段落内容</p></div>'

# 提取HTML代码
./xpath-parser -c '{"title_html":"//title"}' -h "$HTML"
# 结果：{"title_html":"<title id=\"main\">网页标题</title>"}

# 提取文本内容
./xpath-parser -c '{"title_content":"//title/text()"}' -h "$HTML"
# 结果：{"title_content":"网页标题"}

# 提取属性值
./xpath-parser -c '{"title_id":"//title/@id"}' -h "$HTML"
# 结果：{"title_id":"main"}

# 提取CSS类名
./xpath-parser -c '{"p_class":"//p/@class"}' -h "$HTML"
# 结果：{"p_class":"content"}
```

## 结果处理器示例

### 8. 二次解析HTML片段

```bash
# 第一步：获取所有的产品卡片
HTML='<div>
  <div class="product">
    <h3>产品1</h3>
    <p class="price">$19.99</p>
    <a href="/product1">查看详情</a>
  </div>
  <div class="product">
    <h3>产品2</h3>
    <p class="price">$29.99</p>
    <a href="/product2">查看详情</a>
  </div>
</div>'

# 使用结果处理器提取每个产品的详细信息
RESULT_HANDLER='{"name":"//h3/text()","price":"//p[@class=\"price\"]/text()","link":"//a/@href"}'

./xpath-parser -e "//div[@class='product']" -h "$HTML" -r "$RESULT_HANDLER"

# 输出：
# {
#   "success": true,
#   "msg": "",
#   "data": [
#     {
#       "name": "产品1",
#       "price": "$19.99",
#       "link": "/product1"
#     },
#     {
#       "name": "产品2", 
#       "price": "$29.99",
#       "link": "/product2"
#     }
#   ]
# }
```

## Web服务器模式示例

### 9. 启动Web服务器

```bash
# 启动服务器（默认端口8080）
./xpath-parser -s

# 启动服务器（自定义端口）
./xpath-parser -s -p :9000
```

### 10. 使用Web API

```bash
# 使用curl发送请求
curl -X POST http://localhost:8080/parse \
  -H "Content-Type: application/json" \
  -d '{
    "html": "<html><head><title>API测试</title></head><body><p>内容</p></body></html>",
    "config": "{\"title\":\"//title/text()\",\"content\":\"//p/text()\"}"
  }'

# 输出：
# {
#   "success": true,
#   "msg": "",
#   "data": {
#     "title": "API测试",
#     "content": "内容"
#   }
# }
```

### 11. JavaScript中使用Web API

```javascript
// 使用fetch发送请求
fetch('http://localhost:8080/parse', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    html: '<div><h1>标题</h1><ul><li>项目1</li><li>项目2</li></ul></div>',
    config: '{"title":"//h1/text()","items":["//li/text()"]}'
  })
})
.then(response => response.json())
.then(data => {
  console.log('解析结果:', data);
  // 结果：
  // {
  //   "success": true,
  //   "msg": "",
  //   "data": {
  //     "title": "标题",
  //     "items": ["项目1", "项目2"]
  //   }
  // }
});
```

## 高级用法示例

### 12. Base64编码输入

```bash
# 对XPath和HTML进行Base64编码
XPATH_B64=$(echo "//title/text()" | base64)
HTML_B64=$(echo "<html><head><title>编码测试</title></head></html>" | base64)

./xpath-parser -b -e "$XPATH_B64" -h "$HTML_B64"
```

### 13. 复杂的XPath表达式

```bash
HTML='<table>
  <tr><td class="name">张三</td><td class="age">25</td></tr>
  <tr><td class="name">李四</td><td class="age">30</td></tr>
  <tr><td class="name">王五</td><td class="age">28</td></tr>
</table>'

# 使用复杂的XPath表达式
CONFIG='{
  "names": ["//td[@class=\"name\"]/text()"],
  "ages": ["//td[@class=\"age\"]/text()"],
  "adults": ["//tr[td[@class=\"age\" and number(text()) >= 28]]/td[@class=\"name\"]/text()"]
}'

./xpath-parser -c "$CONFIG" -h "$HTML"
```

### 14. 处理命名空间的XML

```bash
XML='<?xml version="1.0"?>
<root xmlns:book="http://example.com/book">
  <book:catalog>
    <book:item id="1">
      <book:title>书籍1</book:title>
      <book:author>作者1</book:author>
    </book:item>
    <book:item id="2">
      <book:title>书籍2</book:title>
      <book:author>作者2</book:author>
    </book:item>
  </book:catalog>
</root>'

# 处理带命名空间的XML（注意：可能需要特殊处理）
CONFIG='{
  "titles": ["//*[local-name()=\"title\"]/text()"],
  "authors": ["//*[local-name()=\"author\"]/text()"]
}'

./xpath-parser -c "$CONFIG" -h "$XML"
```

### 15. 错误处理示例

```bash
# 故意使用错误的XPath表达式
./xpath-parser -e "//title[" -h "<html><title>测试</title></html>"

# 输出错误信息：
# {"success":false,"msg":"解析 name: //title[ 失败: expression must evaluate to a node-set","data":null}

# 使用空的HTML
./xpath-parser -e "//title" -h ""

# 输出：
# {"success":true,"msg":"","data":[]}
```

## 性能测试示例

### 16. 处理大型HTML文件

```bash
# 生成大型测试文件
cat > large_test.html << 'EOF'
<html>
<head><title>大型测试文件</title></head>
<body>
EOF

# 生成1000个段落
for i in {1..1000}; do
  echo "<p id=\"p$i\">这是第$i个段落</p>" >> large_test.html
done

echo "</body></html>" >> large_test.html

# 测试解析性能
time ./xpath-parser -e "//p" -f large_test.html > /dev/null

# 清理测试文件
rm large_test.html
```

## 管道和流处理示例

### 17. 与其他命令结合使用

```bash
# 从curl获取网页并解析
curl -s "https://httpbin.org/html" | ./xpath-parser -e "//h1/text()"

# 处理多个文件
find . -name "*.html" -exec ./xpath-parser -e "//title/text()" -f {} \;

# 结合jq进行JSON处理
./xpath-parser -c '{"title":"//title/text()","links":["//a/@href"]}' -f example.html | jq '.data.title'
```

这些示例涵盖了XPath Parser的主要功能和使用场景。你可以根据具体需求调整和组合这些示例。