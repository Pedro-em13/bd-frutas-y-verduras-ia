# Base de datos de frutas y verduras para entrenamiento de IA

Base de datos relacional en **MySQL** (normalizada en **3FN**) que registra el ciclo de vida de frutas y verduras —estado de maduración, características físicas, condiciones ambientales y método de conservación— para servir como **dataset estructurado para entrenar modelos de IA** que clasifiquen el estado de los alimentos. Incluye un prototipo de aplicación web (PHP + HTML + Bootstrap) con login, roles y módulo de predicción.

Proyecto de la materia de Bases de Datos · Universidad Iberoamericana CDMX (noviembre 2025).
Equipo: Pedro Ernesto Martínez Morales, Adán López Lozano, Joaquín Hernández.

## Problema

La evaluación del estado de los alimentos se hace a ojo y sin registros estructurados, lo que provoca pérdidas postcosecha y hace imposible analizar qué factores aceleran la descomposición. Este proyecto centraliza esa información para analizarla y para entrenar modelos predictivos.

## Modelo de datos

```mermaid
erDiagram
    CATEGORIA ||--o{ PRODUCTO : clasifica
    PRODUCTO ||--o{ CONSERVACION : "se conserva con"
    METODO_CONSERVACION ||--o{ CONSERVACION : aplica
    PRODUCTO ||--o{ OBSERVACION : "se observa en"
    CONDICION_AMBIENTAL ||--o{ OBSERVACION : "bajo"
    CONSERVACION |o--o{ OBSERVACION : durante
    ESTADO_MADURACION ||--o{ OBSERVACION : etiqueta
    OBSERVACION ||--o{ OBSERVACION_CARACTERISTICA : tiene
    CARACTERISTICA_CATALOGO ||--o{ OBSERVACION_CARACTERISTICA : describe
    TIPO_CARACTERISTICA ||--o{ CARACTERISTICA_CATALOGO : agrupa
```

- **observacion** es la tabla central: cada fila es una medición etiquetada (producto + condición + conservación + estado).
- **observacion_caracteristica** resuelve la relación N:M con el catálogo de características (color, textura, aroma, firmeza).
- **conservacion.fecha_fin** es una columna calculada automáticamente a partir de la fecha de inicio y la vida útil estimada.
- **usuario** guarda las cuentas de la app web con contraseña en hash y rol (`usuario` / `admin`).
- La vista **dataset_frutas** aplana todo en una fila por observación, lista para exportar a CSV y entrenar un modelo.

## Dataset incluido

| Clase | Observaciones |
| --- | --- |
| Madura | 40 |
| Podrida | 35 |
| Pasada | 25 |

10 productos (manzana, plátano, tomate, zanahoria, fresa, lechuga, naranja, uva, pepino, mango) en 4 condiciones: ambiente, refrigeración, calor húmedo y atmósfera controlada.

## Estructura

```
bd-frutas-verduras-ia/
├── sql/
│   ├── 01_esquema.sql            # Tablas, llaves foráneas y vista
│   ├── 02_datos.sql              # Catálogos y 100 observaciones
│   └── 03_consultas_ejemplo.sql  # Consultas de análisis
└── docs/
    └── Reporte_Proyecto_Base_de_datos.pdf
```

## Cómo ejecutarlo

```bash
mysql -u root -p < sql/01_esquema.sql
mysql -u root -p < sql/02_datos.sql
mysql -u root -p < sql/03_consultas_ejemplo.sql
```

También puedes abrir los archivos en MySQL Workbench y ejecutarlos en orden.

### Ejemplo de análisis (consulta 3)

| Condición | % podrido |
| --- | --- |
| Calor húmedo (30 °C, 85 %) | 100 % |
| Ambiente (25 °C, 60 %) | 41.7 % |
| Refrigeración (5 °C, 90 %) | 0 % |
| Atmósfera controlada (2 °C, 95 %) | 0 % |

## Seguridad

- Llaves foráneas y restricciones `NOT NULL` para mantener la integridad.
- Contraseñas guardadas con hash (`password_hash()` de PHP), nunca en texto plano.
- Control de acceso por roles: el administrador gestiona usuarios y datos; el usuario operativo registra y consulta.

## Trabajo a futuro

- [ ] Agregar imágenes por observación y entrenar un modelo de visión (clasificación del estado).
- [ ] Entrenar un modelo de aprendizaje automático con la vista `dataset_frutas` (por ejemplo, árbol de decisión en scikit-learn).
- [ ] Registrar temperatura y humedad automáticamente con sensores (ESP32 + DHT22).
- [ ] Agregar registros de conservación en refrigeración para las observaciones 21–30.

## Lo que aprendí

Modelado entidad-relación, normalización a 3FN, llaves foráneas, columnas generadas, vistas con `GROUP_CONCAT`, y la conexión de una base de datos con una aplicación web con login y roles.
