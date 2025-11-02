import csv

csv_file_path = "D:/university/research/ids_lab/sql_to_sql/acct/data_dictionary_converted.csv"

try:
    # 打开CSV文件
    with open(csv_file_path, 'r', encoding='utf-8') as file:
        # 创建CSV读取器
        csv_reader = csv.reader(file)
        # 读取前5行
        for i, row in enumerate(csv_reader):
            if i < 5:  # 只显示前5行
                print(f"第{i+1}行：", row)
            else:
                break  # 超过5行就停止
except FileNotFoundError:
    print(f"错误：找不到文件，请检查路径是否正确：{csv_file_path}")
except Exception as e:
    print(f"发生错误：{e}")