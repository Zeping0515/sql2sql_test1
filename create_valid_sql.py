# generate_valid_sql.py
import json
import os
import re
from llm_client import GPT


def extract_table_info_from_schema(schema_content):
    """
    从完整的schema文件中提取表信息
    """
    tables = {}
    # 查找所有CREATE TABLE语句
    table_pattern = r'CREATE TABLE ctgov\.(\w+)\s*\((.*?)\);'
    matches = re.findall(table_pattern, schema_content, re.DOTALL)

    for table_name, columns_def in matches:
        # 提取列名
        columns = []
        lines = columns_def.strip().split('\n')
        for line in lines:
            line = line.strip()
            # 提取列名（第一个单词），排除约束和索引定义
            if line and not line.startswith('--') and not line.startswith(
                    'ALTER') and not 'INDEX' in line and not 'CONSTRAINT' in line:
                # 匹配列定义行
                column_match = re.match(r'^["]?(\w+)["]?\s', line)
                if column_match:
                    column_name = column_match.group(1)
                    if column_name.lower() not in ['id', 'nct_id', 'created_at', 'updated_at']:
                        columns.append(column_name)
        tables[table_name] = columns

    return tables


def validate_sql_against_schema(sql_query, schema_tables):
    """
    验证SQL查询是否符合schema
    """
    validation_result = {
        'is_valid': True,
        'errors': [],
        'warnings': []
    }

    # 检查是否使用了正确的schema前缀
    if 'ctgov.' not in sql_query:
        validation_result['warnings'].append("Missing 'ctgov.' schema prefix")

    # 检查表名是否在schema中存在
    used_tables = re.findall(r'ctgov\.(\w+)', sql_query)
    for table in used_tables:
        if table not in schema_tables:
            validation_result['errors'].append(f"Table '{table}' not found in schema")
            validation_result['is_valid'] = False

    # 检查基本语法
    if 'SELECT' not in sql_query.upper():
        validation_result['errors'].append("Missing SELECT statement")
        validation_result['is_valid'] = False

    return validation_result


