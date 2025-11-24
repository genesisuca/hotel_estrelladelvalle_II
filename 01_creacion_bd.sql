/* =========================================================
   PROYECTO II – HOTEL “ESTRELLA DEL VALLE”
   TODO MENOS GIT/GITHUB
   SQL Server / SQL Server Express
   ========================================================= */
   -- Cambio realizado en la rama feature/tablas

------------------------------------------------------------
-- BLOQUE 0: CREACIÓN / SELECCIÓN DE LA BASE DE DATOS
------------------------------------------------------------
-- Si ya existe, la usamos. Si NO existe, la creamos.
IF DB_ID('HotelEstrellaDelValle') IS NULL
BEGIN
    EXEC('CREATE DATABASE HotelEstrellaDelValle');
END;
GO

USE HotelEstrellaDelValle;
GO


------------------------------------------------------------
-- BLOQUE 1: BORRADO SEGURO DE OBJETOS SI EXISTEN
-- (para que el script sea re-ejecutable)
------------------------------------------------------------

-- Triggers
IF OBJECT_ID('TR_Reservaciones_CalcularMontos', 'TR') IS NOT NULL
    DROP TRIGGER TR_Reservaciones_CalcularMontos;
IF OBJECT_ID('TR_Habitaciones_LogCambios', 'TR') IS NOT NULL
    DROP TRIGGER TR_Habitaciones_LogCambios;

-- Vistas
IF OBJECT_ID('vw_IngresosHabitaciones', 'V') IS NOT NULL
    DROP VIEW vw_IngresosHabitaciones;
IF OBJECT_ID('vw_PagosPorCliente', 'V') IS NOT NULL
    DROP VIEW vw_PagosPorCliente;
IF OBJECT_ID('vw_ReservasDetalle', 'V') IS NOT NULL
    DROP VIEW vw_ReservasDetalle;

-- Procedimientos
IF OBJECT_ID('sp_ReporteIngresosPorMes', 'P') IS NOT NULL
    DROP PROCEDURE sp_ReporteIngresosPorMes;
IF OBJECT_ID('sp_ActualizarDatosCliente', 'P') IS NOT NULL
    DROP PROCEDURE sp_ActualizarDatosCliente;
IF OBJECT_ID('sp_RegistrarReserva', 'P') IS NOT NULL
    DROP PROCEDURE sp_RegistrarReserva;

-- Funciones
IF OBJECT_ID('fn_CalcularMonto', 'FN') IS NOT NULL
    DROP FUNCTION fn_CalcularMonto;
IF OBJECT_ID('fn_CalcularNoches', 'FN') IS NOT NULL
    DROP FUNCTION fn_CalcularNoches;

-- Tablas (respetando orden por FK)
IF OBJECT_ID('LogHabitaciones', 'U') IS NOT NULL
    DROP TABLE LogHabitaciones;
IF OBJECT_ID('Pagos', 'U') IS NOT NULL
    DROP TABLE Pagos;
IF OBJECT_ID('Reservaciones', 'U') IS NOT NULL
    DROP TABLE Reservaciones;
IF OBJECT_ID('Habitaciones', 'U') IS NOT NULL
    DROP TABLE Habitaciones;
IF OBJECT_ID('Clientes', 'U') IS NOT NULL
    DROP TABLE Clientes;
GO


------------------------------------------------------------
-- BLOQUE 2: CREACIÓN DE TABLAS
------------------------------------------------------------

-- 2.1 Tabla Clientes (con campo Estado para activos/inactivos)
CREATE TABLE Clientes (
    IdCliente       INT IDENTITY(1,1) PRIMARY KEY,
    Nombre          NVARCHAR(50)      NOT NULL,
    Apellidos       NVARCHAR(80)      NOT NULL,
    Telefono        NVARCHAR(20)      NULL,
    Email           NVARCHAR(100)     NULL,
    Estado          CHAR(1)           NOT NULL 
        CONSTRAINT DF_Clientes_Estado DEFAULT('A')
        CONSTRAINT CK_Clientes_Estado CHECK (Estado IN ('A','I'))
);
GO

