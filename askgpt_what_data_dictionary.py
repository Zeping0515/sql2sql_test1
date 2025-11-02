import pandas as pd
import json
from llm_client import GPT

# 初始化 DeepSeek 客户端
deepseek = (GPT(api_key="0oKEUp2yOg9XacZfznriGYFYktDT4ieQWZSd6cUtegFqoOMGmSb13IVhtDpvd_hsOIKP0f6wMSEH37F-Y57zbA",
                model="DeepSeek-V3",
                base_url="https://maas-cn-southwest-2.modelarts-maas.com/v1/infers/271c9332-4aa6-4ff5-95b3-0cf8bd94c394/v1")
            )

csv_file_path = "D:/university/research/ids_lab/sql_to_sql/acct/data_dictionary_converted.csv"
output_json_path = "/test1_20251020/what_data_dictionary.json"

try:
    df = pd.read_csv(csv_file_path)

    # extract file information
    file_content_summary = f"""
    CSV File Analysis:
    - Total Rows: {len(df)}
    - Total Columns: {len(df.columns)}
    - Column Names: {list(df.columns)}
    - Data Sample (first 10 rows):
    {df.head(10).to_string()}
    """
    # create prompt for llm analysis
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

    response = deepseek.get_LLM_response(
        prompt,
        system_message="You are a senior data analyst and database expert. Provide accurate, detailed, and reliable analysis of data dictionaries. Focus on technical accuracy and practical insights."
    )

    print("LLM Analysis Results:")
    print(response)

    # 将结果导出为JSON文件
    result_data = {
        "input_file": csv_file_path,
        "analysis_timestamp": pd.Timestamp.now().isoformat(),
        "file_info": {
            "total_rows": len(df),
            "total_columns": len(df.columns),
            "column_names": list(df.columns)
        },
        "llm_analysis": response
    }

    # 在保存到 JSON 前处理文本
    response_formatted = response.replace('\n', '\n')  # 确保换行符正确

    with open(output_json_path, 'w', encoding='utf-8') as json_file:
        json.dump(result_data, json_file, ensure_ascii=False, indent=2)

    print(f"分析结果已导出到: {output_json_path}")

except FileNotFoundError:
    print(f"Error: File not found at {csv_file_path}")
except pd.errors.EmptyDataError:
    print("Error: CSV file is empty")
except Exception as e:
    print(f"Error processing file: {str(e)}")
