const API_BASE_URL = 'http://192.168.1.25:8000';
let currentUser = null;
let estadoCasaChart = null;
let inspectorChart = null;
let reporteChart = null;

// Credenciales del hospital (las que me diste)
const HOSPITAL_CREDENTIALS = {
    username: 'HPTOMASB',
    password: 'password'
};

// Login
document.getElementById('login-form').addEventListener('submit', async function(e) {
    e.preventDefault();
    
    const username = document.getElementById('username').value;
    const password = document.getElementById('password').value;
    
    // Verificar credenciales del hospital
    if (username === HOSPITAL_CREDENTIALS.username && password === HOSPITAL_CREDENTIALS.password) {
        currentUser = { username: username };
        document.getElementById('login-container').style.display = 'none';
        document.getElementById('admin-panel').style.display = 'block';
        document.getElementById('username-display').textContent = username;
        
        // Cargar datos iniciales
        await cargarDatos();
        await cargarInspectores();
    } else {
        document.getElementById('login-error').textContent = 'Credenciales inválidas';
        document.getElementById('login-error').style.display = 'block';
    }
});

// Navegación
function showSection(sectionId) {
    document.querySelectorAll('.section').forEach(section => {
        section.classList.remove('active');
    });
    document.querySelectorAll('.nav-btn').forEach(btn => {
        btn.classList.remove('active');
    });
    
    document.getElementById(`${sectionId}-section`).classList.add('active');
    event.target.classList.add('active');
}

// Logout
function logout() {
    currentUser = null;
    document.getElementById('admin-panel').style.display = 'none';
    document.getElementById('login-container').style.display = 'flex';
    document.getElementById('username').value = '';
    document.getElementById('password').value = '';
}

// Cargar datos
async function cargarDatos() {
    try {
        // Cargar estadísticas
        const statsResponse = await fetch(`${API_BASE_URL}/estadisticas/`);
        const stats = await statsResponse.json();
        
        document.getElementById('total-casas').textContent = stats.total_casas;
        document.getElementById('total-depositos').textContent = stats.total_depositos;
        
        // Actualizar estadísticas por estado
        stats.por_estado.forEach(estado => {
            if (estado.estado_casa === 'abierta') {
                document.getElementById('casas-abiertas').textContent = estado.cantidad;
            } else if (estado.estado_casa === 'cerrada') {
                document.getElementById('casas-cerradas').textContent = estado.cantidad;
            } else if (estado.estado_casa === 'renuente') {
                document.getElementById('casas-renuentes').textContent = estado.cantidad;
            }
        });
        
        // Crear/actualizar gráficos
        actualizarGraficos(stats);
        
        // Cargar registros de casas
        await cargarCasas();
        
    } catch (error) {
        console.error('Error al cargar datos:', error);
        alert('Error al cargar los datos. Verifique la conexión al servidor.');
    }
}

// Cargar casas
async function cargarCasas() {
    try {
        const response = await fetch(`${API_BASE_URL}/casas/`);
        const casas = await response.json();
        actualizarTablaCasas(casas);
    } catch (error) {
        console.error('Error al cargar casas:', error);
    }
}

// Cargar inspectores
async function cargarInspectores() {
    try {
        const response = await fetch(`${API_BASE_URL}/inspectores/`);
        const inspectores = await response.json();
        actualizarTablaInspectores(inspectores);
        actualizarSelectInspectores(inspectores);
    } catch (error) {
        console.error('Error al cargar inspectores:', error);
    }
}