-- 2.2 Tabla Habitaciones
CREATE TABLE Habitaciones (
    IdHabitacion    INT IDENTITY(1,1) PRIMARY KEY,
    Numero          INT             NOT NULL UNIQUE,
    Tipo            VARCHAR(20)     NOT NULL
        CONSTRAINT CK_Habitaciones_Tipo CHECK (Tipo IN ('Sencilla','Doble','Suite')),
    PrecioPorNoche  DECIMAL(10,2)   NOT NULL
);
GO

-- 2.3 Tabla Reservaciones
CREATE TABLE Reservaciones (
    IdReserva       INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente       INT             NOT NULL,
    IdHabitacion    INT             NOT NULL,
    FechaEntrada    DATE            NOT NULL,
    FechaSalida     DATE            NOT NULL,
    CantidadNoches  INT             NULL,
    MontoTotal      DECIMAL(10,2)   NULL,
    CONSTRAINT FK_Reservaciones_Clientes
        FOREIGN KEY (IdCliente) REFERENCES Clientes(IdCliente),
    CONSTRAINT FK_Reservaciones_Habitaciones
        FOREIGN KEY (IdHabitacion) REFERENCES Habitaciones(IdHabitacion)
);
GO

-- 2.4 Tabla Pagos
CREATE TABLE Pagos (
    IdPago      INT IDENTITY(1,1) PRIMARY KEY,
    IdReserva   INT             NOT NULL,
    Monto       DECIMAL(10,2)   NOT NULL,
    FechaPago   DATE            NOT NULL,
    MetodoPago  VARCHAR(30)     NOT NULL,
    CONSTRAINT FK_Pagos_Reservaciones
        FOREIGN KEY (IdReserva) REFERENCES Reservaciones(IdReserva)
);
GO

-- 2.5 Tabla LogHabitaciones (para el trigger de log)
CREATE TABLE LogHabitaciones (
    IdLog        INT IDENTITY(1,1) PRIMARY KEY,
    IdHabitacion INT         NULL,
    Usuario      NVARCHAR(128) NULL,
    Fecha        DATETIME    NOT NULL DEFAULT(GETDATE()),
    TipoCambio   VARCHAR(20) NOT NULL
);
GO


------------------------------------------------------------
-- BLOQUE 3: INSERCIÓN DE DATOS
------------------------------------------------------------

-- 3.1 Insertar 10 clientes
INSERT INTO Clientes (Nombre, Apellidos, Telefono, Email, Estado)
VALUES
('Ana',    'Ramírez Solano',     '8888-1111', 'ana.ramirez@example.com',    'A'),
('Carlos', 'Mora Jiménez',       '8888-2222', 'carlos.mora@example.com',    'A'),
('Laura',  'González Rojas',     '8888-3333', 'laura.gonzalez@example.com', 'A'),
('José',   'Pérez Castro',       '8888-4444', 'jose.perez@example.com',     'A'),
('María',  'Soto Hidalgo',       '8888-5555', 'maria.soto@example.com',     'I'),
('Pedro',  'Vargas León',        '8888-6666', 'pedro.vargas@example.com',   'A'),
('Lucía',  'Alvarado Méndez',    '8888-7777', 'lucia.alvarado@example.com', 'A'),
('Daniel', 'Campos Aguilar',     '8888-8888', 'daniel.campos@example.com',  'I'),
('Sofía',  'Fernández Gómez',    '8888-9999', 'sofia.fernandez@example.com','A'),
('Andrés', 'Rojas Cordero',      '8888-0000', 'andres.rojas@example.com',   'A');
GO

-- 3.2 Insertar 10 habitaciones
INSERT INTO Habitaciones (Numero, Tipo, PrecioPorNoche)
VALUES
(101, 'Sencilla', 45000),
(102, 'Sencilla', 47000),
(103, 'Doble',    65000),
(104, 'Doble',    68000),
(105, 'Suite',    95000),
(201, 'Sencilla', 46000),
(202, 'Doble',    67000),
(203, 'Suite',    98000),
(301, 'Suite',   110000),
(302, 'Doble',    70000);
GO

