# Sistema Comercial Normalizado en Tercera Forma Normal (3FN) — SQL (DDL, DML y Consultas)

Este repositorio contiene la implementación integral en **SQL** de una base de datos relacional para un **sistema comercial** (gestión de categorías, productos, proveedores, vínculos producto-proveedor, compras, detalles de compra, clientes, ventas y detalles de venta), normalizada hasta la **Tercera Forma Normal (3FN)** a partir del modelo relacional y los requisitos del trabajo integrador de **Base de Datos I**[cite: 20, 21, 22, 23].

---

## De Qué Consiste el Proyecto

El proyecto abarca el ciclo completo de implementación y verificación en un Sistema Gestor de Bases de Datos (SGBD) relacional sobre el esquema comercial en **3FN** (`sistema_comercial_3fn`)[cite: 20, 21, 22]. En lugar de trabajar con información dispersa o repetitiva en planillas sueltas, el modelo separa cada entidad y cada relación en tablas estructuradas con claves primarias (`PK`), claves foráneas (`FK`), restricciones de dominio y validación, índices secundarios, datos de prueba, operaciones de manipulación (incluyendo transacciones), consultas de distinto nivel de complejidad y pruebas intencionales de integridad[cite: 20, 21, 22].

En concreto, el script resuelve las siguientes etapas sobre el modelo comercial:

* **Modelado y estructura relacional (DDL):** Construye la base de datos `sistema_comercial_3fn` y sus 9 tablas (`Categoria`, `Producto`, `Proveedor`, `Producto_Proveedor`, `Compra`, `Detalle_Compra`, `Cliente`, `Venta` y `Detalle_Venta`), respetando las dependencias entre tablas maestras (catálogos de categorías, productos, proveedores y clientes) y transaccionales o asociativas (acuerdos producto-proveedor, compras, ventas y sus respectivos ítems de detalle).
* **Población de datos de ejemplo:** Carga 5 registros realistas y coherentes en cada tabla (`INSERT`), manteniendo correspondencia entre claves primarias y foráneas para que todas las consultas devuelvan resultados útiles y verificables.
* **Modificación y depuración de datos:** Ejecuta actualizaciones (`UPDATE`) y eliminaciones (`DELETE`) con sentido de negocio —como actualizar precios de venta y precios referenciales de compra dentro de una transacción, modificar el medio de pago de una venta, actualizar el teléfono de un cliente y eliminar líneas de detalle o comprobantes sin detalle— manteniendo la coherencia del sistema.
* **Explotación mediante consultas SQL (`SELECT`):** Responde preguntas habituales de gestión comercial mediante 10 consultas esenciales y 5 consultas complejas que combinan múltiples tablas, agregaciones, agrupamientos, filtros sobre grupos y subconsultas.
* **Comprobación de reglas y restricciones:** Incluye sentencias diseñadas para fallar adrede en el SGBD y demostrar que el motor bloquea operaciones inválidas (duplicación de clave primaria, clave foránea inexistente, violación de `CHECK`, incumplimiento de `NOT NULL` y borrado restringido por `ON DELETE RESTRICT`).

---

## Qué Se Usó y Qué Herramientas / Conceptos Intervienen

El trabajo se apoya en los lineamientos de la cátedra de **Base de Datos I** (Universidad Champagnat, Sede Este) y en los fundamentos teóricos de bases de datos relacionales (normalización hasta 3FN, álgebra/SQL relacional e integridad referencial)[cite: 21, 22, 30].

* **Lenguaje SQL estándar relacional (DDL y DML):** Sentencias de definición (`CREATE DATABASE`, `CREATE TABLE`, `CREATE INDEX`), inserción (`INSERT`), actualización (`UPDATE`), borrado (`DELETE`), control transaccional (`START TRANSACTION`, `COMMIT`) y consulta (`SELECT`).
* **Modelos y diagramas de base de datos:** Partió del modelo relacional normalizado en 3FN (`Modelo-Relacional.drawio_2.png`) y de las consignas del trabajo integrador de la materia[cite: 20, 21, 22].
* **Entorno SGBD relacional:** Compatible con motores SQL relacionales como MySQL / MariaDB (por el uso de `START TRANSACTION` / `COMMIT` y tipos como `DECIMAL` y `DATE`), adaptable con mínimos ajustes de sintaxis transaccional a SQLite o PostgreSQL según el motor elegido en la entrega[cite: 22].

---

## Qué Cosas Se Aplicaron en el Script

