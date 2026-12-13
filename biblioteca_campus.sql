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