-- 3.3 Insertar 15 reservaciones (CantidadNoches y MontoTotal se calcularán con trigger)
INSERT INTO Reservaciones (IdCliente, IdHabitacion, FechaEntrada, FechaSalida)
VALUES
(1, 1, '2025-01-05', '2025-01-08'),
(2, 2, '2025-01-10', '2025-01-12'),
(3, 3, '2025-02-01', '2025-02-04'),
(4, 4, '2025-02-10', '2025-02-11'),
(5, 5, '2025-03-01', '2025-03-05'),
(6, 6, '2025-03-15', '2025-03-18'),
(7, 7, '2025-04-01', '2025-04-03'),
(8, 8, '2025-04-05', '2025-04-10'),
(9, 9, '2025-05-01', '2025-05-02'),
(10,10,'2025-05-05', '2025-05-09'),
(1, 3, '2025-06-01', '2025-06-03'),
(2, 5, '2025-06-10', '2025-06-13'),
(3, 7, '2025-07-01', '2025-07-04'),
(4, 9, '2025-07-10', '2025-07-12'),
(5, 2, '2025-08-01', '2025-08-05');
GO

-- 3.4 Insertar 15 pagos (montos de ejemplo)
INSERT INTO Pagos (IdReserva, Monto, FechaPago, MetodoPago)
VALUES
(1, 135000, '2025-01-05', 'Tarjeta'),
(2,  94000, '2025-01-10', 'Efectivo'),
(3, 195000, '2025-02-01', 'Tarjeta'),
(4,  68000, '2025-02-10', 'Sinpe'),
(5, 380000, '2025-03-01', 'Tarjeta'),
(6, 138000, '2025-03-15', 'Tarjeta'),
(7, 134000, '2025-04-01', 'Efectivo'),
(8, 490000, '2025-04-05', 'Tarjeta'),
(9, 110000, '2025-05-01', 'Efectivo'),
(10,280000, '2025-05-05', 'Tarjeta'),
(11,130000, '2025-06-01', 'Tarjeta'),
(12,285000, '2025-06-10', 'Sinpe'),
(13,201000, '2025-07-01', 'Tarjeta'),
(14,220000, '2025-07-10', 'Tarjeta'),
(15,188000, '2025-08-01', 'Efectivo');
GO


------------------------------------------------------------
-- BLOQUE 4: FUNCIONES (8.2)
------------------------------------------------------------

-- 4.1 fn_CalcularNoches
CREATE FUNCTION fn_CalcularNoches
(
    @FechaEntrada DATE,
    @FechaSalida  DATE
)
RETURNS INT
AS
BEGIN
    RETURN DATEDIFF(DAY, @FechaEntrada, @FechaSalida);
END;
GO

