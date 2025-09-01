from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from database import get_db_connection, init_db
from models import Casa, Inspector, InspectorLogin
from typing import List
import json
from datetime import datetime

app = FastAPI(title="Sistema de Epidemiología", version="1.0.0")

# Configurar CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Inicializar base de datos al iniciar
@app.on_event("startup")
async def startup_event():
    print("🚀 Iniciando servidor de Epidemiología...")
    init_db()

@app.get("/")
def root():
    return {"message": "Sistema de Epidemiología - Control de Dengue", "status": "online"}

# Endpoints para Casas
@app.post("/casas/", response_model=dict)
def crear_casa(casa: Casa):
    connection = get_db_connection()
    if not connection:
        raise HTTPException(status_code=500, detail="Error de conexión a la base de datos")
    
    try:
        cursor = connection.cursor()
        query = """
            INSERT INTO casas (numero_casa, jefe_familia, numero_habitantes, 
            estado_casa, depositos_inspeccionados, casas_visitadas, inspector_id)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """
        values = (casa.numero_casa, casa.jefe_familia, casa.numero_habitantes,
                 casa.estado_casa, casa.depositos_inspeccionados, casa.casas_visitadas, casa.inspector_id)
        
        cursor.execute(query, values)
        connection.commit()
        casa_id = cursor.lastrowid
        
        return {"message": "Casa registrada exitosamente", "id": casa_id, "status": "success"}
    
    except Exception as e:
        connection.rollback()
        raise HTTPException(status_code=500, detail=f"Error al registrar casa: {str(e)}")
    
    finally:
        connection.close()

@app.get("/casas/", response_model=List[dict])
def obtener_casas():
    connection = get_db_connection()
    if not connection:
        raise HTTPException(status_code=500, detail="Error de conexión a la base de datos")
    
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute("""
            SELECT c.*, i.nombre as inspector_nombre 
            FROM casas c 
            INNER JOIN inspectores i ON c.inspector_id = i.id 
            ORDER BY c.fecha_visita DESC
        """)
        casas = cursor.fetchall()
        
        for casa in casas:
            if casa['fecha_visita']:
                casa['fecha_visita'] = casa['fecha_visita'].isoformat()
        
        return casas
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al obtener casas: {str(e)}")
    
    finally:
        connection.close()

# Endpoints para Inspectores
@app.post("/inspectores/", response_model=dict)
def crear_inspector(inspector: Inspector):
    connection = get_db_connection()
    if not connection:
        raise HTTPException(status_code=500, detail="Error de conexión a la base de datos")
    
    try:
        cursor = connection.cursor()
        query = """
            INSERT INTO inspectores (nombre, cedula, telefono, usuario, password)
            VALUES (%s, %s, %s, %s, %s)
        """
        values = (inspector.nombre, inspector.cedula, inspector.telefono, 
                 inspector.usuario, inspector.password)
        
        cursor.execute(query, values)
        connection.commit()
        inspector_id = cursor.lastrowid
        
        return {"message": "Inspector creado exitosamente", "id": inspector_id, "status": "success"}
    
    except Exception as e:
        connection.rollback()
        raise HTTPException(status_code=500, detail=f"Error al crear inspector: {str(e)}")
    
    finally:
        connection.close()

@app.get("/inspectores/", response_model=List[dict])
def obtener_inspectores():
    connection = get_db_connection()
    if not connection:
        raise HTTPException(status_code=500, detail="Error de conexión a la base de datos")
    
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute("SELECT id, nombre, cedula, telefono, usuario, activo, created_at FROM inspectores")
        inspectores = cursor.fetchall()
        
        for inspector in inspectores:
            if inspector['created_at']:
                inspector['created_at'] = inspector['created_at'].isoformat()
        
        return inspectores
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al obtener inspectores: {str(e)}")
    
    finally:
        connection.close()

@app.post("/inspectores/login/", response_model=dict)
def login_inspector(login: InspectorLogin):
    connection = get_db_connection()
    if not connection:
        raise HTTPException(status_code=500, detail="Error de conexión a la base de datos")
    
    try:
        cursor = connection.cursor(dictionary=True)
        query = "SELECT id, nombre, usuario FROM inspectores WHERE usuario = %s AND password = %s AND activo = TRUE"
        cursor.execute(query, (login.usuario, login.password))
        inspector = cursor.fetchone()
        
        if inspector:
            return {"message": "Login exitoso", "inspector": inspector, "status": "success"}
        else:
            raise HTTPException(status_code=401, detail="Credenciales inválidas o usuario inactivo")
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error en login: {str(e)}")
    
    finally:
        connection.close()

# Endpoint para estadísticas
@app.get("/estadisticas/", response_model=dict)
def obtener_estadisticas():
    connection = get_db_connection()
    if not connection:
        raise HTTPException(status_code=500, detail="Error de conexión a la base de datos")
    
    try:
        cursor = connection.cursor(dictionary=True)
        
        # Total de casas visitadas
        cursor.execute("SELECT COUNT(*) as total FROM casas")
        total = cursor.fetchone()['total']
        
        # Casas por estado
        cursor.execute("""
            SELECT estado_casa, COUNT(*) as cantidad 
            FROM casas 
            GROUP BY estado_casa
        """)
        por_estado = cursor.fetchall()
        
        # Total de depósitos inspeccionados
        cursor.execute("SELECT SUM(depositos_inspeccionados) as total_depositos FROM casas")
        total_depositos_result = cursor.fetchone()
        total_depositos = total_depositos_result['total_depositos'] or 0 if total_depositos_result else 0
        
        # Casas por inspector
        cursor.execute("""
            SELECT i.nombre, COUNT(c.id) as cantidad 
            FROM inspectores i 
            LEFT JOIN casas c ON i.id = c.inspector_id 
            GROUP BY i.id, i.nombre
        """)
        por_inspector = cursor.fetchall()
        
        return {
            "total_casas": total,
            "por_estado": por_estado,
            "total_depositos": total_depositos,
            "por_inspector": por_inspector,
            "status": "success"
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al obtener estadísticas: {str(e)}")
    
    finally:
        connection.close()

# Endpoint de salud
@app.get("/health")
def health_check():
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}