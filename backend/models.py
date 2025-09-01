from pydantic import BaseModel
from typing import Optional

class Casa(BaseModel):
    id: Optional[int] = None
    numero_casa: int
    jefe_familia: str
    numero_habitantes: int
    estado_casa: str
    depositos_inspeccionados: int
    casas_visitadas: int
    inspector_id: int
    fecha_visita: Optional[str] = None

class Inspector(BaseModel):
    id: Optional[int] = None
    nombre: str
    cedula: str
    telefono: str
    usuario: str
    password: str
    activo: Optional[bool] = True
    created_at: Optional[str] = None

class InspectorLogin(BaseModel):
    usuario: str
    password: str