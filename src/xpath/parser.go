package main

import (
	"encoding/json"
	"errors"
	"reflect"
	"strings"

	"github.com/antchfx/htmlquery"
	"github.com/antchfx/xmlquery"
	"golang.org/x/net/html"
)

const (
	XpathResultHtmlType    = "html"
	XpathResultContentType = "content"
	XpathResultAttrType    = "attr"
)

// Result 统一返回结构
type Result struct {
	Success bool        `json:"success"`
	Msg     string      `json:"msg"`
	Data    interface{} `json:"data"`
}

// XPathParser 核心解析器结构
type XPathParser struct{}

// NewXPathParser 创建新的解析器实例
func NewXPathParser() *XPathParser {
	return &XPathParser{}
}

// ParseWithConfig 使用配置解析HTML
func (p *XPathParser) ParseWithConfig(config string, html string) (map[string]interface{}, error) {
	configJson := make(map[string]interface{}, 4)
	err := json.Unmarshal([]byte(config), &configJson)
	if err != nil {
		return nil, errors.New("解析配置失败: " + err.Error())
	}
	if len(configJson) <= 0 {
		return nil, errors.New("配置为空")
	}

	resultData := make(map[string]interface{}, len(configJson))
	err = p.xpathParser(configJson, html, resultData, false)
	if err != nil {
		return nil, err
	}
	return resultData, nil
}

// ParseWithXPath 使用单个XPath表达式解析HTML
func (p *XPathParser) ParseWithXPath(xpath string, html string) ([]string, error) {
	resultData := make(map[string]interface{}, 1)
	err := p.parser("name", html, xpath, resultData, true, false)
	if err != nil {
		return nil, err
	}
	elms := resultData["name"].([]string)
	return elms, nil
}

// ParseWithResultHandle 使用结果处理器解析
func (p *XPathParser) ParseWithResultHandle(elms []string, resultHandle string) ([]map[string]interface{}, error) {
	configJson := make(map[string]interface{}, 4)
	err := json.Unmarshal([]byte(resultHandle), &configJson)
	if err != nil {
		return nil, errors.New("解析结果处理器失败: " + err.Error())
	}

	resultData := make([]map[string]interface{}, len(elms))
	for index := range elms {
		parserData := make(map[string]interface{}, len(configJson))
		// 在结果处理时使用 XML 模式以提高兼容性
		err := p.xpathParser(configJson, elms[index], parserData, true)
		if err != nil {
			return nil, err
		}
		resultData[index] = parserData
	}

	return resultData, nil
}

// xpathParser 内部解析方法
func (p *XPathParser) xpathParser(config map[string]interface{}, html string, resultData map[string]interface{}, useXml bool) error {
	for key, value := range config {
		switch data := value.(type) {
		case string:
			if value == "" {
				continue
			}
			err := p.parser(key, html, data, resultData, false, useXml)
			if err != nil {
				return err
			}
		case []interface{}:
			stringArr, err := toStringArr(value)
			if err != nil {
				return errors.New("解析 " + key + " 失败: " + err.Error())
			}
			err = p.parser(key, html, stringArr[0], resultData, true, useXml)
			if err != nil {
				return err
			}
		case interface{}:
			var subConfig = data.(map[string]interface{})
			subResultData := make(map[string]interface{}, 4)
			err := p.xpathParser(subConfig, html, subResultData, useXml)
			if err != nil {
				return err
			}
			resultData[key] = subResultData
		}
	}
	return nil
}

// parser 核心解析方法
func (p *XPathParser) parser(key string, html string, xpath string, resultData map[string]interface{}, arrMode bool, useXml bool) error {
	var name string
	var nameType = XpathResultHtmlType
	if strings.Contains(key, "_") {
		split := strings.Split(key, "_")
		name = split[0]
		if len(split) <= 1 || split[1] == "" {
			nameType = XpathResultHtmlType
		}
		nameType = getXpathResultType(split[1])
	} else {
		name = key
	}

	if useXml {
		return p.xmlQuery(key, html, xpath, resultData, arrMode, nameType, name)
	} else {
		return p.htmlQuery(key, html, xpath, resultData, arrMode, nameType, name)
	}
}

