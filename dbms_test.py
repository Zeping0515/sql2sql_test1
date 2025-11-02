import os
from dotenv import load_dotenv
from pathlib import Path

# 明确指定路径并加载
env_path = Path("config_file/.env")
if env_path.exists():
    load_dotenv(dotenv_path=env_path, override=True)
    print("Environment variables loaded successfully")
else:
    print(f".env file not found at: {env_path.absolute()}")

# 然后检查环境变量
print("Environment Variables Check:")
print(f"DB_NAME: {os.getenv('DB_NAME')}")
print(f"DB_USER: {os.getenv('DB_USER')}")
print(f"DB_PASSWORD: {'*' * len(os.getenv('DB_PASSWORD')) if os.getenv('DB_PASSWORD') else 'None'}")
print(f"DB_HOST: {os.getenv('DB_HOST')}")
print(f"DB_PORT: {os.getenv('DB_PORT')}")