def generate_executable_sql_set():
    """
    Generate executable SQL set from sqlV2.json using AI and validate against schema
    """
    # Initialize GPT client
    deepseek = GPT(api_key="0oKEUp2yOg9XacZfznriGYFYktDT4ieQWZSd6cUtegFqoOMGmSb13IVhtDpvd_hsOIKP0f6wMSEH37F-Y57zbA",
                   model="DeepSeek-V3",
                   base_url="https://maas-cn-southwest-2.modelarts-maas.com/v1/infers/271c9332-4aa6-4ff5-95b3-0cf8bd94c394/v1")

    # Load the sqlV2.json file
    with open('ai_ans_json/sqlV2.json', 'r', encoding='utf-8') as f:
        sql_data = json.load(f)

    # Load schema information
    with open('complete_schema.sql', 'r', encoding='utf-8') as f:
        schema_content = f.read()

    # Extract table information from schema
    schema_tables = extract_table_info_from_schema(schema_content)

    # 准备关键表信息用于提示
    key_tables = {
        'studies': schema_tables.get('studies', [])[:10],  # 前10列
        'conditions': schema_tables.get('conditions', [])[:5],
        'interventions': schema_tables.get('interventions', [])[:5],
        'designs': schema_tables.get('designs', [])[:5],
        'outcomes': schema_tables.get('outcomes', [])[:5]
    }

    # Create prompt for AI with schema information
    system_message = """
    You are a medical researcher with deep expertise in clinical trial data analysis.
    Your task is to extract and refine SQL queries from the provided analysis that can be directly executed in a PostgreSQL database.
    Focus on one specific medical research question and provide executable SQL statements.
    IMPORTANT: All queries must follow the provided database schema and use the 'ctgov' schema prefix.
    """

    prompt = f"""
    Based on the following SQL analysis, please generate a set of executable SQL queries for a specific medical research question:

    Database Schema Information:
    Key tables in ctgov schema with sample columns:
    {json.dumps(key_tables, ensure_ascii=False, indent=2)}

    Important schema rules:
    1. ALL table references MUST use the 'ctgov.' prefix (e.g., ctgov.studies)
    2. Use proper JOIN syntax between related tables
    3. Studies are linked to other tables via nct_id field
    4. Focus on clinically meaningful research questions

    Database Information from analysis:
    {json.dumps(sql_data['database_info'], ensure_ascii=False, indent=2)}

    LLM Analysis Content (key parts):
    {sql_data['llm_analysis'][:4000]}  # Limit length to avoid token limits

    Requirements:
    1. Select ONE specific medical research question from the analysis
    2. Generate 3-5 SQL queries that address different aspects of this research question
    3. ALL table references MUST use the 'ctgov.' prefix
    4. Ensure all queries are executable directly in PostgreSQL
    5. Format the output as a JSON object with the following structure:
    {{
        "research_topic": "Brief description of the medical research topic",
        "research_question": "Specific research question being addressed",
        "medical_rationale": "Why this question is important in clinical research",
        "queries": [
            {{
                "purpose": "Purpose of this query",
                "sql": "Complete executable SQL statement with ctgov. prefix"
            }}
        ]
    }}

    Please provide only the JSON response with no additional text.
    """

    # Call AI to generate SQL set
    print("Generating executable SQL set from AI analysis...")
    try:
        response = deepseek.get_LLM_response(
            prompt=prompt,
            system_message=system_message,
            json_format=False  # Disable JSON format to avoid API errors
        )
    except Exception as e:
        print(f"Error calling AI API: {e}")
        return None

    # Parse and validate results
    try:
        # Try to extract JSON from response
        json_match = re.search(r'\{.*\}', response, re.DOTALL)
        if json_match:
            result_str = json_match.group()
        else:
            result_str = response

        result = json.loads(result_str)

        # Validate each SQL query against schema
        print("Validating generated SQL queries against schema...")
        validated_queries = []
        all_valid = True

        for query_info in result.get('queries', []):
            sql = query_info.get('sql', '')
            validation = validate_sql_against_schema(sql, schema_tables)

            query_info['validation'] = validation
            validated_queries.append(query_info)

            if validation['is_valid']:
                print(f"✓ Query '{query_info.get('purpose', '')}' is valid")
            else:
                print(f"✗ Query '{query_info.get('purpose', '')}' has errors: {validation['errors']}")
                all_valid = False

        result['queries'] = validated_queries
        result['all_queries_valid'] = all_valid

        # Save as JSON
        output_json = "valid_SqlV1.json"
        with open(output_json, 'w', encoding='utf-8') as f:
            json.dump(result, f, ensure_ascii=False, indent=2)
        print(f"Generated SQL set saved to {output_json}")

        # Save as executable SQL file (only valid queries)
        output_sql = "valid_SqlV1.sql"
        with open(output_sql, 'w', encoding='utf-8') as f:
            f.write(f"-- Medical Research Topic: {result['research_topic']}\n")
            f.write(f"-- Research Question: {result['research_question']}\n")
            f.write(f"-- Medical Rationale: {result['medical_rationale']}\n")
            f.write(f"-- All Queries Valid: {all_valid}\n\n")

            for query in result['queries']:
                if query.get('validation', {}).get('is_valid', True):
                    f.write(f"-- {query['purpose']}\n")
                    # 确保SQL语句以分号结尾
                    sql_statement = query['sql'].strip()
                    if not sql_statement.endswith(';'):
                        sql_statement += ';'
                    f.write(f"{sql_statement}\n\n")
        print(f"Executable SQL file saved to {output_sql}")

        return result

    except Exception as e:
        print(f"Error parsing AI response: {e}")
        print("Raw AI response:")
        print(response)
        return None


if __name__ == "__main__":
    # 生成SQL查询集
    result = generate_executable_sql_set()

    if result:
        if result.get('all_queries_valid', False):
            print("\n✅ All generated SQL queries are valid according to the schema!")
        else:
            print("\n⚠️  Some queries may need manual review - check validation results in the JSON file")
    else:
        print("\n❌ Failed to generate valid SQL set")
