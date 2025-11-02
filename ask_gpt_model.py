import pandas as pd
import json
from llm_client import GPT
from datetime import datetime

# 初始化 DeepSeek 客户端
deepseek = (GPT(api_key="0oKEUp2yOg9XacZfznriGYFYktDT4ieQWZSd6cUtegFqoOMGmSb13IVhtDpvd_hsOIKP0f6wMSEH37F-Y57zbA",
                model="DeepSeek-V3",
                base_url="https://maas-cn-southwest-2.modelarts-maas.com/v1/infers/271c9332-4aa6-4ff5-95b3-0cf8bd94c394/v1")
            )

csv_file_path = "D:/university/research/ids_lab/sql_to_sql/acct/data_dictionary_converted.csv"
output_json_path = "/test1_20251020/what_data_dictionary.json"

# 收集所有输出内容
output_data = {
    "input_file": csv_file_path,
    "analysis_timestamp": datetime.now().isoformat(),
    "file_processing": {},
    "llm_analysis": "",
    "export_info": {}
}

try:
    df = pd.read_csv(csv_file_path)

    # 提取文件信息
    file_info = {
        "total_rows": len(df),
        "total_columns": len(df.columns),
        "column_names": list(df.columns)
    }
    output_data["file_processing"]["status"] = "success"
    output_data["file_processing"]["file_info"] = file_info

    # 构建文件内容摘要
    file_content_summary = f"""
    CSV File Analysis:
    - Total Rows: {len(df)}
    - Total Columns: {len(df.columns)}
    - Column Names: {list(df.columns)}
    - Data Sample (first 10 rows):
    {df.head(10).to_string()}
    """

    # 创建提示词
    prompt = f"""
    Please analyze this data dictionary CSV file and provide a comprehensive report:

    {file_content_summary}

    Your analysis should include:
    1. Primary purpose and use case of this data dictionary
    2. Detailed description of each column/field
    3. Data types and formats observed
    4. Potential relationships between fields
    5. Recommendations for data usage or further analysis
    """

    # 获取LLM响应
    response = deepseek.get_LLM_response(
        prompt,
        system_message="You are a senior data analyst and database expert. Provide accurate, detailed, and reliable analysis of data dictionaries. Focus on technical accuracy and practical insights."
    )

    output_data["llm_analysis"] = response

    # 导出到JSON文件
    with open(output_json_path, 'w', encoding='utf-8') as json_file:
        json.dump(output_data, json_file, ensure_ascii=False, indent=2)

    output_data["export_info"]["status"] = "success"
    output_data["export_info"]["output_path"] = output_json_path

    # 打印结果
    print("LLM Analysis Results:")
    print(response)
    print(f"\n分析结果已导出到: {output_json_path}")

except FileNotFoundError as e:
    error_msg = f"Error: File not found at {csv_file_path}"
    output_data["file_processing"]["status"] = "error"
    output_data["file_processing"]["error_message"] = error_msg
    print(error_msg)

except pd.errors.EmptyDataError as e:
    error_msg = "Error: CSV file is empty"
    output_data["file_processing"]["status"] = "error"
    output_data["file_processing"]["error_message"] = error_msg
    print(error_msg)

except Exception as e:
    error_msg = f"Error processing file: {str(e)}"
    output_data["file_processing"]["status"] = "error"
    output_data["file_processing"]["error_message"] = error_msg
    print(error_msg)

finally:
    # 确保即使出错也将数据写入JSON
    if "status" not in output_data["export_info"]:
        try:
            with open(output_json_path, 'w', encoding='utf-8') as json_file:
                json.dump(output_data, json_file, ensure_ascii=False, indent=2)
            output_data["export_info"]["status"] = "success"
            output_data["export_info"]["output_path"] = output_json_path
        except Exception as export_error:
            output_data["export_info"]["status"] = "error"
            output_data["export_info"]["error_message"] = str(export_error)
