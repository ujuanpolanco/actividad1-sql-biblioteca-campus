# Actividad 1: DDL, DML y DQL — Biblioteca Campus

Base de datos `biblioteca_campus` en MySQL para controlar los libros, autores,
socios y préstamos de la biblioteca del campus.

**Autor:** ujuanpolanco

## Cómo ejecutarlo

1. Abrir `biblioteca_campus.sql` en MySQL Workbench (**File > Open SQL Script**).
2. Ejecutar todo el script con el botón del rayo (`Ctrl + Shift + Enter`).

El script borra y vuelve a crear la base de datos, así que se puede ejecutar
varias veces.

## Modelo

| Relación | Tipo | Llave foránea |
| --- | --- | --- |
| `autor` → `libro` | Un autor tiene varios libros | `libro.id_autor` → `autor.id` |
| `socio` → `prestamo` | Un socio hace varios préstamos | `prestamo.id_socio` → `socio.id` |
| `libro` → `prestamo` | Un libro se presta muchas veces | `prestamo.id_libro` → `libro.id` |

Un préstamo con `fecha_devolucion` en `NULL` es un libro que todavía no se ha
devuelto.

## Datos de prueba

El enunciado remite a un script de datos que no venía adjunto. Los 5 autores,
9 libros, 6 socios y 12 préstamos se definieron para cumplir los resultados
esperados de cada punto.

## ¿Por qué el orden importa al eliminar un socio?

`prestamo.id_socio` es una llave foránea hacia `socio.id`. Si se intenta borrar
primero un socio que tiene préstamos, MySQL lo impide para no dejar préstamos
apuntando a un socio que no existe:

```text
ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key
constraint fails (`biblioteca_campus`.`prestamo`, CONSTRAINT
`fk_prestamo_socio` FOREIGN KEY (`id_socio`) REFERENCES `socio` (`id`))
```

Por eso primero se borran sus préstamos (filas hijas) y después el socio (fila
padre).

## Resultados de las consultas

### Q1. Libros publicados antes de 1980, del más antiguo al más reciente

| id | titulo | anio |
| --- | --- | --- |
| 104 | Historias de cronopios y de famas | 1962 |
| 103 | Rayuela | 1963 |
| 101 | Cien años de soledad | 1967 |

### Q2. Novelas publicadas en 1980 o después

| id | titulo | genero | anio |
| --- | --- | --- | --- |
| 102 | El amor en los tiempos del cólera | Novela | 1985 |
| 105 | La casa de los espíritus | Novela | 1982 |
| 106 | Eva Luna | Novela | 1987 |
| 107 | Delirio | Novela | 2004 |

### Q3. Libros que no son novelas o que tienen 3 ejemplares o más

| id | titulo | genero | ejemplares |
| --- | --- | --- | --- |
| 101 | Cien años de soledad | Novela | 3 |
| 104 | Historias de cronopios y de famas | Cuento | 1 |
| 108 | Clean Code | Tecnología | 5 |
| 109 | Clean Architecture | Tecnología | 3 |

### Q4. Préstamos pendientes por devolver

| id | id_libro | id_socio | fecha_prestamo | fecha_devolucion |
| --- | --- | --- | --- | --- |
| 3 | 105 | 3 | 2026-10-12 | NULL |
| 8 | 108 | 2 | 2026-11-09 | NULL |
| 9 | 101 | 4 | 2026-11-17 | NULL |
| 11 | 107 | 1 | 2026-11-23 | NULL |