### 1. Claves, Integridad Referencial y Restricciones de Tabla
* **Claves primarias (`PRIMARY KEY`):** Identifican de forma única cada fila en `Categoria`, `Producto`, `Proveedor`, `Compra`, `Detalle_Compra`, `Cliente`, `Venta` y `Detalle_Venta`, y clave primaria compuesta `(id_producto, id_proveedor)` en `Producto_Proveedor` para evitar duplicar la relación entre un mismo producto y un mismo proveedor.
* **Claves foráneas (`FOREIGN KEY`) y reglas `ON UPDATE` / `ON DELETE`:**
  * `ON UPDATE CASCADE` en todas las relaciones para propagar automáticamente cambios en claves referenciadas si llegaran a ocurrir.
  * `ON DELETE RESTRICT` en `Producto.id_categoria`, `Producto_Proveedor`, `Compra.id_proveedor`, `Detalle_Compra.id_producto`, `Venta.id_cliente` y `Detalle_Venta.id_producto`, evitando borrar categorías, productos, proveedores o clientes que ya tienen historial o vínculos activos.
  * `ON DELETE CASCADE` en `Detalle_Compra.id_compra` y `Detalle_Venta.id_venta`, de modo que si se elimina una compra o venta cabecera, sus líneas de detalle dependientes no queden huérfanas.
* **Restricciones de dominio y formato:**
  * `NOT NULL` en campos obligatorios (nombres, fechas, CUIT, DNI, emails, domicilios, cantidades, precios y claves foráneas).
  * `UNIQUE` en atributos que no deben repetirse (`Categoria.nombre`, `Proveedor.cuit`, `Proveedor.email`, `Compra.numero_comprobante`, `Cliente.dni`, `Cliente.email` y `Venta.numero_comprobante`).
  * `CHECK` para validar reglas del negocio: estados permitidos en `Categoria` (`'Activa'`, `'Inactiva'`) y `Producto_Proveedor` (`'Activo'`, `'Suspendido'`), precios no negativos (`>= 0`), cantidades estrictamente positivas (`> 0`) y medios de pago válidos en `Venta` (`'Efectivo'`, `'Transferencia'`, `'Tarjeta Debito'`, `'Tarjeta Credito'`).
  * `DEFAULT` en `Categoria.estado` (`'Activa'`), `Producto.unidad_medida` (`'unidad'`), `Producto_Proveedor.estado` (`'Activo'`) y `Venta.metodo_pago` (`'Efectivo'`).

### 2. Índices Secundarios (`CREATE INDEX`)
Además de los índices creados automáticamente por `PRIMARY KEY` y `UNIQUE`, se definieron tres índices explícitos para acelerar consultas frecuentes:
* `idx_venta_cliente_fecha` sobre `Venta(id_cliente, fecha_venta)`: agiliza la búsqueda de compras/ventas de un cliente en un período o rango de fechas.
* `idx_compra_proveedor_fecha` sobre `Compra(id_proveedor, fecha_compra)`: optimiza el seguimiento cronológico de compras por proveedor.
* `idx_producto_nombre_categoria` sobre `Producto(id_categoria, nombre)`: mejora el filtrado por categoría y el ordenamiento o búsqueda por nombre de producto.

### 3. Manipulación de Datos y Transacciones
* **Bloque transaccional (`START TRANSACTION` ... `COMMIT`):** Agrupa la actualización del `precio_venta` del producto `10` (`Mouse Inalambrico`) junto con la actualización del `precio_compra_referencial` y `fecha_ultima_actualizacion` en `Producto_Proveedor` para ese producto y proveedor, garantizando que ambos cambios se apliquen como una unidad coherente.
* **Sentencias `UPDATE` puntuales:** Modificación del `metodo_pago` en la venta `502` y actualización del `telefono` del cliente `2`.
* **Sentencias `DELETE` puntuales:** Eliminación del ítem `5004` en `Detalle_Venta`, eliminación de la venta `504` (una vez libre de detalles) y eliminación del ítem `1005` en `Detalle_Compra`.

### 4. Consultas SQL (10 Esenciales y 5 Complejas)
* **10 Consultas esenciales:** Seleccionan columnas específicas (sin `SELECT *`) y combinan operadores de comparación (`>=`, `<`, `>`), rangos (`BETWEEN`), pertenencia a conjuntos (`IN`), conectores lógicos (`AND`, `OR`), búsqueda por patrones (`LIKE`), verificación de valores nulos (`IS NOT NULL`) y ordenamientos (`ORDER BY`).
* **5 Consultas complejas:**
  * Dos consultas con `JOIN` sobre múltiples tablas (una de 4 tablas uniendo `Detalle_Venta`, `Venta`, `Cliente` y `Producto` con cálculo de subtotal, y otra de 3+ tablas uniendo `Compra`, `Proveedor`, `Detalle_Compra` y `Producto`).
  * Dos consultas con funciones de agregación (`SUM`) y `GROUP BY` para obtener cantidades compradas por producto, incluyendo una con `HAVING` (`SUM(dc.cantidad) > 10`) para filtrar productos que superan cierto volumen acumulado.
  * Una consulta con subconsulta (`IN`) para identificar los clientes que realizaron ventas en marzo de 2026.

