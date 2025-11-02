# execute_valid_sql.py
from sql_executor import SQLFileExecutor


def execute_valid_sql():
    """执行 valid_SqlV1.sql 文件中的SQL语句"""
    # 创建 SQLFileExecutor 实例
    executor = SQLFileExecutor()

    # 执行SQL文件
    result = executor.execute_sql_file("valid_SqlV1.sql")

    # 输出执行结果统计
    print("=" * 50)
    print("SQL执行结果统计:")
    print("=" * 50)
    print(f"总查询数: {result['total_queries']}")
    print(f"成功执行: {result['successful_queries']}")
    print(f"执行失败: {result['failed_queries']}")

    # 详细输出每个查询的结果
    print("\n" + "=" * 50)
    print("详细执行结果:")
    print("=" * 50)

    for detail in result['details']:
        print(f"\n查询 {detail['query_index']}:")
        print(f"  状态: {detail['status']}")
        if detail['status'] == 'success':
            if 'row_count' in detail:
                print(f"  返回行数: {detail['row_count']}")
                if detail['row_count'] > 0:
                    print("  结果预览:")
                    for i, row in enumerate(detail['result_preview']):
                        print(f"    {i + 1}. {dict(row)}")
            elif 'affected_rows' in detail:
                print(f"  影响行数: {detail['affected_rows']}")
        else:
            print(f"  错误信息: {detail['error']}")


if __name__ == "__main__":
    execute_valid_sql()
