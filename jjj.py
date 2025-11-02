# jjj.py - 直接运行这个文件
import requests


def main():
    """简单的API文件上传测试"""
    API_KEY = "0oKEUp2yOg9XacZfznriGYFYktDT4ieQWZSd6cUtegFqoOMGmSb13IVhtDpvd_hsOIKP0f6wMSEH37F-Y57zbA"  # 替换为你的API密钥

    # 请确认DeepSeek API的实际端点
    url = "https://api.modelarts-maas.com/v1/chat/completions"

    headers = {
        "Authorization": f"Bearer {API_KEY}",
    }

    # 使用一个已存在的ZIP文件路径
    zip_file_path = "D:/university/research/ids_lab/sql_to_sql/jjjj.zip"  # 替换为实际路径

    try:
        with open(zip_file_path, "rb") as f:
            files = {"file": f}
            data = {
                "model": "deepseek-v3",
                "messages": [{"role": "user", "content": "分析这个文件"}]
            }

            response = requests.post(url, headers=headers, files=files, data=data)
            print("响应状态:", response.status_code)
            print("响应内容:", response.text)

    except FileNotFoundError:
        print(f"文件不存在: {zip_file_path}")
    except Exception as e:
        print(f"错误: {e}")


if __name__ == "__main__":
    main()