-- 4.2 fn_CalcularMonto
CREATE FUNCTION fn_CalcularMonto
(
    @PrecioNoche DECIMAL(10,2),
    @Noches      INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    RETURN @PrecioNoche * @Noches;
END;
GO


------------------------------------------------------------
-- BLOQUE 5: TRIGGERS (8.4)
------------------------------------------------------------

-- 5.1 Trigger: actualiza CantidadNoches y MontoTotal al insertar reservación
CREATE TRIGGER TR_Reservaciones_CalcularMontos
ON Reservaciones
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE r
    SET r.CantidadNoches = dbo.fn_CalcularNoches(i.FechaEntrada, i.FechaSalida),
        r.MontoTotal      = dbo.fn_CalcularMonto(h.PrecioPorNoche,
                            dbo.fn_CalcularNoches(i.FechaEntrada, i.FechaSalida))
    FROM Reservaciones r
    INNER JOIN inserted i
        ON r.IdReserva = i.IdReserva
    INNER JOIN Habitaciones h
        ON h.IdHabitacion = i.IdHabitacion;
END;
GO

-- 5.2 Trigger: registra cambios en Habitaciones en LogHabitaciones
CREATE TRIGGER TR_Habitaciones_LogCambios
ON Habitaciones
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    INSERT INTO LogHabitaciones (IdHabitacion, Usuario, TipoCambio)
    SELECT i.IdHabitacion, SUSER_SNAME(), 'INSERT'
    FROM inserted i
    LEFT JOIN deleted d ON i.IdHabitacion = d.IdHabitacion
    WHERE d.IdHabitacion IS NULL;

    -- UPDATE
    INSERT INTO LogHabitaciones (IdHabitacion, Usuario, TipoCambio)
    SELECT i.IdHabitacion, SUSER_SNAME(), 'UPDATE'
    FROM inserted i
    INNER JOIN deleted d ON i.IdHabitacion = d.IdHabitacion;

    -- DELETE
    INSERT INTO LogHabitaciones (IdHabitacion, Usuario, TipoCambio)
    SELECT d.IdHabitacion, SUSER_SNAME(), 'DELETE'
    FROM deleted d
    LEFT JOIN inserted i ON i.IdHabitacion = d.IdHabitacion
    WHERE i.IdHabitacion IS NULL;
END;
GO


------------------------------------------------------------
-- BLOQUE 6: CONSULTAS BÁSICAS (4.)
------------------------------------------------------------

-- 6.1 Listar todos los clientes ordenados por apellido
SELECT *
FROM Clientes
ORDER BY Apellidos;

-- 6.2 Listar habitaciones de mayor a menor precio
SELECT *
FROM Habitaciones
ORDER BY PrecioPorNoche DESC;

-- 6.3 Mostrar reservaciones realizadas en un rango de fechas
SELECT *
FROM Reservaciones
WHERE FechaEntrada BETWEEN '2025-03-01' AND '2025-06-30';


------------------------------------------------------------
-- BLOQUE 7: CONSULTAS AVANZADAS (5.)
------------------------------------------------------------

-- 7.1 JOIN entre Reservaciones, Habitaciones y Clientes
SELECT
    r.IdReserva,
    c.Nombre,
    c.Apellidos,
    h.Numero      AS NumeroHabitacion,
    h.Tipo        AS TipoHabitacion,
    r.FechaEntrada,
    r.FechaSalida,
    r.CantidadNoches,
    r.MontoTotal
FROM Reservaciones r
INNER JOIN Clientes c       ON r.IdCliente = c.IdCliente
INNER JOIN Habitaciones h   ON r.IdHabitacion = h.IdHabitacion;

-- 7.2 JOIN para pagos por cliente
SELECT
    c.IdCliente,
    c.Nombre,
    c.Apellidos,
    p.IdPago,
    p.Monto,
    p.FechaPago,
    p.MetodoPago
FROM Pagos p
INNER JOIN Reservaciones r ON p.IdReserva = r.IdReserva
INNER JOIN Clientes c      ON r.IdCliente = c.IdCliente
ORDER BY c.Apellidos, p.FechaPago;

-- 7.3 Subconsulta: clientes que han hecho más de una reserva
SELECT *
FROM Clientes
WHERE IdCliente IN (
    SELECT IdCliente
    FROM Reservaciones
    GROUP BY IdCliente
    HAVING COUNT(*) > 1
);

-- 7.4 Consultas WHERE (mayor, menor, LIKE, BETWEEN)
-- Clientes activos con apellido que empieza por 'R'
SELECT *
FROM Clientes
WHERE Estado = 'A'
  AND Apellidos LIKE 'R%';

-- Habitaciones con precio mayor a 70 000
SELECT *
FROM Habitaciones
WHERE PrecioPorNoche > 70000;

-- Pagos entre 150 000 y 300 000
SELECT *
FROM Pagos
WHERE Monto BETWEEN 150000 AND 300000;


------------------------------------------------------------
-- BLOQUE 8: LÓGICA DE CONJUNTOS Y TRANSACCIONES (6.)
------------------------------------------------------------

-- 8.1 UNION entre clientes activos e inactivos
SELECT IdCliente, Nombre, Apellidos, Estado
FROM Clientes
WHERE Estado = 'A'
UNION
SELECT IdCliente, Nombre, Apellidos, Estado
FROM Clientes
WHERE Estado = 'I';

-- 8.2 INTERSECT: clientes que tienen reservaciones y pagos
SELECT DISTINCT r.IdCliente
FROM Reservaciones r
INTERSECT
SELECT DISTINCT r2.IdCliente
FROM Reservaciones r2
INNER JOIN Pagos p ON p.IdReserva = r2.IdReserva;

-- 8.3 EXCEPT: habitaciones que NO tienen reservación
SELECT IdHabitacion, Numero
FROM Habitaciones
EXCEPT
SELECT DISTINCT h.IdHabitacion, h.Numero
FROM Habitaciones h
INNER JOIN Reservaciones r ON r.IdHabitacion = h.IdHabitacion;

-- 8.4 TRANSACCIÓN: nueva reservación + pago con COMMIT/ROLLBACK
BEGIN TRY
    BEGIN TRAN;

    DECLARE @IdCliente INT = 1;
    DECLARE @IdHabitacion INT = 2;
    DECLARE @FechaEntrada DATE = '2025-09-01';
    DECLARE @FechaSalida  DATE = '2025-09-04';
    DECLARE @IdReservaNuevo INT;

    INSERT INTO Reservaciones (IdCliente, IdHabitacion, FechaEntrada, FechaSalida)
    VALUES (@IdCliente, @IdHabitacion, @FechaEntrada, @FechaSalida);

    SET @IdReservaNuevo = SCOPE_IDENTITY();

    INSERT INTO Pagos (IdReserva, Monto, FechaPago, MetodoPago)
    VALUES (@IdReservaNuevo, 140000, GETDATE(), 'Tarjeta');

    COMMIT TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;

    PRINT 'Error en la transacción: ' + ERROR_MESSAGE();
END CATCH;
GO


------------------------------------------------------------
-- BLOQUE 9: MANIPULACIÓN DE DATOS (7.)
------------------------------------------------------------

-- 9.1 Actualizar precio de habitaciones tipo Suite (aumentar 5%)
UPDATE Habitaciones
SET PrecioPorNoche = PrecioPorNoche * 1.05
WHERE Tipo = 'Suite';

-- 9.2 Eliminar pagos de una reserva cancelada (ejemplo IdReserva = 3)
DELETE FROM Pagos
WHERE IdReserva = 3;

-- 9.3 Insertar una reserva nueva con cálculo dinámico del monto total
DECLARE @ClienteNuevo INT = 2;
DECLARE @HabitacionNueva INT = 4;
DECLARE @FechaE DATE = '2025-10-10';
DECLARE @FechaS DATE = '2025-10-13';
DECLARE @Noches INT;
DECLARE @Precio DECIMAL(10,2);
DECLARE @Monto DECIMAL(10,2);

SET @Noches = dbo.fn_CalcularNoches(@FechaE, @FechaS);
SELECT @Precio = PrecioPorNoche FROM Habitaciones WHERE IdHabitacion = @HabitacionNueva;
SET @Monto = dbo.fn_CalcularMonto(@Precio, @Noches);

INSERT INTO Reservaciones (IdCliente, IdHabitacion, FechaEntrada, FechaSalida, CantidadNoches, MontoTotal)
VALUES (@ClienteNuevo, @HabitacionNueva, @FechaE, @FechaS, @Noches, @Monto);
GO


------------------------------------------------------------
-- BLOQUE 10: PROCEDIMIENTOS ALMACENADOS (8.1)
------------------------------------------------------------

-- 10.1 sp_RegistrarReserva
CREATE PROCEDURE sp_RegistrarReserva
    @IdCliente    INT,
    @IdHabitacion INT,
    @FechaEntrada DATE,
    @FechaSalida  DATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Reservaciones (IdCliente, IdHabitacion, FechaEntrada, FechaSalida)
    VALUES (@IdCliente, @IdHabitacion, @FechaEntrada, @FechaSalida);

    SELECT SCOPE_IDENTITY() AS IdReservaCreada;
END;
GO

-- 10.2 sp_ActualizarDatosCliente
CREATE PROCEDURE sp_ActualizarDatosCliente
    @IdCliente INT,
    @Nombre    NVARCHAR(50),
    @Apellidos NVARCHAR(80),
    @Telefono  NVARCHAR(20),
    @Email     NVARCHAR(100),
    @Estado    CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Clientes
    SET Nombre   = @Nombre,
        Apellidos= @Apellidos,
        Telefono = @Telefono,
        Email    = @Email,
        Estado   = @Estado
    WHERE IdCliente = @IdCliente;
END;
GO

-- 10.3 sp_ReporteIngresosPorMes
CREATE PROCEDURE sp_ReporteIngresosPorMes
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        YEAR(p.FechaPago)  AS Anio,
        MONTH(p.FechaPago) AS Mes,
        SUM(p.Monto)       AS TotalIngresos
    FROM Pagos p
    WHERE YEAR(p.FechaPago) = @Anio
    GROUP BY YEAR(p.FechaPago), MONTH(p.FechaPago)
    ORDER BY Mes;
END;
GO


------------------------------------------------------------
-- BLOQUE 11: VISTAS (8.3)
------------------------------------------------------------

-- 11.1 vw_ReservasDetalle
CREATE VIEW vw_ReservasDetalle
AS
SELECT
    r.IdReserva,
    c.Nombre,
    c.Apellidos,
    h.Numero      AS NumeroHabitacion,
    h.Tipo        AS TipoHabitacion,
    r.FechaEntrada,
    r.FechaSalida,
    r.CantidadNoches,
    r.MontoTotal
FROM Reservaciones r
INNER JOIN Clientes c     ON r.IdCliente = c.IdCliente
INNER JOIN Habitaciones h ON r.IdHabitacion = h.IdHabitacion;
GO

-- 11.2 vw_PagosPorCliente
CREATE VIEW vw_PagosPorCliente
AS
SELECT
    c.IdCliente,
    c.Nombre,
    c.Apellidos,
    p.IdPago,
    p.Monto,
    p.FechaPago,
    p.MetodoPago
FROM Pagos p
INNER JOIN Reservaciones r ON p.IdReserva = r.IdReserva
INNER JOIN Clientes c      ON r.IdCliente = c.IdCliente;
GO

-- 11.3 vw_IngresosHabitaciones
CREATE VIEW vw_IngresosHabitaciones
AS
SELECT
    h.IdHabitacion,
    h.Numero,
    h.Tipo,
    SUM(p.Monto) AS IngresoTotal
FROM Habitaciones h
INNER JOIN Reservaciones r ON r.IdHabitacion = h.IdHabitacion
INNER JOIN Pagos p         ON p.IdReserva    = r.IdReserva
GROUP BY h.IdHabitacion, h.Numero, h.Tipo;
GO


------------------------------------------------------------
-- BLOQUE 12: CTEs (8.5)
------------------------------------------------------------

-- 12.1 CTE: ingresos totales por cliente
WITH CTE_IngresosCliente AS (
    SELECT
        c.IdCliente,
        c.Nombre,
        c.Apellidos,
        SUM(p.Monto) AS TotalIngresos
    FROM Clientes c
    INNER JOIN Reservaciones r ON r.IdCliente = c.IdCliente
    INNER JOIN Pagos p         ON p.IdReserva = r.IdReserva
    GROUP BY c.IdCliente, c.Nombre, c.Apellidos
)
SELECT *
FROM CTE_IngresosCliente
ORDER BY TotalIngresos DESC;

-- 12.2 CTE: ocupación de habitaciones por mes
WITH CTE_OcupacionMes AS (
    SELECT
        h.IdHabitacion,
        h.Numero,
        YEAR(r.FechaEntrada)  AS Anio,
        MONTH(r.FechaEntrada) AS Mes,
        COUNT(*)              AS CantReservas
    FROM Habitaciones h
    INNER JOIN Reservaciones r ON r.IdHabitacion = h.IdHabitacion
    GROUP BY h.IdHabitacion, h.Numero, YEAR(r.FechaEntrada), MONTH(r.FechaEntrada)
)
SELECT *
FROM CTE_OcupacionMes
ORDER BY Anio, Mes, Numero;
GO


------------------------------------------------------------
-- BLOQUE 13: BACKUP Y RESTORE (8.6) – DEJADO COMENTADO
-- (para que no dé error por ruta/permisos, pero igual lo muestras)
------------------------------------------------------------

/*
-- 13.1 BACKUP (AJUSTA LA RUTA SEGÚN TU MÁQUINA)
BACKUP DATABASE HotelEstrellaDelValle
TO DISK = 'C:\Backups\HotelEstrellaDelValle.bak'
WITH INIT, NAME = 'Backup Inicial HotelEstrellaDelValle';

-- 13.2 RESTORE (EJEMPLO — NO EJECUTAR SI LA BD ESTÁ EN USO)
-- RESTORE DATABASE HotelEstrellaDelValle
-- FROM DISK = 'C:\Backups\HotelEstrellaDelValle.bak'
-- WITH REPLACE;
*/

------------------------------------------------------------
-- FIN DEL SCRIPT
------------------------------------------------------------
