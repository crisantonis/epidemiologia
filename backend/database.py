import mysql.connector
from mysql.connector import Error
import os
from dotenv import load_dotenv

load_dotenv()

def get_db_connection():
    try:
        connection = mysql.connector.connect(
            host=os.getenv('DB_HOST', 'localhost'),
            database=os.getenv('DB_NAME', 'epidemiologia_db'),
            user=os.getenv('DB_USER', 'root'),
            password=os.getenv('DB_PASSWORD', 'bafvfsoto'),
            port=int(os.getenv('DB_PORT', '3306')),
            auth_plugin='mysql_native_password'
        )
        print("✅ Conexión a MySQL exitosa")
        return connection
    except Error as e:
        print(f"❌ Error conectando a MySQL: {e}")
        return None

def init_db():
    connection = get_db_connection()
    if connection:
        try:
            cursor = connection.cursor()
            
            # Verificar si las tablas existen
            cursor.execute("SHOW TABLES LIKE 'inspectores'")
            inspectores_exists = cursor.fetchone()
            
            cursor.execute("SHOW TABLES LIKE 'casas'")
            casas_exists = cursor.fetchone()
            
            if not inspectores_exists:
                print("📋 Creando tabla 'inspectores'...")
                cursor.execute("""
                    CREATE TABLE inspectores (
                        id INT AUTO_INCREMENT PRIMARY KEY,
                        nombre VARCHAR(255) NOT NULL,
                        cedula VARCHAR(20) UNIQUE NOT NULL,
                        telefono VARCHAR(15) NOT NULL,
                        usuario VARCHAR(50) UNIQUE NOT NULL,
                        password VARCHAR(255) NOT NULL,
                        activo BOOLEAN DEFAULT TRUE,
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
                    )
                """)
                print("✅ Tabla 'inspectores' creada exitosamente")
            
            if not casas_exists:
                print("📋 Creando tabla 'casas'...")
                cursor.execute("""
                    CREATE TABLE casas (
                        id INT AUTO_INCREMENT PRIMARY KEY,
                        numero_casa INT NOT NULL,
                        jefe_familia VARCHAR(255) NOT NULL,
                        numero_habitantes INT NOT NULL,
                        estado_casa ENUM('abierta', 'cerrada', 'renuente') NOT NULL,
                        depositos_inspeccionados INT NOT NULL,
                        casas_visitadas INT NOT NULL,
                        inspector_id INT NOT NULL,
                        fecha_visita TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                        FOREIGN KEY (inspector_id) REFERENCES inspectores(id),
                        INDEX idx_numero_casa (numero_casa),
                        INDEX idx_estado_casa (estado_casa),
                        INDEX idx_fecha_visita (fecha_visita),
                        INDEX idx_inspector (inspector_id)
                    )
                """)
                print("✅ Tabla 'casas' creada exitosamente")
            
            connection.commit()
            
        except Error as e:
            print(f"❌ Error inicializando base de datos: {e}")
        finally:
            connection.close()
    else:
        print("❌ No se pudo conectar a la base de datos para inicialización")