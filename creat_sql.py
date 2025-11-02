import pandas as pd
import json
from llm_client import GPT
from dbms import DBMS
from datetime import datetime
import os
from dotenv import load_dotenv

load_dotenv()
# 初始化 DeepSeek 客户端
deepseek = (GPT(api_key="0oKEUp2yOg9XacZfznriGYFYktDT4ieQWZSd6cUtegFqoOMGmSb13IVhtDpvd_hsOIKP0f6wMSEH37F-Y57zbA",
                model="DeepSeek-V3",
                base_url="https://maas-cn-southwest-2.modelarts-maas.com/v1/infers/271c9332-4aa6-4ff5-95b3-0cf8bd94c394/v1")
            )

data_dictionary_path = "/test1_20251020/ai_ans_json/what_data_dictionary.json"
schema_file_path = "D:/university/research/ids_lab/sql_to_sql/database_coding/test1_20251020/complete_schema.sql"
output_json_path = "/test1_20251020/ai_ans_json/sqlV2.json"

# 收集所有输出内容
output_data = {
    "analysis_timestamp": datetime.now().isoformat(),
    "input_files": {
        "data_dictionary": data_dictionary_path,
        "schema_file": schema_file_path
    },
    "database_info": {},
    "llm_analysis": "",
    "export_info": {}
}

try:
    with open(data_dictionary_path, 'r', encoding='utf-8') as f:
        data_dictionary = json.load(f)

    with open(schema_file_path, 'r', encoding='utf-8') as f:
        schema_content = f.read()

    #get dbms information
    db_manager = DBMS()
    try:
        db_manager.connect()
        db_manager.cursor.execute("""
            SELECT table_name, COUNT(*) as column_count
            FROM information_schema.columns 
            WHERE table_schema = 'ctgov' 
            GROUP BY table_name
            ORDER BY table_name
        """)

        table_info = db_manager.cursor.fetchall()

        row_counts = {}
        for table in table_info[:5]:  # 仅检查前5个表以节省时间
            try:
                db_manager.cursor.execute(f"SELECT COUNT(*) as count FROM ctgov.{table['table_name']} LIMIT 10000")
                count_result = db_manager.cursor.fetchone()
                row_counts[table['table_name']] = count_result['count'] if count_result else 0
            except:
                row_counts[table['table_name']] = "无法获取"

        output_data["database_info"] = {
            "tables": [dict(row) for row in table_info],
            "row_counts": row_counts
        }

    except Exception as db_error:
        output_data["database_info"]["error"] = str(db_error)
        print(f"数据库连接错误: {db_error}")

    finally:
        db_manager.close()

    # 创建提示词
    # 修改 prompt 部分
    prompt = f"""
    As a senior clinical researcher and database expert with extensive experience in clinical trial data analysis, please analyze this ClinicalTrials.gov database and provide comprehensive recommendations for clinical research applications.

    DATABASE STRUCTURE INFORMATION:

    1. DATA DICTIONARY:
    {json.dumps(data_dictionary, indent=2, ensure_ascii=False)}

    2. DATABASE SCHEMA:
    {schema_content[:8000]}

    3. DATABASE METADATA:
    {json.dumps(output_data["database_info"], indent=2, ensure_ascii=False)}

    Based on this information, please provide a detailed analysis with emphasis on medical expertise rather than statistical description. Focus on generating actionable SQL queries for clinical research.

    Key Requirements:
    1. Apply deep medical knowledge when analyzing disease patterns
    2. Consider pathophysiological mechanisms in cohort design
    3. Focus on clinically meaningful endpoints rather than general statistics
    4. Generate SQL queries that support hypothesis-driven research

    Please cover:

    1. Disease-Specific Cohort Identification:
       - How to identify meaningful patient populations based on medical criteria
       - Strategies for selecting appropriate control groups
       - Methods for defining clinically relevant inclusion/exclusion criteria

    2. Treatment Pattern Analysis:
       - How to extract treatment sequences and combinations
       - Approaches for comparing treatment effectiveness
       - Methods for identifying real-world treatment pathways

    3. Clinical Outcome Assessment:
       - Ways to define and measure clinically significant endpoints
       - Methods for capturing safety signals
       - Approaches for evaluating treatment benefit-risk profiles

    4. Disease Progression Modeling:
       - How to identify markers of disease progression
       - Methods for tracking treatment response over time
       - Strategies for predicting clinical outcomes

    5. Specialized SQL Query Sets:
       - Provide complete SQL query sets for specific clinical research scenarios
       - Include complex JOIN operations to link relevant clinical data
       - Ensure queries capture medically meaningful variables
       - Add comments explaining clinical rationale behind each query

    Structure your response with clear headings and focus on generating practical, clinically-oriented SQL code examples.
    """

    # 修改 system_message
    response = deepseek.get_LLM_response(
        prompt,
        system_message="You are a distinguished clinical researcher and physician with deep understanding of disease mechanisms and treatment strategies. Your task is to generate clinically meaningful SQL queries that support hypothesis-driven research rather than descriptive statistics. Focus on creating query sets that enable mechanistic understanding and treatment evaluation. Always explain the clinical rationale behind your recommendations."
    )

    output_data["llm_analysis"] = response

    with open(output_json_path, 'w', encoding='utf-8') as json_file:
        json.dump(output_data, json_file, ensure_ascii=False, indent=2)

    output_data["export_info"]["status"] = "success"
    output_data["export_info"]["output_path"] = output_json_path

    print("Clinical Research Analysis Results:")
    print(response)
    print(f"\nAnalysis results exported to: {output_json_path}")

except FileNotFoundError as e:
    error_msg = f"Error: File not found - {str(e)}"
    output_data["file_processing"] = {"status": "error", "error_message": error_msg}
    print(error_msg)

except Exception as e:
    error_msg = f"Error processing files: {str(e)}"
    output_data["file_processing"] = {"status": "error", "error_message": error_msg}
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