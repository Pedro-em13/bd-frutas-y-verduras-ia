-- ===========================================================
-- Base de datos de frutas y verduras para entrenamiento de IA
-- 01 · ESQUEMA (MySQL 8 / MariaDB 10.5+)
-- Normalizada en tercera forma normal (3FN)
-- ===========================================================

DROP DATABASE IF EXISTS proyecto_estructurado;
CREATE DATABASE proyecto_estructurado CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE proyecto_estructurado;

-- 1. Categorías de producto
CREATE TABLE categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(50)  NOT NULL,
    descripcion  VARCHAR(255)
);

-- 2. Estados de maduración / deterioro
CREATE TABLE estado_maduracion (
    id_estado     INT AUTO_INCREMENT PRIMARY KEY,
    codigo_estado INT          NOT NULL,   -- 0 Verde, 1 Madura, 2 Pasada, 3 Podrida
    etiqueta      VARCHAR(50)  NOT NULL,
    es_comestible BOOLEAN      NOT NULL,
    descripcion   VARCHAR(255)
);

-- 3. Productos
CREATE TABLE producto (
    id_producto       INT AUTO_INCREMENT PRIMARY KEY,
    nombre            VARCHAR(50)  NOT NULL,
    nombre_cientifico VARCHAR(150),
    id_categoria_fk   INT          NOT NULL,
    variedad          VARCHAR(100),
    fecha_cosecha     DATE,
    FOREIGN KEY (id_categoria_fk) REFERENCES categoria(id_categoria)
);

-- 4. Condiciones ambientales
CREATE TABLE condicion_ambiental (
    id_condicion  INT AUTO_INCREMENT PRIMARY KEY,
    temperatura_c DECIMAL(5,2),
    humedad_pct   DECIMAL(5,2),
    observaciones VARCHAR(255)
);

-- 5. Tipos de característica (color, textura, aroma, firmeza)
CREATE TABLE tipo_caracteristica (
    id_tipo     INT AUTO_INCREMENT PRIMARY KEY,
    nombre_tipo VARCHAR(50) NOT NULL,
    descripcion VARCHAR(255)
);

-- 6. Valores posibles de cada característica
CREATE TABLE caracteristica_catalogo (
    id_carac    INT AUTO_INCREMENT PRIMARY KEY,
    id_tipo_fk  INT          NOT NULL,
    valor       VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255),
    FOREIGN KEY (id_tipo_fk) REFERENCES tipo_caracteristica(id_tipo)
);

-- 7. Métodos de conservación
CREATE TABLE metodo_conservacion (
    id_metodo     INT AUTO_INCREMENT PRIMARY KEY,
    nombre_metodo VARCHAR(100) NOT NULL UNIQUE,
    descripcion   VARCHAR(255)
);

-- 8. Conservación aplicada a un producto (fecha_fin se calcula sola)
CREATE TABLE conservacion (
    id_conserv              INT AUTO_INCREMENT PRIMARY KEY,
    id_producto_fk          INT  NOT NULL,
    id_metodo_fk            INT  NOT NULL,
    fecha_inicio            DATE NOT NULL,
    vida_util_predicha_days INT  NULL,
    fecha_fin DATE GENERATED ALWAYS AS (
        DATE_ADD(fecha_inicio, INTERVAL vida_util_predicha_days DAY)
    ) STORED,
    observaciones TEXT,
    FOREIGN KEY (id_producto_fk) REFERENCES producto(id_producto),
    FOREIGN KEY (id_metodo_fk)   REFERENCES metodo_conservacion(id_metodo)
);

-- 9. Tabla central: cada observación/medición de un producto
CREATE TABLE observacion (
    id_observacion    INT AUTO_INCREMENT PRIMARY KEY,
    id_producto_fk    INT      NOT NULL,
    id_condicion_fk   INT      NOT NULL,
    id_conserv_fk     INT      NULL,
    fecha_observacion DATETIME NOT NULL,
    id_estado_fk      INT      NOT NULL,
    FOREIGN KEY (id_producto_fk)  REFERENCES producto(id_producto),
    FOREIGN KEY (id_condicion_fk) REFERENCES condicion_ambiental(id_condicion),
    FOREIGN KEY (id_conserv_fk)   REFERENCES conservacion(id_conserv),
    FOREIGN KEY (id_estado_fk)    REFERENCES estado_maduracion(id_estado)
);

-- 10. Relación N:M entre observación y características
CREATE TABLE observacion_caracteristica (
    id_observacion_fk INT NOT NULL,
    id_carac_fk       INT NOT NULL,
    PRIMARY KEY (id_observacion_fk, id_carac_fk),
    FOREIGN KEY (id_observacion_fk) REFERENCES observacion(id_observacion) ON DELETE CASCADE,
    FOREIGN KEY (id_carac_fk)       REFERENCES caracteristica_catalogo(id_carac) ON DELETE CASCADE
);

-- 11. Usuarios de la aplicación web (contraseñas guardadas con hash)
CREATE TABLE usuario (
    id_usuario     INT AUTO_INCREMENT PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    correo         VARCHAR(150) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,      -- generado con password_hash() de PHP
    rol            ENUM('usuario', 'admin') NOT NULL DEFAULT 'usuario',
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ===========================================================
-- Vista para exportar el dataset de entrenamiento de IA
-- ===========================================================
CREATE VIEW dataset_frutas AS
SELECT
    o.id_observacion,
    p.nombre          AS producto,
    c.temperatura_c,
    c.humedad_pct,
    m.nombre_metodo   AS metodo_conservacion,
    e.codigo_estado,
    e.etiqueta        AS estado,
    e.es_comestible,
    GROUP_CONCAT(cc.valor ORDER BY cc.id_carac SEPARATOR ', ') AS caracteristicas
FROM observacion o
JOIN producto p                    ON o.id_producto_fk  = p.id_producto
JOIN condicion_ambiental c         ON o.id_condicion_fk = c.id_condicion
JOIN estado_maduracion e           ON o.id_estado_fk    = e.id_estado
LEFT JOIN conservacion cs          ON o.id_conserv_fk   = cs.id_conserv
LEFT JOIN metodo_conservacion m    ON cs.id_metodo_fk   = m.id_metodo
JOIN observacion_caracteristica oc ON o.id_observacion  = oc.id_observacion_fk
JOIN caracteristica_catalogo cc    ON oc.id_carac_fk    = cc.id_carac
GROUP BY o.id_observacion, p.nombre, c.temperatura_c, c.humedad_pct,
         m.nombre_metodo, e.codigo_estado, e.etiqueta, e.es_comestible;
