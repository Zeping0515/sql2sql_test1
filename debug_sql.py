# debug_detailed_conditions.py
from sql_executor import SQLFileExecutor
from dbms import DBMS


def detailed_debug():
    """详细调试查询条件"""
    dbms = DBMS()

    # 更细致的条件测试
    detailed_conditions = [
        # 测试查询1的组合条件
        "SELECT COUNT(*) FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE s.study_type = 'INTERVENTIONAL'",
        "SELECT COUNT(*) FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE EXISTS (SELECT 1 FROM ctgov.conditions c WHERE c.nct_id = s.nct_id AND (c.downcase_name LIKE '%type 2 diabetes%' OR c.downcase_name LIKE '%t2dm%'))",
        "SELECT COUNT(*) FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE o.outcome_type IN ('PRIMARY', 'SECONDARY')",
        "SELECT COUNT(*) FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE (o.title LIKE '%Major Adverse Cardiovascular Event%' OR o.title LIKE '%MACE%' OR o.title LIKE '%mortality%' OR o.title LIKE '%cardiovascular death%')",

        # 测试查询1的所有条件组合
        "SELECT COUNT(*) FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE s.study_type = 'INTERVENTIONAL' AND EXISTS (SELECT 1 FROM ctgov.conditions c WHERE c.nct_id = s.nct_id AND (c.downcase_name LIKE '%type 2 diabetes%' OR c.downcase_name LIKE '%t2dm%'))",
        "SELECT COUNT(*) FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE s.study_type = 'INTERVENTIONAL' AND o.outcome_type IN ('PRIMARY', 'SECONDARY')",
        "SELECT COUNT(*) FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE s.study_type = 'INTERVENTIONAL' AND (o.title LIKE '%Major Adverse Cardiovascular Event%' OR o.title LIKE '%MACE%' OR o.title LIKE '%mortality%' OR o.title LIKE '%cardiovascular death%')",
    ]

    try:
        dbms.connect()
        for i, condition in enumerate(detailed_conditions):
            try:
                dbms.cursor.execute(condition)
                result = dbms.cursor.fetchall()
                print(f"详细条件测试 {i + 1}: {result[0]['count']} 条记录")
            except Exception as e:
                print(f"详细条件测试 {i + 1} 执行失败: {e}")
    except Exception as e:
        print(f"数据库连接失败: {e}")
    finally:
        dbms.close()


def main():
    """主函数 - 执行详细调试"""
    print("开始详细调试查询条件...")
    detailed_debug()

    # 也可以执行原始查询查看结果
    print("\n执行原始SQL文件:")
    executor = SQLFileExecutor()
    result = executor.execute_sql_file("valid_SqlV1.sql")

    # 输出结果统计
    print(f"总查询数: {result['total_queries']}")
    print(f"成功执行: {result['successful_queries']}")
    print(f"执行失败: {result['failed_queries']}")


if __name__ == "__main__":
    main()
