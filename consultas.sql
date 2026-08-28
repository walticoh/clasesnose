-- =====================================================
-- CONSULTAS SQL PARA SQLITE (clases.db)
-- Sistema de Control de Horarios y Docentes
-- =====================================================

-- 1. CREACIÓN DE TABLAS (DDL)
-- =====================================================
CREATE TABLE IF NOT EXISTS docente (
    id_docente INTEGER PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    email VARCHAR(80) UNIQUE NOT NULL,
    especialidad VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS horario_clase (
    id_horario INTEGER PRIMARY KEY,
    materia VARCHAR(50) NOT NULL,
    dia VARCHAR(15) NOT NULL,
    hora_inicio TIME,
    aula VARCHAR(10),
    id_docente INTEGER,
    FOREIGN KEY (id_docente) REFERENCES docente(id_docente) ON DELETE CASCADE
);

-- 2. INSERCIÓN DE DATOS (DML)
-- =====================================================
-- Insertar docentes
INSERT OR IGNORE INTO docente VALUES 
    (1, 'Ing. Miguel Cruz', 'mcruz@univ.edu', 'Bases de Datos'),
    (2, 'Dra. Elena Ramos', 'eramos@univ.edu', 'Inteligencia Artificial');

-- Insertar horarios
INSERT OR IGNORE INTO horario_clase VALUES 
    (101, 'Base de Datos 1', 'Lunes', '08:00', 'Lab-2', 1),
    (102, 'Base de Datos 1', 'Miércoles', '08:00', 'Lab-2', 1),
    (103, 'Machine Learning', 'Martes', '10:00', 'Aula-4', 2);

-- 3. ACTUALIZACIONES (UPDATE)
-- =====================================================
-- Actualizar aula para el horario 101
UPDATE horario_clase 
SET aula = 'Auditorio Central' 
WHERE id_horario = 101;

-- Actualizar especialidad del docente 1
UPDATE docente 
SET especialidad = 'Big Data & BD' 
WHERE id_docente = 1;

-- 4. ELIMINACIONES (DELETE)
-- =====================================================
-- Eliminar horario con ID 102
DELETE FROM horario_clase 
WHERE id_horario = 102;

-- Eliminar docente con ID 2 (borrará sus horarios por CASCADE)
DELETE FROM docente 
WHERE id_docente = 2;

-- 5. CONSULTAS COMPLEJAS (SELECT)
-- =====================================================
-- 5.1 Consulta JOIN para ver horarios con docentes
SELECT 
    d.nombre AS Docente,
    d.especialidad AS Especialidad,
    h.materia AS Materia,
    h.dia AS Día,
    h.hora_inicio AS Hora,
    h.aula AS Aula
FROM docente d 
INNER JOIN horario_clase h 
    ON d.id_docente = h.id_docente
ORDER BY h.dia, h.hora_inicio;

-- 5.2 Consulta de docentes sin horarios asignados
SELECT 
    d.id_docente,
    d.nombre,
    d.email,
    d.especialidad
FROM docente d
LEFT JOIN horario_clase h 
    ON d.id_docente = h.id_docente
WHERE h.id_horario IS NULL;

-- 5.3 Consulta de horarios por día específico
SELECT 
    h.id_horario,
    h.materia,
    h.dia,
    h.hora_inicio,
    h.aula,
    d.nombre AS Docente
FROM horario_clase h
INNER JOIN docente d 
    ON h.id_docente = d.id_docente
WHERE h.dia = 'Lunes'
ORDER BY h.hora_inicio;

-- 5.4 Contar horarios por docente
SELECT 
    d.id_docente,
    d.nombre AS Docente,
    COUNT(h.id_horario) AS Cantidad_Horarios
FROM docente d
LEFT JOIN horario_clase h 
    ON d.id_docente = h.id_docente
GROUP BY d.id_docente, d.nombre
ORDER BY Cantidad_Horarios DESC;

-- 5.5 Buscar horarios por materia (búsqueda parcial)
SELECT 
    h.materia,
    h.dia,
    h.hora_inicio,
    h.aula,
    d.nombre AS Docente
FROM horario_clase h
INNER JOIN docente d 
    ON h.id_docente = d.id_docente
WHERE h.materia LIKE '%Base%'
ORDER BY h.dia, h.hora_inicio;

-- 5.6 Horarios con hora de inicio entre 08:00 y 12:00
SELECT 
    h.materia,
    h.dia,
    h.hora_inicio,
    h.aula,
    d.nombre AS Docente
FROM horario_clase h
INNER JOIN docente d 
    ON h.id_docente = d.id_docente
WHERE h.hora_inicio BETWEEN '08:00' AND '12:00'
ORDER BY h.hora_inicio;

-- 5.7 Docentes agrupados por especialidad
SELECT 
    especialidad,
    COUNT(*) AS Cantidad_Docentes,
    GROUP_CONCAT(nombre, ', ') AS Docentes
FROM docente
GROUP BY especialidad
ORDER BY Cantidad_Docentes DESC;

-- 6. CONSULTAS DE MANTENIMIENTO
-- =====================================================
-- 6.1 Verificar integridad referencial (docentes sin horarios)
SELECT * FROM docente d
WHERE NOT EXISTS (
    SELECT 1 FROM horario_clase h 
    WHERE h.id_docente = d.id_docente
);

-- 6.2 Consultar todos los datos actuales
SELECT '=== DOCENTES ===' AS Sección;
SELECT * FROM docente ORDER BY id_docente;

SELECT '=== HORARIOS ===' AS Sección;
SELECT * FROM horario_clase ORDER BY id_horario;

-- 7. LIMPIEZA DE DATOS (OPCIONAL)
-- =====================================================
-- Eliminar todos los datos (cuidado!)
-- DELETE FROM horario_clase;
-- DELETE FROM docente;
-- VACUUM; -- Recuperar espacio en SQLite