Estructura de la Base de Datos
La base de datos creada se llama llantas_db y contiene cuatro tablas relacionales:
clientes
productos
ventas
detalle_venta
Cada tabla define correctamente claves primarias y claves foráneas para asegurar la integridad referencial.
Las relaciones principales son:
un cliente puede tener varias ventas
cada venta tiene varios detalles
cada detalle pertenece a un producto
3. Inserción de Datos
Se desarrollaron procedimientos almacenados para insertar entre 80 y 150 registros en cada tabla.
Esto permite realizar pruebas de rendimiento y consultas avanzadas con un conjunto de datos suficiente.
Los procedimientos generan:
100 clientes
20 productos
120 ventas
200 detalles de venta
Posteriormente, se recalcula el total de cada venta automáticamente.
Consultas SQL Realizadas
Se implementaron 5 consultas básicas:
Consulta con WHERE
Consulta con LIKE
Consulta con ORDER BY
Consulta con GROUP BY
Consulta con funciones agregadas (SUM)
Cada consulta fue ejecutada y probada con los datos generados.
Subconsultas
Se desarrollaron 3 subconsultas, una por cada tipo requerido:
Subconsulta en WHERE (comparación con el promedio)
Subconsulta en FROM (tabla derivada para promedios por cliente)
Subconsulta anidada con funciones agregadas (clientes con mayores totales)
Índices creados
Se implementaron 3 índices:
idx_clientes_correo en la tabla clientes
idx_productos_marca en la tabla productos
idx_ventas_fecha en la tabla ventas
Se ejecutaron consultas antes y después del índice utilizando EXPLAIN para comparar:
cantidad de filas examinadas
tipo de búsqueda utilizada
optimización aplicada por MySQL
Evaluación de rendimiento con índices
Se seleccionaron dos consultas lentas relacionadas con:
ventas por rango de fechas
detalles de venta por cantidad
Para cada una se registró:
ejecución sin índice
creación del índice adecuado
ejecución con índice
comparación del plan de ejecución
Los resultados muestran una disminución notable en el número de filas examinadas y mayor eficiencia en la consulta.
Vistas creadas
Se crearon 3 vistas:
vista_ventas_clientes
vista_detalle_completo
vista_stock_marca
Las vistas permiten:
facilitar consultas repetitivas
simplificar reportes
mejorar la legibilidad del código
separar lógica de presentación de la lógica de almacenamiento
Cada vista fue probada con una consulta de uso.
Transacciones implementadas
Se desarrollaron 3 transacciones, cada una con:
START TRANSACTION
varias operaciones (INSERT, UPDATE o DELETE)
un SAVEPOINT
uso de COMMIT o ROLLBACK según el caso
Estas transacciones demuestran cómo controlar operaciones críticas y mantener la integridad de la base de datos.
Procedimientos almacenados
Se crearon 3 procedimientos almacenados, cada uno con:
parámetros de entrada
declaraciones internas con DECLARE
asignación con SET
operación sobre tablas de la base de datos
ejecución con CALL
Los procedimientos permiten automatizar operaciones repetitivas y garantizar consistencia.
Conclusiones
Sobre las consultas
Las consultas permiten validar datos, analizarlos y obtener información útil.
Las operaciones básicas son fundamentales para interactuar con la base de datos.
Sobre el rendimiento con índices
Los índices mejoran significativamente los tiempos de búsqueda.
Son indispensables en tablas grandes y consultas frecuentes.
Sobre las vistas
Las vistas simplifican la reutilización de consultas complejas y facilitan el acceso a la información.
Sobre las transacciones
Las transacciones garantizan que las operaciones se ejecuten de manera segura y controlada, evitando corrupción de datos.
Sobre los procedimientos almacenados
Los procedimientos permiten automatizar procesos, mejorar el orden del código y centralizar lógica dentro de la base de datos.
Cómo ejecutar este proyecto
Abrir MySQL Workbench / XAMPP
Ejecutar el script SQL completo
Verificar las tablas creadas
Ejecutar los procedimientos de llenado
Probar las consultas, subconsultas, índices y vistas
Revisar transacciones y procedimientos adicionales

Trabajo desarrollado por Kevin Chacon