// Actualizar gráficos
function actualizarGraficos(stats) {
    // Gráfico de estado de casas
    const ctxEstado = document.getElementById('estadoCasaChart').getContext('2d');
    
    if (estadoCasaChart) estadoCasaChart.destroy();
    
    estadoCasaChart = new Chart(ctxEstado, {
        type: 'pie',
        data: {
            labels: stats.por_estado.map(e => e.estado_casa.charAt(0).toUpperCase() + e.estado_casa.slice(1)),
            datasets: [{
                data: stats.por_estado.map(e => e.cantidad),
                backgroundColor: ['#4caf50', '#f44336', '#ff9800']
            }]
        },
        options: {
            responsive: true,
            plugins: {
                title: {
                    display: true,
                    text: 'Distribución por Estado de Casa'
                }
            }
        }
    });
    
    // Gráfico de inspectores
    const ctxInspector = document.getElementById('inspectorChart').getContext('2d');
    
    if (inspectorChart) inspectorChart.destroy();
    
    inspectorChart = new Chart(ctxInspector, {
        type: 'bar',
        data: {
            labels: stats.por_inspector.map(i => i.nombre),
            datasets: [{
                label: 'Casas Visitadas',
                data: stats.por_inspector.map(i => i.cantidad),
                backgroundColor: '#2196f3'
            }]
        },
        options: {
            responsive: true,
            plugins: {
                title: {
                    display: true,
                    text: 'Casas por Inspector'
                }
            },
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });
}

// Actualizar tablas
function actualizarTablaCasas(casas) {
    const tbody = document.querySelector('#tabla-casas tbody');
    tbody.innerHTML = '';
    
    casas.forEach(casa => {
        const tr = document.createElement('tr');
        
        tr.innerHTML = `
            <td>${casa.numero_casa}</td>
            <td>${casa.jefe_familia}</td>
            <td>${casa.numero_habitantes}</td>
            <td>${casa.estado_casa.charAt(0).toUpperCase() + casa.estado_casa.slice(1)}</td>
            <td>${casa.depositos_inspeccionados}</td>
            <td>${casa.inspector_nombre}</td>
            <td>${new Date(casa.fecha_visita).toLocaleDateString()}</td>
            <td>
                <button onclick="editarCasa(${casa.id})">✏️</button>
                <button onclick="eliminarCasa(${casa.id})">🗑️</button>
            </td>
        `;
        
        tbody.appendChild(tr);
    });
}

function actualizarTablaInspectores(inspectores) {
    const tbody = document.querySelector('#tabla-inspectores tbody');
    tbody.innerHTML = '';
    
    inspectores.forEach(inspector => {
        const tr = document.createElement('tr');
        
        tr.innerHTML = `
            <td>${inspector.nombre}</td>
            <td>${inspector.cedula}</td>
            <td>${inspector.telefono}</td>
            <td>${inspector.usuario}</td>
            <td>${inspector.activo ? 'Activo' : 'Inactivo'}</td>
            <td>${new Date(inspector.created_at).toLocaleDateString()}</td>
            <td>
                <button onclick="toggleInspector(${inspector.id}, ${!inspector.activo})">
                    ${inspector.activo ? '❌ Desactivar' : '✅ Activar'}
                </button>
            </td>
        `;
        
        tbody.appendChild(tr);
    });
}

function actualizarSelectInspectores(inspectores) {
    const select = document.getElementById('filtro-inspector');
    select.innerHTML = '<option value="">Todos los inspectores</option>';
    
    inspectores.forEach(inspector => {
        const option = document.createElement('option');
        option.value = inspector.id;
        option.textContent = inspector.nombre;
        select.appendChild(option);
    });
}

// Formulario de inspectores
document.getElementById('form-inspector').addEventListener('submit', async function(e) {
    e.preventDefault();
    
    const inspector = {
        nombre: document.getElementById('inspector-nombre').value,
        cedula: document.getElementById('inspector-cedula').value,
        telefono: document.getElementById('inspector-telefono').value,
        usuario: document.getElementById('inspector-usuario').value,
        password: document.getElementById('inspector-password').value
    };
    
    try {
        const response = await fetch(`${API_BASE_URL}/inspectores/`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(inspector)
        });
        
        if (response.ok) {
            alert('Inspector creado exitosamente');
            document.getElementById('form-inspector').reset();
            await cargarInspectores();
        } else {
            alert('Error al crear inspector');
        }
    } catch (error) {
        console.error('Error:', error);
        alert('Error al crear inspector');
    }
});

// Funciones de gestión
async function toggleInspector(id, activo) {
    try {
        // Aquí implementarías la lógica para activar/desactivar inspectores
        alert(`Funcionalidad de ${activo ? 'activación' : 'desactivación'} en desarrollo`);
    } catch (error) {
        console.error('Error:', error);
    }
}

function filtrarCasas() {
    alert('Funcionalidad de filtrado en desarrollo');
}

function exportarDatos() {
    alert('Funcionalidad de exportación en desarrollo');
}

function generarReporteDiario() {
    alert('Reporte diario en desarrollo');
}

function generarReporteMensual() {
    alert('Reporte mensual en desarrollo');
}

function generarReporteInspectores() {
    alert('Reporte por inspectores en desarrollo');
}

// Inicialización
document.addEventListener('DOMContentLoaded', function() {
    if (currentUser) {
        document.getElementById('login-container').style.display = 'none';
        document.getElementById('admin-panel').style.display = 'block';
    }
});