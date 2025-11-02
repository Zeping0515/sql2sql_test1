#与 PostgreSQL 数据库进行交互，提供数据库连接、SQL 执行、查询计划分析等功能

import psycopg2
import concurrent.futures
import os
import json
import time
import subprocess
import tempfile
import signal
from pathlib import Path
import sys
sys.path.append('../')
sys.path.append('../../')
sys.path.append('./')
from dotenv import load_dotenv
from typing import List, Dict,Any, Optional,Tuple
from psycopg2.extras import RealDictCursor
from typing import List, Dict, Any

PROJECT_ROOT = Path(os.getenv("PROJECT_ROOT", Path(__file__).resolve().parents[2]))
LOAD_PATH = PROJECT_ROOT / "config_file" / ".env"
load_dotenv(dotenv_path= LOAD_PATH)


class DBMS:
    def __init__(self,json_file_path = None):
        
        self.db_name = os.getenv("DB_NAME")
        self.db_user= os.getenv("DB_USER")
        self.db_password= os.getenv("DB_PASSWORD")
        self.db_host= os.getenv("DB_HOST")
        self.db_port= os.getenv("DB_PORT")
        self.json_file_path = json_file_path
        self.pool = None
        self.connection = None
        self.cursor = None

    #建立数据库连接的方法
    def connect(self):
        try:
            self.connection = psycopg2.connect(
                dbname=self.db_name,
                user=self.db_user,
                password=self.db_password,
                host=self.db_host,
                port=self.db_port
            )
            self.cursor = self.connection.cursor(cursor_factory=RealDictCursor)
        except Exception as e:
            print(f"Failed to connect the database system!: {e}")
            raise

    #关闭数据库连接和游标
    def close(self):
        if self.cursor:
            self.cursor.close()
        if self.connection:
            self.connection.close()

    #获取纯查询计划信息
    def get_pure_plan(self, sql :str):
        self.connect()
        try:
            self.cursor.execute(f"EXPLAIN {sql}")
            result = self.cursor.fetchall()
            
            self.close()
            return result
        except Exception as e:
            
            self.close()
            return str(e)

    #执行explain查询分析
    def execute_explain(self, sql: str) -> Tuple[bool, Any]:
        """
        Executes an EXPLAIN statement and returns a tuple indicating success and the result or error.

        :param sql: SQL query to explain.
        :return: Tuple (success: bool, data: explain result or error message)
        """
        self.connect()
        try:
            self.cursor.execute(f"EXPLAIN (FORMAT JSON) {sql}")
            result = self.cursor.fetchone()
            explain_result = result['QUERY PLAN'] if result else None

            # Check if explain_result is a string or list and parse accordingly
            if isinstance(explain_result, str):
                self.close()
                return True, json.loads(explain_result)
            elif isinstance(explain_result, list):
                self.close()
                return True, explain_result  # Return list directly
            else:
                self.close()
                return False, "Unexpected EXPLAIN result format."
        except Exception as e:
            error_message = str(e)
            print(f"Error executing EXPLAIN: {error_message}")
            self.close()
            return False, error_message

    #执行DDL语句
    def execute_ddl(self, sql: str) -> Tuple[bool, Any]:
        """Execute DDL statements (CREATE/ALTER/DROP VIEW)"""
        try:
            self.connect()
            self.cursor.execute(sql)
            self.connection.commit()  # DDL requires explicit commit
            return True, None
        except Exception as e:
            self.connection.rollback()
            return False, str(e)
        finally:
            self.close()

    #执行视图查询
    def execute_view_queries(self, queries: List[str]) -> Dict:
        results = {}
        try:
            self.connect()
            # Automatically clean up residual views
            self.connection.set_session(autocommit=False)  # Enable transaction
            for i, query in enumerate(queries):
                clean_query = query.strip().lower()
                # Automatically add IF EXISTS check
                if clean_query.startswith("create view"):
                    view_name = clean_query.split()[2]
                    self.cursor.execute(f"DROP VIEW IF EXISTS {view_name} CASCADE")
                
                self.cursor.execute(query)
                
                if "create view" in clean_query:
                    results[f'view_{i}'] = 'created'
                else:
                    self.cursor.execute(f"EXPLAIN (FORMAT JSON) {query}")
                    results[f'query_{i}'] = self.cursor.fetchall()
            
            self.connection.commit()
            return {'success': True, 'data': results}
        except Exception as e:
            self.connection.rollback()
            return {'success': False, 'error': str(e)}
        finally:
            self.close()

    #从json文件中读取sql查询语句
    def read_sql_from_json(self, json_file_path):
        try:
            with open(json_file_path, 'r', encoding='utf-8') as file:
                data = json.load(file)
            return [item['query'] for item in data]
        except Exception as e:
            print(f"Error reading JSON file: {e}")
            return []

    #执行单条sql语句
    def execute_statement(self, sql: str):
        """Execute a single SQL statement (non-EXPLAIN)"""
        self.connect()
        try:
            self.cursor.execute(sql)
            self.connection.commit()
            self.close()
        except Exception as e:
            self.close()
            print(f"Error executing statement: {e}")
            raise