### 5. Pruebas de Integridad
Incluye 5 sentencias pensadas para provocar rechazo en el SGBD al ejecutarse tras la carga:
1. Inserción con `id_categoria` repetido (violación de `PRIMARY KEY`).
2. Inserción de un `Producto` con `id_categoria` inexistente (violación de `FOREIGN KEY`).
3. Inserción de un `Producto` con `precio_venta` negativo (violación de `CHECK`).
4. Inserción de un `Cliente` con `nombre` en `NULL` (violación de `NOT NULL`).
5. Intento de borrar la `Categoria` `1` teniendo productos asociados (violación de `ON DELETE RESTRICT`).

---

## Objetivo del Repositorio

Contar con un script SQL completo, ordenado y documentado que sirva tanto para la entrega práctica de la materia como para probar y verificar en un motor relacional el funcionamiento de un modelo comercial normalizado en **3FN**[cite: 20, 21, 22].



<img width="638" height="96" alt="Captura de pantalla 2026-12-06 171603" src="https://github.com/user-attachments/assets/44a9d84f-6968-485f-844f-b55bf774274b" />
<img width="488" height="130" alt="Captura de pantalla 2026-12-06 171551" src="https://github.com/user-attachments/assets/341db5c0-bf59-4a7a-97c7-6bafd6406d8b" />
<img width="380" height="131" alt="Captura de pantalla 2026-12-06 171541" src="https://github.com/user-attachments/assets/cde8e5d7-05aa-4fac-8c8f-978c45c3f8a9" />




# Diseño Conceptual, Modelo Relacional y Normalización (3FN) — Sistema Comercial

Este repositorio contiene los tres diagramas centrales de la etapa de diseño de bases de datos para un **sistema de gestión comercial** (administración de categorías, productos, proveedores, acuerdos producto-proveedor, compras, detalles de compra, clientes, ventas y detalles de venta), elaborados en **draw.io (diagrams.net)**[cite: 30, 31].

---

## De Qué Consiste el Trabajo

El trabajo abarca la transición completa desde el modelado conceptual hasta la validación lógica del esquema antes de su implementación en SQL:

* **Modelo Entidad-Relación (`Modelo-Entidad-Relacional.drawio.jpg`):** Representa el dominio de negocio en **notación de Chen**, identificando las entidades principales (`Categoria`, `Producto`, `Proveedor`, `Producto_Proveedor`, `Compra`, `Detalle_Compra`, `Cliente`, `Venta` y `Detalle_Venta`), sus atributos con claves primarias (`PK`) y claves foráneas (`FK`) señaladas, y las relaciones con sus cardinalidades (`1:N` y `N:1`)[cite: 30].
* **Modelo Relacional (`Modelo-Relacional.drawio_3.png`):** Traduce el modelo conceptual a **9 tablas relacionales**, especificando el nombre de cada tabla, sus columnas, las claves primarias (`PK`), las claves foráneas (`FK`) y las líneas de integridad referencial con notación pata de gallo que conectan cada relación padre-hijo[cite: 31].
* **Proceso de Normalización (`Modelo Normalizacion.drawio_2.jpg`):** Documenta paso a paso la depuración estructural de los datos desde la **Forma No Normalizada (0FN)** hasta la **Tercera Forma Normal (3FN)**:
  * **1FN (Primera Forma Normal):** Eliminación de grupos repetitivos y atributos compuestos, asegurando valores atómicos por celda.
  * **2FN (Segunda Forma Normal):** Eliminación de dependencias parciales respecto de claves compuestas (como en la relación entre productos y proveedores).
  * **3FN (Tercera Forma Normal):** Eliminación de dependencias transitivas entre atributos no clave, verificando que las tablas resultantes coincidan exactamente con el modelo relacional final.

---

## Herramientas y Conceptos Aplicados

* **Herramienta de diagramación:** **draw.io (diagrams.net)** para la construcción de los diagramas conceptuales, lógicos y de tablas de normalización.
* **Fundamentos teóricos:** Modelado Entidad-Relación (notación de Chen), transformación al modelo relacional, integridad referencial (`PK` / `FK`) y teoría de normalización hasta **3FN**.

---

## Objetivo del Repositorio

Servir como documentación visual y respaldo técnico del diseño de la base de datos comercial, garantizando una estructura libre de redundancias e inconsistencias antes de ejecutar los scripts de creación y consulta en el SGBD.


<img width="2602" height="793" alt="Modelo-Entidad-Relacional drawio" src="https://github.com/user-attachments/assets/e96ac060-2e57-4ab5-878c-b8c08920104a" />

<img width="1119" height="682" alt="Modelo-Relacional drawio" src="https://github.com/user-attachments/assets/3f7e1266-fbf8-4179-9f19-8bfcd5a8676d" />

<img width="8797" height="1706" alt="Modelo Normalizacion drawio" src="https://github.com/user-attachments/assets/090935f6-3596-4953-a24f-87efccb72850" />
