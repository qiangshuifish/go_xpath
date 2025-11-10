package main

import (
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"strings"
)

// WebServer Web服务器结构
type WebServer struct {
	parser *XPathParser
	port   string
}

// NewWebServer 创建新的Web服务器实例
func NewWebServer(port string) *WebServer {
	return &WebServer{
		parser: NewXPathParser(),
		port:   port,
	}
}

// ParseRequest 解析请求结构
type ParseRequest struct {
	HTML         string `json:"html"`
	Config       string `json:"config"`
	XPath        string `json:"xpath"`
	ResultHandle string `json:"resultHandle"`
}

// Start 启动Web服务器
func (ws *WebServer) Start() error {
	http.HandleFunc("/parse", ws.handleParse)
	http.HandleFunc("/health", ws.handleHealth)

	fmt.Printf("Web服务器启动在端口 %s\n", ws.port)
	fmt.Printf("解析接口: http://localhost%s/parse\n", ws.port)
	fmt.Printf("健康检查: http://localhost%s/health\n", ws.port)

	return http.ListenAndServe(ws.port, nil)
}

// handleParse 处理解析请求
func (ws *WebServer) handleParse(w http.ResponseWriter, r *http.Request) {
	// 设置响应头
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS")
	w.Header().Set("Access-Control-Allow-Headers", "Content-Type")

	// 处理 OPTIONS 预检请求
	if r.Method == "OPTIONS" {
		w.WriteHeader(http.StatusOK)
		return
	}

	if r.Method != "POST" {
		ws.writeErrorResponse(w, "只支持POST方法", http.StatusMethodNotAllowed)
		return
	}

	// 读取请求体
	body, err := io.ReadAll(r.Body)
	if err != nil {
		ws.writeErrorResponse(w, "读取请求体失败", http.StatusBadRequest)
		return
	}
	defer r.Body.Close()

	// 解析请求
	var req ParseRequest
	err = json.Unmarshal(body, &req)
	if err != nil {
		ws.writeErrorResponse(w, "解析请求JSON失败", http.StatusBadRequest)
		return
	}

	// 验证必要参数
	if req.HTML == "" {
		ws.writeErrorResponse(w, "HTML内容不能为空", http.StatusBadRequest)
		return
	}

	if req.Config == "" && req.XPath == "" {
		ws.writeErrorResponse(w, "config或xpath必须提供其中一个", http.StatusBadRequest)
		return
	}

	// 执行解析
	result := ws.executeParser(req.Config, req.XPath, req.HTML, req.ResultHandle)

	// 返回结果
	ws.writeResponse(w, result)
}

// handleHealth 健康检查接口
func (ws *WebServer) handleHealth(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	response := map[string]interface{}{
		"status":  "ok",
		"service": "xpath-parser",
	}
	json.NewEncoder(w).Encode(response)
}

// executeParser 执行解析逻辑
func (ws *WebServer) executeParser(config string, xpath string, html string, resultHandle string) Result {
	if config == "" {
		// 使用单个XPath解析
		elms, err := ws.parser.ParseWithXPath(xpath, html)
		if err != nil {
			return Result{false, err.Error(), nil}
		}

		// 如果需要处理结果参数
		if resultHandle != "" && len(elms) > 0 {
			result, err := ws.parser.ParseWithResultHandle(elms, resultHandle)
			if err != nil {
				return Result{false, err.Error(), nil}
			}
			return Result{true, "", result}
		}

		return Result{true, "", elms}
	}

	// 使用配置解析
	resultData, err := ws.parser.ParseWithConfig(config, html)
	if err != nil {
		return Result{false, err.Error(), nil}
	}

	return Result{true, "", resultData}
}

// writeErrorResponse 写入错误响应
func (ws *WebServer) writeErrorResponse(w http.ResponseWriter, message string, statusCode int) {
	w.WriteHeader(statusCode)
	response := Result{false, message, nil}
	ws.writeResponse(w, response)
}

// writeResponse 写入响应
func (ws *WebServer) writeResponse(w http.ResponseWriter, result Result) {
	bytes, err := json.Marshal(result)
	if err != nil {
		log.Printf("序列化响应失败: %v", err)
		w.WriteHeader(http.StatusInternalServerError)
		return
	}

	// 处理HTML转义
	responseStr := string(bytes)
	responseStr = strings.Replace(responseStr, "\\u003c", "<", -1)
	responseStr = strings.Replace(responseStr, "\\u003e", ">", -1)
	responseStr = strings.Replace(responseStr, "\\u0026", "&", -1)

	w.Write([]byte(responseStr))
}
