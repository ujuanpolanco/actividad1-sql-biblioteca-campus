-- =====================================================================
-- Actividad 1: DDL, DML y DQL
-- Ejercicio 2. Biblioteca Campus
-- Autor: ujuanpolanco
-- Motor: MySQL 8 o superior
-- El script se puede ejecutar completo, de arriba hacia abajo, las
-- veces que se quiera: la base de datos se borra y se vuelve a crear.
-- =====================================================================

SET NAMES utf8mb4;

-- =====================================================================
-- PARTE 1. DDL
-- =====================================================================

-- 1. Crear la base de datos y seleccionarla
DROP DATABASE IF EXISTS biblioteca_campus;
CREATE DATABASE biblioteca_campus;
USE biblioteca_campus;

-- 2. Tablas autor y libro (un autor puede tener varios libros)
CREATE TABLE autor (
    id           INT          NOT NULL PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    nacionalidad VARCHAR(50)  NOT NULL
);

CREATE TABLE libro (
    id       INT          NOT NULL PRIMARY KEY,
    titulo   VARCHAR(150) NOT NULL,
    genero   VARCHAR(40)  NOT NULL,
    anio     INT          NOT NULL,
    id_autor INT          NOT NULL,
    CONSTRAINT fk_libro_autor
        FOREIGN KEY (id_autor) REFERENCES autor (id)
);

-- 3. Tabla socio sin llave primaria; se agrega despues con ALTER TABLE
CREATE TABLE socio (
    id       INT          NOT NULL,
    nombre   VARCHAR(100) NOT NULL,
    programa VARCHAR(60)  NOT NULL,
    telefono VARCHAR(10)
);

ALTER TABLE socio
    ADD PRIMARY KEY (id);

-- 4. Ampliar el telefono para admitir el indicativo +57
ALTER TABLE socio
    MODIFY telefono VARCHAR(15);

-- 5. Agregar a libro la cantidad de ejemplares (1 por defecto)
ALTER TABLE libro
    ADD COLUMN ejemplares INT NOT NULL DEFAULT 1;

-- 6. Tabla prestamo (fecha_devolucion NULL = libro sin devolver)
CREATE TABLE prestamo (
    id               INT  NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_libro         INT  NOT NULL,
    id_socio         INT  NOT NULL,
    fecha_prestamo   DATE NOT NULL,
    fecha_devolucion DATE NULL,
    CONSTRAINT fk_prestamo_libro
        FOREIGN KEY (id_libro) REFERENCES libro (id),
    CONSTRAINT fk_prestamo_socio
        FOREIGN KEY (id_socio) REFERENCES socio (id)
);

-- Verificacion de la estructura
SHOW TABLES;
DESCRIBE autor;
DESCRIBE libro;
DESCRIBE socio;
DESCRIBE prestamo;

-- =====================================================================
-- PARTE 2. DML
-- =====================================================================

-- MySQL Workbench bloquea por defecto los UPDATE y DELETE que no filtran
-- por una llave (error 1175). Se desactiva solo para esta parte.
-- Esto NO desactiva las llaves foraneas.
SET SQL_SAFE_UPDATES = 0;

-- 1. Insertar los datos (orden: autor, libro, socio, prestamo)
INSERT INTO autor (id, nombre, nacionalidad) VALUES
    (1, 'Gabriel García Márquez', 'Colombiana'),
    (2, 'Julio Cortázar',         'Argentina'),
    (3, 'Isabel Allende',         'Chilena'),
    (4, 'Laura Restrepo',         'Colombiana'),
    (5, 'Robert C. Martin',       'Estadounidense');

INSERT INTO libro (id, titulo, genero, anio, id_autor, ejemplares) VALUES
    (101, 'Cien años de soledad',              'Novela',     1967, 1, 3),
    (102, 'El amor en los tiempos del cólera', 'Novela',     1985, 1, 2),
    (103, 'Rayuela',                           'Novela',     1963, 2, 2),
    (104, 'Historias de cronopios y de famas', 'Cuento',     1962, 2, 1),
    (105, 'La casa de los espíritus',          'Novela',     1982, 3, 2),
    (106, 'Eva Luna',                          'Novela',     1987, 3, 1),
    (107, 'Delirio',                           'Novela',     2004, 4, 2),
    (108, 'Clean Code',                        'Tecnología', 2008, 5, 4),
    (109, 'Clean Architecture',                'Tecnología', 2017, 5, 2);

