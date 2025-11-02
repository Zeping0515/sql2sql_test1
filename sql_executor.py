# sql_executor.py
from dbms import DBMS
import re
from typing import List, Dict, Any


class SQLFileExecutor:
    """
    SQL文件执行器类，用于直接执行.sql文件中的SQL语句
    """

    def __init__(self):
        """初始化DBMS连接实例"""
        self.dbms = DBMS()

    def read_sql_from_file(self, file_path: str) -> List[str]:
        """
        从SQL文件中读取SQL语句

        Args:
            file_path (str): SQL文件路径

        Returns:
            List[str]: SQL语句列表
        """
        with open(file_path, 'r', encoding='utf-8') as file:
            content = file.read()

        # 移除注释并分割SQL语句
        # 移除单行注释
        content = re.sub(r'--.*$', '', content, flags=re.MULTILINE)
        # 移除多行注释
        content = re.sub(r'/\*.*?\*/', '', content, flags=re.DOTALL)

        # 按分号分割SQL语句
        sql_statements = []
        statements = content.split(';')
        for stmt in statements:
            cleaned_stmt = stmt.strip()
            if cleaned_stmt:
                sql_statements.append(cleaned_stmt + ';')

        return sql_statements

    def execute_sql_file(self, file_path: str) -> Dict[str, Any]:
        """
        执行SQL文件中的所有SQL语句

        Args:
            file_path (str): SQL文件路径

        Returns:
            Dict[str, Any]: 执行结果，包含成功和失败的语句信息
        """
        try:
            # 读取SQL语句
            sql_statements = self.read_sql_from_file(file_path)
            print(f"从文件 {file_path} 读取到 {len(sql_statements)} 条SQL语句")

            results = {
                'total_queries': len(sql_statements),
                'successful_queries': 0,
                'failed_queries': 0,
                'details': []
            }

            # 执行每条SQL语句
            for i, sql in enumerate(sql_statements):
                print(f"执行第 {i + 1} 条SQL语句...")
                try:
                    self.dbms.connect()
                    print("  数据库连接成功")
                    self.dbms.cursor.execute(sql)
                    print("  SQL执行成功")

                    # 如果是SELECT语句，获取结果
                    if sql.strip().upper().startswith('SELECT'):
                        query_result = self.dbms.cursor.fetchall()
                        print(f"  查询返回 {len(query_result)} 行数据")
                        result_data = {
                            'query_index': i + 1,
                            'status': 'success',
                            'sql': sql[:100] + '...' if len(sql) > 100 else sql,
                            'row_count': len(query_result),
                            'result_preview': query_result[:5] if query_result else []  # 只显示前5行
                        }
                    else:
                        result_data = {
                            'query_index': i + 1,
                            'status': 'success',
                            'sql': sql[:100] + '...' if len(sql) > 100 else sql,
                            'affected_rows': self.dbms.cursor.rowcount
                        }

                    results['successful_queries'] += 1
                    results['details'].append(result_data)
                    self.dbms.close()

                except Exception as e:
                    print(f"  执行出错: {e}")
                    self.dbms.close()
                    result_data = {
                        'query_index': i + 1,
                        'status': 'failed',
                        'sql': sql[:100] + '...' if len(sql) > 100 else sql,
                        'error': str(e)
                    }
                    results['failed_queries'] += 1
                    results['details'].append(result_data)

            return results

        except Exception as e:
            return {
                'total_queries': 0,
                'successful_queries': 0,
                'failed_queries': 0,
                'error': f"Failed to read or process SQL file: {str(e)}",
                'details': []
            }

    def execute_single_query(self, sql: str) -> Dict[str, Any]:
        """
        执行单条SQL语句

        Args:
            sql (str): SQL语句

        Returns:
            Dict[str, Any]: 执行结果
        """
        try:
            print("正在尝试连接数据库...")
            self.dbms.connect()
            print("数据库连接成功")
            self.dbms.cursor.execute(sql)

            if sql.strip().upper().startswith('SELECT'):
                result = self.dbms.cursor.fetchall()
                return {
                    'status': 'success',
                    'row_count': len(result),
                    'data': result
                }
            else:
                return {
                    'status': 'success',
                    'affected_rows': self.dbms.cursor.rowcount
                }


        except Exception as e:
            print(f"数据库连接失败: {e}")  # 修正：移出return字典外
            return {
                'status': 'failed',
                'error': str(e)
            }
        finally:
            self.dbms.close()


# 使用示例
if __name__ == "__main__":
    # 创建执行器实例
    executor = SQLFileExecutor()

    # 执行SQL文件
    result = executor.execute_sql_file("valid_SqlV1.sql")

    # 输出结果
    print(f"Total queries: {result['total_queries']}")
    print(f"Successful: {result['successful_queries']}")
    print(f"Failed: {result['failed_queries']}")

    # 显示详细信息
    for detail in result['details']:
        print(f"\nQuery {detail['query_index']}: {detail['status']}")
        if detail['status'] == 'success':
            if 'row_count' in detail:
                print(f"  Rows returned: {detail['row_count']}")
            elif 'affected_rows' in detail:
                print(f"  Rows affected: {detail['affected_rows']}")
        else:
            print(f"  Error: {detail['error']}")
