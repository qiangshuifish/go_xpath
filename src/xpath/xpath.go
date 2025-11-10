package main

import (
	"bufio"
	"bytes"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"os"
	"strings"

	"github.com/spf13/pflag"
)

func main() {
	var xpath = pflag.StringP("exp", "e", "", "使用表达式解析")
	var config = pflag.StringP("config", "c", "", "使用配置解析")
	var html = pflag.StringP("html", "h", "", "需要解析的html内容")
	var htmlFile = pflag.StringP("file", "f", "", "从文件读取html内容")
	var enableBase64 = pflag.BoolP("enableBase64", "b", false, "是否开启对入参开启base64编码")
	var resultHandle = pflag.StringP("resultHandle", "r", "", "结果处理器")
	var serverMode = pflag.BoolP("server", "s", false, "启动Web服务器模式")
	var port = pflag.StringP("port", "p", ":8080", "Web服务器端口")

	pflag.Parse()

	// Web服务器模式
	if *serverMode {
		server := NewWebServer(*port)
		log.Printf("启动Web服务器在端口 %s", *port)
		if err := server.Start(); err != nil {
			log.Fatalf("启动Web服务器失败: %v", err)
		}
		return
	}

	// 处理Base64编码
	if *enableBase64 {
		decodeXpath, _ := base64.StdEncoding.DecodeString(*xpath)
		decodeHtml, _ := base64.StdEncoding.DecodeString(*html)
		decodeConfig, _ := base64.StdEncoding.DecodeString(*config)
		decodeHandel, _ := base64.StdEncoding.DecodeString(*resultHandle)
		*xpath = string(decodeXpath)
		*html = string(decodeHtml)
		*config = string(decodeConfig)
		*resultHandle = string(decodeHandel)
	}

	// 从文件读取HTML内容
	if *htmlFile != "" {
		content, err := readFileContent(*htmlFile)
		if err != nil {
			printlnErr(err, "读取HTML文件失败")
			return
		}
		*html = content
	}

	// 如果HTML为空且没有指定文件，尝试从标准输入读取
	if *html == "" && *htmlFile == "" {
		content, err := readFromStdin()
		if err != nil {
			printlnErr(err, "从标准输入读取失败")
			return
		}
		if content != "" {
			*html = content
		}
	}

	exe(*config, *xpath, *html, *resultHandle)
}

func exe(config string, xpath string, html string, resultHandle string) {
	parser := NewXPathParser()

	if config == "" && xpath == "" {
		printlnErr(fmt.Errorf("config or xpath must have one value"), "config or xpath must have one value")
		return
	}

	if config == "" {
		// 使用单个XPath解析
		elms, err := parser.ParseWithXPath(xpath, html)
		if err != nil {
			printlnErr(err, err.Error())
			return
		}

		// 如果需要处理结果参数
		if resultHandle != "" && len(elms) > 0 {
			result, err := parser.ParseWithResultHandle(elms, resultHandle)
			if err != nil {
				printlnErr(err, err.Error())
				return
			}
			printlnResult(result)
		} else {
			printlnResult(elms)
		}
		return
	}

	// 使用配置解析
	resultData, err := parser.ParseWithConfig(config, html)
	if err != nil {
		printlnErr(err, err.Error())
		return
	}
	printlnResult(resultData)
}

// readFileContent 从文件读取内容
func readFileContent(filename string) (string, error) {
	file, err := os.Open(filename)
	if err != nil {
		return "", fmt.Errorf("打开文件失败: %v", err)
	}
	defer file.Close()

	content, err := io.ReadAll(file)
	if err != nil {
		return "", fmt.Errorf("读取文件失败: %v", err)
	}

	return string(content), nil
}

// readFromStdin 从标准输入读取内容
func readFromStdin() (string, error) {
	var buffer bytes.Buffer
	scanner := bufio.NewScanner(os.Stdin)

	for scanner.Scan() {
		line := scanner.Text()
		if line == "" {
			break
		}
		buffer.WriteString(line)
		buffer.WriteString("\n")
	}

	if err := scanner.Err(); err != nil {
		return "", fmt.Errorf("读取标准输入失败: %v", err)
	}

	return buffer.String(), nil
}

func printlnErr(err error, msg string) {
	bytes, _ := json.Marshal(Result{false, msg, err})
	fmt.Println(string(bytes))
}

func printlnResult(marshal interface{}) {
	bytes, _ := json.Marshal(Result{true, "", marshal})
	result := string(bytes)
	result = strings.Replace(result, "\\u003c", "<", -1)
	result = strings.Replace(result, "\\u003e", ">", -1)
	result = strings.Replace(result, "\\u0026", "&", -1)
	fmt.Println(result)
}
