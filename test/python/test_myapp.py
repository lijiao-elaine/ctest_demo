import sys
import subprocess
import time
import xml.etree.ElementTree as ET
from xml.dom import minidom

def run_command(command):
    """执行命令并返回输出和退出码"""
    try:
        result = subprocess.run(
            command,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            timeout=10
        )
        return result.stdout, result.returncode
    except subprocess.TimeoutExpired:
        return "Command timed out", -1

def prettify_xml(element):
    """格式化XML输出"""
    rough_string = ET.tostring(element, 'utf-8')
    reparsed = minidom.parseString(rough_string)
    return reparsed.toprettyxml(indent="  ")

def main():
    if len(sys.argv) != 3:
        print("用法: python test_myapp.py <myapp路径> <报告输出路径>")
        sys.exit(1)
    
    myapp_path = sys.argv[1]
    report_path = sys.argv[2]
    
    # 初始化测试报告
    testsuites = ET.Element("testsuites")
    testsuite = ET.SubElement(testsuites, "testsuite", name="MyAppPythonTest")
    total_tests = 0
    total_failures = 0
    
    # 测试用例1: 基本功能测试
    total_tests += 1
    test_name = "BasicFunctionality"
    start_time = time.time()
    output, exit_code = run_command([myapp_path])
    duration = time.time() - start_time
    
    testcase = ET.SubElement(testsuite, "testcase", 
                            name=test_name, 
                            time=f"{duration:.3f}")
    
    if exit_code != 0:
        total_failures += 1
        failure = ET.SubElement(testcase, "failure", message="基本功能测试失败")
        failure.text = f"退出码: {exit_code}\n输出: {output}"
    
    # 测试用例2: 加法运算验证
    total_tests += 1
    test_name = "AdditionOperation"
    start_time = time.time()
    # 假设myapp支持命令行参数计算加法
    output, exit_code = run_command([myapp_path, "add", "5", "3"])
    duration = time.time() - start_time
    
    testcase = ET.SubElement(testsuite, "testcase", 
                            name=test_name, 
                            time=f"{duration:.3f}")
    
    if exit_code != 0 or "5 + 3 = 8" not in output:
        total_failures += 1
        failure = ET.SubElement(testcase, "failure", message="加法运算验证失败")
        failure.text = f"预期包含'5 + 3 = 8'，实际输出: {output}"
    
    # 测试用例3: 帮助命令测试
    total_tests += 1
    test_name = "HelpCommand"
    start_time = time.time()
    output, exit_code = run_command([myapp_path, "--help"])
    duration = time.time() - start_time
    
    testcase = ET.SubElement(testsuite, "testcase", 
                            name=test_name, 
                            time=f"{duration:.3f}")
    
    if exit_code != 0 or "帮助" not in output and "help" not in output.lower():
        total_failures += 1
        failure = ET.SubElement(testcase, "failure", message="帮助命令测试失败")
        failure.text = f"预期包含帮助信息，实际输出: {output}"
    
    # 更新测试套件统计信息
    testsuite.set("tests", str(total_tests))
    testsuite.set("failures", str(total_failures))
    testsuite.set("time", f"{sum(float(t.get('time', 0)) for t in testsuite.findall('testcase')):.3f}")
    
    # 写入报告文件
    with open(report_path, "w", encoding="utf-8") as f:
        f.write(prettify_xml(testsuites))
    
    # 根据测试结果返回退出码
    sys.exit(0 if total_failures == 0 else 1)

if __name__ == "__main__":
    main()