INSERT INTO socio (id, nombre, programa, telefono) VALUES
    (1, 'Valentina Rojas', 'Desarrollo Backend',  '3001234567'),
    (2, 'Carlos Mendoza',  'Desarrollo Frontend', '3012345678'),
    (3, 'María Ortiz',     'Desarrollo Backend',  '3023456789'),
    (4, 'Jorge Ramírez',   'Bases de Datos',      '3186665544'),
    (5, 'Camila Torres',   'Desarrollo Frontend', '3045678901'),
    (6, 'Andrés Suárez',   'Bases de Datos',      '3056789012');

-- El id del prestamo lo genera AUTO_INCREMENT (del 1 al 12)
INSERT INTO prestamo (id_libro, id_socio, fecha_prestamo, fecha_devolucion) VALUES
    (101, 1, '2026-10-05', '2026-10-19'),
    (108, 4, '2026-10-07', '2026-10-21'),
    (105, 3, '2026-10-12', NULL),
    (102, 5, '2026-10-20', '2026-11-03'),
    (103, 2, '2026-11-02', NULL),
    (109, 6, '2026-11-03', '2026-11-10'),
    (104, 1, '2026-11-05', '2026-11-12'),
    (108, 2, '2026-11-09', NULL),
    (101, 4, '2026-11-17', NULL),
    (106, 5, '2026-11-18', '2026-11-25'),
    (107, 1, '2026-11-23', NULL),
    (103, 6, '2026-11-24', '2026-12-01');

-- 2. Carlos devolvio "Rayuela" el 2026-11-16 (prestamo 5)
UPDATE prestamo
SET fecha_devolucion = '2026-11-16'
WHERE id = 5;

SELECT * FROM prestamo WHERE id = 5;

-- 3. Jorge registro su telefono con indicativo
UPDATE socio
SET telefono = '+573186665544'
WHERE id = 4;

SELECT * FROM socio WHERE id = 4;

-- 4. Un ejemplar mas de cada libro de Tecnologia (una sola sentencia)
UPDATE libro
SET ejemplares = ejemplares + 1
WHERE genero = 'Tecnología';

SELECT id, titulo, genero, ejemplares FROM libro WHERE genero = 'Tecnología';

-- 5. Andres (socio 6) se retira.
-- El orden importa: prestamo.id_socio es una llave foranea hacia socio.id.
-- Si se borra primero el socio, MySQL lo impide con el error 1451
-- (integridad referencial), porque sus prestamos quedarian apuntando a un
-- socio que no existe. Por eso primero se borran las filas "hijas"
-- (prestamos) y despues la fila "padre" (socio).
DELETE FROM prestamo WHERE id_socio = 6;
DELETE FROM socio    WHERE id = 6;

SET SQL_SAFE_UPDATES = 1;

-- Verificacion del estado final de las tablas
SELECT * FROM autor;
SELECT * FROM libro;
SELECT * FROM socio;
SELECT * FROM prestamo;

-- =====================================================================
-- PARTE 3. DQL
-- =====================================================================

-- Q1. Libros publicados antes de 1980, del mas antiguo al mas reciente
SELECT id, titulo, anio
FROM libro
WHERE anio < 1980
ORDER BY anio ASC;

-- Q2. Novelas publicadas en 1980 o despues
SELECT id, titulo, genero, anio
FROM libro
WHERE genero = 'Novela'
  AND anio >= 1980;

-- Q3. Libros que no son novelas o que tienen 3 ejemplares o mas
SELECT id, titulo, genero, ejemplares
FROM libro
WHERE NOT genero = 'Novela'
   OR ejemplares >= 3;

-- Q4. Prestamos pendientes por devolver
SELECT id, id_libro, id_socio, fecha_prestamo, fecha_devolucion
FROM prestamo
WHERE fecha_devolucion IS NULL;
