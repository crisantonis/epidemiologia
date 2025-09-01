from database import get_db_connection, init_db
import os
from dotenv import load_dotenv

load_dotenv()

def check_connection():
    print("🔍 Verificando configuración de MySQL...")
    print(f"Host: {os.getenv('DB_HOST')}")
    print(f"Database: {os.getenv('DB_NAME')}")
    print(f"User: {os.getenv('DB_USER')}")
    print(f"Password: {'*' * len(os.getenv('DB_PASSWORD', ''))}")
    
    connection = get_db_connection()
    if connection:
        print("✅ Conexión exitosa a MySQL!")
        connection.close()
        return True
    else:
        print("❌ No se pudo conectar a MySQL")
        return False

if __name__ == "__main__":
    check_connection()
    init_db()