// htmlQuery HTML解析查询
func (p *XPathParser) htmlQuery(key string, html string, xpath string, resultData map[string]interface{}, arrMode bool, nameType string, name string) error {
	doc, err := htmlquery.Parse(strings.NewReader(html))
	if err != nil {
		return errors.New("解析HTML失败: " + err.Error())
	}

	if arrMode {
		elements, err := htmlquery.QueryAll(doc, xpath)
		if err != nil {
			return errors.New("解析 " + key + ": " + xpath + " 失败: " + err.Error())
		}
		arr := make([]string, len(elements))
		for index, element := range elements {
			arr[index] = p.getHtmlResultData(nameType, name, element)
		}
		resultData[name] = arr
	} else {
		element, err := htmlquery.Query(doc, xpath)
		if err != nil {
			return errors.New("解析 " + key + ": " + xpath + " 失败: " + err.Error())
		}
		if element == nil {
			resultData[name] = ""
			return nil
		}
		resultData[name] = p.getHtmlResultData(nameType, name, element)
	}
	return nil
}

// xmlQuery XML解析查询
func (p *XPathParser) xmlQuery(key string, html string, xpath string, resultData map[string]interface{}, arrMode bool, nameType string, name string) error {
	doc, err := xmlquery.Parse(strings.NewReader(html))
	if err != nil {
		return errors.New("解析XML失败: " + err.Error())
	}

	if arrMode {
		elements, err := xmlquery.QueryAll(doc, xpath)
		if err != nil {
			return errors.New("解析 " + key + ": " + xpath + " 失败: " + err.Error())
		}
		arr := make([]string, len(elements))
		for index, element := range elements {
			arr[index] = p.getXmlResultData(nameType, name, element)
		}
		resultData[name] = arr
	} else {
		element, err := xmlquery.Query(doc, xpath)
		if err != nil {
			return errors.New("解析 " + key + ": " + xpath + " 失败: " + err.Error())
		}
		if element == nil {
			resultData[name] = ""
			return nil
		}
		resultData[name] = p.getXmlResultData(nameType, name, element)
	}
	return nil
}

// getHtmlResultData 获取HTML结果数据
func (p *XPathParser) getHtmlResultData(nameType string, name string, element *html.Node) string {
	var data = ""
	defer func() {
		recover()
	}()
	if nameType == XpathResultHtmlType {
		data = htmlquery.OutputHTML(element, true)
	}
	if nameType == XpathResultContentType {
		data = strings.TrimSpace(htmlquery.InnerText(element))
	}
	if nameType == XpathResultAttrType {
		data = strings.TrimSpace(htmlquery.SelectAttr(element, name))
	}
	return data
}

// getXmlResultData 获取XML结果数据
func (p *XPathParser) getXmlResultData(nameType string, name string, element *xmlquery.Node) string {
	var data = ""
	defer func() {
		recover()
	}()
	if nameType == XpathResultHtmlType {
		data = element.OutputXML(true)
	}
	if nameType == XpathResultContentType {
		data = strings.TrimSpace(element.InnerText())
	}
	if nameType == XpathResultAttrType {
		data = strings.TrimSpace(element.SelectAttr(name))
	}
	return data
}

// getXpathResultType 获取结果类型
func getXpathResultType(split string) string {
	switch split {
	case XpathResultHtmlType:
		return XpathResultHtmlType
	case XpathResultContentType:
		return XpathResultContentType
	case XpathResultAttrType:
		return XpathResultAttrType
	}
	return XpathResultHtmlType
}

// toStringArr 转换为字符串数组
func toStringArr(actual interface{}) ([]string, error) {
	var res []string
	value := reflect.ValueOf(actual)
	if value.Kind() != reflect.Slice && value.Kind() != reflect.Array {
		return nil, errors.New("类型转换错误")
	}
	for i := 0; i < value.Len(); i++ {
		res = append(res, value.Index(i).Interface().(string))
	}
	return res, nil
}
