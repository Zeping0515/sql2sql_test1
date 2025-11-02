# dbms_sqlV2.py
# 示例代码展示如何执行SQL语句并保存结果

import pandas as pd
import os
from dbms import DBMS


def main():
    """主函数，执行数据库查询并保存结果"""

    # 添加调试信息
    print("当前工作目录:", os.getcwd())
    print("环境变量 DB_NAME:", os.getenv("DB_NAME"))
    print("环境变量 DB_USER:", os.getenv("DB_USER"))
    print("环境变量 DB_PASSWORD:", "*" * len(os.getenv("DB_PASSWORD", "")) if os.getenv("DB_PASSWORD") else "None")

    # 初始化数据库管理器
    db_manager = DBMS()

    try:
        # 连接到数据库
        db_manager.connect()
        print("数据库连接成功")

        # 执行主要查询 - 黑色素瘤治疗方案分析
        execute_main_query(db_manager)

        # 执行调试查询 - 验证数据存在性
        execute_debug_queries(db_manager)

    except Exception as e:
        print(f"执行查询时出错: {e}")
    finally:
        db_manager.close()
        print("数据库连接已关闭")


def execute_main_query(db_manager):
    """执行主要的治疗方案分析查询"""

    # 执行SQL查询示例（添加模式前缀 ctgov.）
    main_query = """
                 SELECT s.nct_id,
                        s.brief_title,
                        s.phase,
                        STRING_AGG(i.name, ' + ' ORDER BY i.name) AS treatment_combination,
                        d.allocation,
                        d.intervention_model,
                        COUNT(DISTINCT i.name)                    AS num_interventions
                 FROM ctgov.studies s
                          JOIN ctgov.interventions i ON s.nct_id = i.nct_id
                          JOIN ctgov.designs d ON s.nct_id = d.nct_id
                 WHERE EXISTS (SELECT 1 \
                               FROM ctgov.conditions c \
                               WHERE c.nct_id = s.nct_id \
                                 AND (c.name LIKE '%Melanoma%' AND c.name NOT LIKE '%Ocular%'))
                   AND s.study_type = 'Interventional'
                 GROUP BY s.nct_id, s.brief_title, s.phase, d.allocation, d.intervention_model
                 HAVING COUNT(DISTINCT i.name) > 1
                 ORDER BY s.phase, num_interventions DESC LIMIT 10; \
                 """

    # 使用pandas执行查询并保存为CSV
    df = pd.read_sql_query(main_query, db_manager.connection)

    if not df.empty:
        df.to_csv('treatment_pattern_analysis.csv', index=False, encoding='utf-8')
        print(f"查询完成，结果已保存到 treatment_pattern_analysis.csv，共 {len(df)} 行数据")
    else:
        print("查询完成，但没有找到符合条件的数据")


def execute_debug_queries(db_manager):
    """执行调试查询以验证数据存在性"""

    # 调试查询1：检查是否有同时满足黑色素瘤和指定药物的研究
    debug_query1 = """
                   SELECT COUNT(*) as count_with_drugs
                   FROM ctgov.studies s
                            JOIN ctgov.interventions i ON s.nct_id = i.nct_id
                   WHERE EXISTS (SELECT 1 \
                                 FROM ctgov.conditions c \
                                 WHERE c.nct_id = s.nct_id \
                                   AND (c.name LIKE '%Melanoma%' AND c.name NOT LIKE '%Ocular%'))
                     AND (
                       i.name LIKE '%nivolumab%' OR
                       i.name LIKE '%pembrolizumab%' OR
                       i.name LIKE '%atezolizumab%' OR
                       i.name LIKE '%ipilimumab%' OR
                       i.name LIKE '%relatlimab%'
                       )
                     AND s.study_type = 'Interventional' \
                   """

    print("执行调试查询1...")
    df_debug1 = pd.read_sql_query(debug_query1, db_manager.connection)
    print(f"满足条件的研究数量: {df_debug1['count_with_drugs'].iloc[0] if not df_debug1.empty else 0}")

    # 调试查询2：查看具体有哪些药物匹配
    debug_query2 = """
                   SELECT DISTINCT i.name
                   FROM ctgov.studies s
                            JOIN ctgov.interventions i ON s.nct_id = i.nct_id
                   WHERE EXISTS (SELECT 1 \
                                 FROM ctgov.conditions c \
                                 WHERE c.nct_id = s.nct_id \
                                   AND (c.name LIKE '%Melanoma%' AND c.name NOT LIKE '%Ocular%'))
                     AND (
                       i.name LIKE '%nivolumab%' OR
                       i.name LIKE '%pembrolizumab%' OR
                       i.name LIKE '%atezolizumab%' OR
                       i.name LIKE '%ipilimumab%' OR
                       i.name LIKE '%relatlimab%'
                       )
                     AND s.study_type = 'Interventional'
                   ORDER BY i.name LIMIT 20 \
                   """

    print("执行调试查询2...")
    df_debug2 = pd.read_sql_query(debug_query2, db_manager.connection)
    if not df_debug2.empty:
        print("匹配的药物列表:")
        for _, row in df_debug2.iterrows():
            print(f"  - {row['name']}")
    else:
        print("未找到匹配的药物")


if __name__ == "__main__":
    main()
