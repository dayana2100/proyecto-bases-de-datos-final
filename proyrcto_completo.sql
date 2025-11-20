CREATE SCHEMA IF NOT EXISTS accesoriosdm;
SET search_path TO accesoriosdm, public;

------------------------------------------------------------
--TABLAS PRINCIPALES 
------------------------------------------------------------

CREATE TABLE IF NOT EXISTS materiales (
  material_id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS categorias (
  categoria_id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS proveedores (
  proveedor_id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  telefono VARCHAR(30),
  email VARCHAR(120)
);

CREATE TABLE IF NOT EXISTS productos (
  producto_id BIGSERIAL PRIMARY KEY,
  sku VARCHAR(40) NOT NULL UNIQUE,
  nombre VARCHAR(150) NOT NULL,
  material_id BIGINT NOT NULL REFERENCES materiales(material_id),
  categoria_id BIGINT NOT NULL REFERENCES categorias(categoria_id),
  proveedor_id BIGINT NOT NULL REFERENCES proveedores(proveedor_id),
  precio NUMERIC(12,2) NOT NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE INDEX IF NOT EXISTS idx_productos_material ON productos(material_id);
CREATE INDEX IF NOT EXISTS idx_productos_categoria ON productos(categoria_id);
CREATE INDEX IF NOT EXISTS idx_productos_proveedor ON productos(proveedor_id);

CREATE TABLE IF NOT EXISTS almacenes (
  almacen_id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  ubicacion VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS inventario (
  almacen_id BIGINT NOT NULL REFERENCES almacenes(almacen_id) ON DELETE CASCADE,
  producto_id BIGINT NOT NULL REFERENCES productos(producto_id) ON DELETE CASCADE,
  cantidad INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (almacen_id, producto_id)
);

CREATE TABLE IF NOT EXISTS clientes (
  cliente_id BIGSERIAL PRIMARY KEY,
  nombre_completo VARCHAR(150) NOT NULL,
  telefono VARCHAR(30),
  email VARCHAR(120)
);

CREATE TABLE IF NOT EXISTS ventas (
  venta_id BIGSERIAL PRIMARY KEY,
  cliente_id BIGINT NOT NULL REFERENCES clientes(cliente_id),
  almacen_id BIGINT NOT NULL REFERENCES almacenes(almacen_id),
  fecha_venta TIMESTAMP NOT NULL DEFAULT NOW(),
  estado VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
  total NUMERIC(14,2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_ventas_cliente ON ventas(cliente_id);
CREATE INDEX IF NOT EXISTS idx_ventas_almacen ON ventas(almacen_id);

CREATE TABLE IF NOT EXISTS detalle_ventas (
  detalle_id BIGSERIAL PRIMARY KEY,
  venta_id BIGINT NOT NULL REFERENCES ventas(venta_id) ON DELETE CASCADE,
  producto_id BIGINT NOT NULL REFERENCES productos(producto_id),
  cantidad INTEGER NOT NULL,
  precio_unitario NUMERIC(12,2) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_detalle_venta ON detalle_ventas(venta_id);
CREATE INDEX IF NOT EXISTS idx_detalle_producto ON detalle_ventas(producto_id);

CREATE TABLE IF NOT EXISTS pagos (
  pago_id BIGSERIAL PRIMARY KEY,
  venta_id BIGINT NOT NULL REFERENCES ventas(venta_id) ON DELETE CASCADE,
  monto NUMERIC(14,2) NOT NULL,
  metodo VARCHAR(30) NOT NULL,
  pagado_en TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_pagos_venta ON pagos(venta_id);

------------------------------------------------------------
--TABLAS DE SEGURIDAD
------------------------------------------------------------

CREATE TABLE IF NOT EXISTS roles (
  rol_id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE,
  descripcion VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS permisos (
  permiso_id BIGSERIAL PRIMARY KEY,
  codigo VARCHAR(80) NOT NULL UNIQUE,
  descripcion VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS usuarios (
  usuario_id BIGSERIAL PRIMARY KEY,
  usuario VARCHAR(50) NOT NULL UNIQUE,
  nombre_completo VARCHAR(120) NOT NULL,
  email VARCHAR(120) UNIQUE,
  clave VARCHAR(100) NOT NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  creado_en TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS usuario_roles (
  usuario_id BIGINT NOT NULL REFERENCES usuarios(usuario_id) ON DELETE CASCADE,
  rol_id BIGINT NOT NULL REFERENCES roles(rol_id) ON DELETE CASCADE,
  asignado_en TIMESTAMP NOT NULL DEFAULT NOW(),
  PRIMARY KEY (usuario_id, rol_id)
);

CREATE TABLE IF NOT EXISTS rol_permisos (
  rol_id BIGINT NOT NULL REFERENCES roles(rol_id) ON DELETE CASCADE,
  permiso_id BIGINT NOT NULL REFERENCES permisos(permiso_id) ON DELETE CASCADE,
  PRIMARY KEY (rol_id, permiso_id)
);

CREATE TABLE IF NOT EXISTS sesiones (
  sesion_id BIGSERIAL PRIMARY KEY,
  usuario_id BIGINT NOT NULL REFERENCES usuarios(usuario_id) ON DELETE CASCADE,
  creado_en TIMESTAMP NOT NULL DEFAULT NOW(),
  expira_en TIMESTAMP,
  valida BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE INDEX IF NOT EXISTS idx_sesiones_usuario ON sesiones(usuario_id);

CREATE TABLE IF NOT EXISTS auditoria_login (
  auditoria_id BIGSERIAL PRIMARY KEY,
  usuario_id BIGINT REFERENCES usuarios(usuario_id) ON DELETE SET NULL,
  login_en TIMESTAMP NOT NULL DEFAULT NOW(),
  exito BOOLEAN NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_audit_usuario ON auditoria_login(usuario_id);

CREATE TABLE IF NOT EXISTS tokens_recuperacion (
  token_id BIGSERIAL PRIMARY KEY,
  usuario_id BIGINT NOT NULL REFERENCES usuarios(usuario_id) ON DELETE CASCADE,
  token VARCHAR(120) NOT NULL UNIQUE,
  creado_en TIMESTAMP NOT NULL DEFAULT NOW(),
  usado_en TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_tokens_usuario ON tokens_recuperacion(usuario_id);

------------------------------------------------------------
--INSERTS PRINCIPALES
------------------------------------------------------------

INSERT INTO accesoriosdm.materiales (nombre) VALUES
 ('Acero inoxidable 316L'), ('Acero quirúrgico'), ('Rodio'), ('Oro laminado 18K'),
 ('Oro laminado 14K'), ('Chapa de oro'), ('Plata 925'), ('Baño de plata'),
 ('Titanio'), ('Cobre'), ('Latón'), ('Aleación de zinc'), ('Cuero'),
 ('Silicona'), ('Textil elástico'), ('Nácar'), ('Cristal'),
 ('Perlas cultivadas'), ('Madera'), ('Acrílico');

INSERT INTO accesoriosdm.categorias (nombre) VALUES
 ('Collares'), ('Pulseras'), ('Aretes'), ('Anillos'), ('Cadenas'),
 ('Dijes'), ('Tobilleras'), ('Piercings'), ('Sets de joyería'),
 ('Broches'), ('Argollas'), ('Charms'), ('Chokers'),
 ('Accesorios para cabello'), ('Estuches'), ('Limpieza y cuidado'),
 ('Relojes'), ('Llaveros'), ('Diademas'), ('Pinzas');

INSERT INTO accesoriosdm.proveedores (nombre, telefono, email) VALUES
 ('Joyas Andinas S.A.S','3001110001','contacto@joyasandinas.co'),
 ('Brillo Urbano Ltda','3001110002','ventas@brillourbano.com'),
 ('Plata Fina Bogotá','3001110003','info@platafina.co'),
 ('OroLaminado Express','3001110004','hola@orolaminado.com'),
 ('Acero316 Importaciones','3001110005','ventas@acero316.com'),
 ('Rodio & Co','3001110006','soporte@rodioandco.com'),
 ('Charms Factory','3001110007','ventas@charmsfactory.com'),
 ('Accesorios del Norte','3001110008','contacto@accnorte.co'),
 ('Titanio Medical','3001110009','ventas@titanio-med.com'),
 ('CueroArte','3001110010','ventas@cueroarte.co'),
 ('Perlas del Pacífico','3001110011','contacto@perlaspacifico.co'),
 ('Zinc & Latón SA','3001110012','info@zinclaton.com'),
 ('Cristal Europeo','3001110013','ventas@cristaleu.com'),
 ('Acrylux','3001110014','soporte@acrylux.co'),
 ('Nácar House','3001110015','ventas@nacarhouse.com'),
 ('Siliflex','3001110016','ventas@siliflex.co'),
 ('Textil Accesorios','3001110017','contacto@textilacc.co'),
 ('Box&Case','3001110018','ventas@boxncase.com'),
 ('CareKit','3001110019','ventas@carekit.co'),
 ('HairGems','3001110020','ventas@hairgems.co');

INSERT INTO accesoriosdm.almacenes (nombre,ubicacion) VALUES
 ('Bodega Central','Zona Industrial'),
 ('Tienda Centro','Calle 10 #5-30 – Centro'),
 ('Tienda Norte','Av. 19 #120-15 – Norte'),
 ('Tienda Sur','Cra 30 #45-12 – Sur'),
 ('Tienda Online','www.accesoriosdm.com'),
 ('Punto Express 01','CC A – Local K1'),
 ('Punto Express 02','CC A – Local K2'),
 ('Punto Express 03','CC A – Local K3'),
 ('Punto Express 04','CC B – Local 101'),
 ('Punto Express 05','CC B – Local 102'),
 ('Punto Express 06','CC B – Local 103'),
 ('Punto Express 07','Estación Norte – Módulo 7'),
 ('Punto Express 08','Estación Norte – Módulo 8'),
 ('Punto Express 09','Estación Norte – Módulo 9'),
 ('Punto Express 10','Plaza Sur – Isla 10'),
 ('Punto Express 11','Plaza Sur – Isla 11'),
 ('Punto Express 12','Plaza Sur – Isla 12'),
 ('Punto Express 13','Pasaje Central – Local 13'),
 ('Punto Express 14','Pasaje Central – Local 14'),
 ('Punto Express 15','Pasaje Central – Local 15');

INSERT INTO accesoriosdm.clientes (nombre_completo,telefono,email) VALUES
 ('María Fernanda López','3115551001','maria.lopez@mail.com'),
 ('Juan Camilo Pérez','3115551002','juan.perez@mail.com'),
 ('Laura Gómez','3115551003','laura.gomez@mail.com'),
 ('Andrés Rodríguez','3115551004','andres.rod@mail.com'),
 ('Sofía Martínez','3115551005','sofia.mtz@mail.com'),
 ('Carlos Ramírez','3115551006','carlos.rz@mail.com'),
 ('Valentina Torres','3115551007','valen.torres@mail.com'),
 ('Sebastián Díaz','3115551008','sebastian.dz@mail.com'),
 ('Camila Herrera','3115551009','camila.herrera@mail.com'),
 ('Felipe Castro','3115551010','felipe.castro@mail.com'),
 ('Daniela Rojas','3115551011','daniela.rojas@mail.com'),
 ('David Jiménez','3115551012','david.jimenez@mail.com'),
 ('Paula Sánchez','3115551013','paula.sanchez@mail.com'),
 ('Nicolás Vargas','3115551014','nicolas.vargas@mail.com'),
 ('Tatiana Morales','3115551015','tatiana.morales@mail.com'),
 ('Julián Navarro','3115551016','julian.navarro@mail.com'),
 ('Carolina Pineda','3115551017','carolina.pineda@mail.com'),
 ('Mateo Cabrera','3115551018','mateo.cabrera@mail.com'),
 ('Luisa Castillo','3115551019','luisa.castillo@mail.com'),
 ('Santiago Peña','3115551020','santiago.pena@mail.com');

WITH mat AS (
  SELECT material_id, nombre FROM accesoriosdm.materiales
),
cat AS (
  SELECT categoria_id, nombre FROM accesoriosdm.categorias
),
prov AS (
  SELECT proveedor_id, nombre FROM accesoriosdm.proveedores
),
src AS (
  VALUES
    ('ACC-COL-0001','Collar eslabones 316L','Acero inoxidable 316L','Collares','Acero316 Importaciones',59.90,TRUE),
    ('ACC-CHK-0001','Choker cuero clásico','Cuero','Chokers','CueroArte',34.90,TRUE),
    ('ACC-COL-0002','Collar baño oro 18K corazón','Oro laminado 18K','Collares','OroLaminado Express',89.00,TRUE),
    ('ACC-PUL-0001','Pulsera rodinada minimal','Rodio','Pulseras','Rodio & Co',42.50,TRUE),
    ('ACC-PUL-0002','Pulsera cuero doble vuelta','Cuero','Pulseras','CueroArte',29.90,TRUE),
    ('ACC-PUL-0003','Pulsera perlas cultivadas','Perlas cultivadas','Pulseras','Perlas del Pacífico',120.00,TRUE),
    ('ACC-ARE-0001','Aretes plata 925 lágrima','Plata 925','Aretes','Plata Fina Bogotá',65.00,TRUE),
    ('ACC-ARE-0002','Aretes acero quirúrgico','Acero quirúrgico','Aretes','Acero316 Importaciones',25.00,TRUE),
    ('ACC-PIE-0001','Piercing titanio recto','Titanio','Piercings','Titanio Medical',39.00,TRUE),
    ('ACC-ANI-0001','Anillo chapa oro zirconias','Chapa de oro','Anillos','OroLaminado Express',75.00,TRUE),
    ('ACC-ANI-0002','Anillo plata 925 ajustable','Plata 925','Anillos','Plata Fina Bogotá',82.00,TRUE),
    ('ACC-CAD-0001','Cadena fina 316L 45cm','Acero inoxidable 316L','Cadenas','Acero316 Importaciones',22.00,TRUE),
    ('ACC-DIJ-0001','Dije corazón nácar','Nácar','Dijes','Nácar House',19.90,TRUE),
    ('ACC-TOB-0001','Tobillera cristal multicolor','Cristal','Tobilleras','Cristal Europeo',28.00,TRUE),
    ('ACC-CHA-0001','Charm letra inicial latón','Latón','Charms','Charms Factory',12.50,TRUE),
    ('ACC-SET-0001','Set collar+aretes plata','Baño de plata','Sets de joyería','Brillo Urbano Ltda',110.00,TRUE),
    ('ACC-HAR-0001','Diadema acrílico perlas','Acrílico','Diademas','HairGems',18.00,TRUE),
    ('ACC-EST-0001','Estuche rígido para joyas','Acrílico','Estuches','Box&Case',24.90,TRUE),
    ('ACC-LIM-0001','Kit limpieza paño','Textil elástico','Limpieza y cuidado','CareKit',15.00,TRUE),
    ('ACC-LLA-0001','Llavero acero 316L','Acero inoxidable 316L','Llaveros','Acero316 Importaciones',16.00,TRUE),
    ('ACC-CAB-0001','Pinza cabello acrílica XL','Acrílico','Accesorios para cabello','HairGems',9.50,TRUE),
    ('ACC-BRO-0001','Broche nácar floral','Nácar','Broches','Nácar House',14.00,TRUE),
    ('ACC-ARG-0001','Argollas plata 925 medianas','Plata 925','Argollas','Plata Fina Bogotá',70.00,TRUE)
)
INSERT INTO accesoriosdm.productos (sku,nombre,material_id,categoria_id,proveedor_id,precio,activo)
SELECT 
  s.column1 AS sku,
  s.column2 AS nombre,
  m.material_id,
  c.categoria_id,
  p.proveedor_id,
  s.column6 AS precio,
  s.column7 AS activo
FROM src s
JOIN mat m ON m.nombre = s.column3
JOIN cat c ON c.nombre = s.column4
JOIN prov p ON p.nombre = s.column5
ON CONFLICT (sku) DO NOTHING;

------------------------------------------------------------
-- INSERTS DE SEGURIDAD
------------------------------------------------------------

INSERT INTO accesoriosdm.roles (nombre,descripcion) VALUES
 ('admin','Administración total del sistema'),
 ('vendedor','Puede crear ventas y pagos'),
 ('consulta','Lectura de catálogos y reportes');

INSERT INTO accesoriosdm.permisos (codigo,descripcion) VALUES
 ('CATALOGO_LEER','Leer productos, materiales y categorías'),
 ('CATALOGO_EDIT','Crear/editar productos y catálogos'),
 ('VENTA_CREAR','Crear ventas y su detalle'),
 ('VENTA_PAGAR','Registrar pagos'),
 ('REPORTE_VER','Ver reportes básicos');

INSERT INTO accesoriosdm.rol_permisos (rol_id,permiso_id)
SELECT r.rol_id,p.permiso_id
FROM accesoriosdm.roles r
JOIN accesoriosdm.permisos p ON (
    (r.nombre='admin') OR
    (r.nombre='vendedor' AND p.codigo IN ('CATALOGO_LEER','VENTA_CREAR','VENTA_PAGAR','REPORTE_VER')) OR
    (r.nombre='consulta' AND p.codigo IN ('CATALOGO_LEER','REPORTE_VER'))
);

INSERT INTO accesoriosdm.usuarios (usuario,nombre_completo,email,clave)
VALUES 
 ('admin','Administrador AccesoriosDM','admin@accesoriosdm.local','demo'),
 ('consulta1','Consulta Demo','consulta1@accesoriosdm.local','demo'),
 ('vendedor1','Vendedor Demo','vendedor1@accesoriosdm.local','demo')
ON CONFLICT (usuario) DO NOTHING;

INSERT INTO accesoriosdm.usuario_roles (usuario_id,rol_id)
SELECT u.usuario_id,r.rol_id
FROM (VALUES
 ('admin','admin'),
 ('consulta1','consulta'),
 ('vendedor1','vendedor')
) AS map(usuario,rol)
JOIN accesoriosdm.usuarios u ON u.usuario=map.usuario
JOIN accesoriosdm.roles r    ON r.nombre=map.rol;

INSERT INTO accesoriosdm.auditoria_login (usuario_id,exito)
SELECT u.usuario_id,TRUE
FROM accesoriosdm.usuarios u
WHERE u.usuario IN ('admin','consulta1','vendedor1')
AND NOT EXISTS (
  SELECT 1 FROM accesoriosdm.auditoria_login al
  WHERE al.usuario_id=u.usuario_id AND al.exito=TRUE
);

INSERT INTO accesoriosdm.sesiones (usuario_id,expira_en,valida)
SELECT u.usuario_id, NOW() + INTERVAL '8 hours', TRUE
FROM accesoriosdm.usuarios u
WHERE u.usuario IN ('admin','consulta1','vendedor1')
AND NOT EXISTS (
  SELECT 1 FROM accesoriosdm.sesiones s
  WHERE s.usuario_id=u.usuario_id
  AND s.valida=TRUE
  AND s.expira_en>NOW()
);

------------------------------------------------------------
--CONSTRAINTS DE VALIDACIÓN
------------------------------------------------------------

DO $$
BEGIN
  IF NOT EXISTS (
      SELECT 1 FROM pg_constraint 
      WHERE conname='chk_pagos_monto_positivo'
  ) THEN
    ALTER TABLE accesoriosdm.pagos 
      ADD CONSTRAINT chk_pagos_monto_positivo CHECK (monto > 0);
  END IF;

  IF NOT EXISTS (
      SELECT 1 FROM pg_constraint 
      WHERE conname='chk_detalle_cantidad_positiva'
  ) THEN
    ALTER TABLE accesoriosdm.detalle_ventas 
      ADD CONSTRAINT chk_detalle_cantidad_positiva CHECK (cantidad > 0);
  END IF;

  IF NOT EXISTS (
      SELECT 1 FROM pg_constraint 
      WHERE conname='chk_detalle_precio_positivo'
  ) THEN
    ALTER TABLE accesoriosdm.detalle_ventas 
      ADD CONSTRAINT chk_detalle_precio_positivo CHECK (precio_unitario > 0);
  END IF;
END $$;

------------------------------------------------------------
-- FUNCIONES
------------------------------------------------------------
-- FUNCIÓN PARA CALCULAR STOCK TOTAL POR PRODUCTO
CREATE OR REPLACE FUNCTION accesoriosdm.fn_stock_total_producto(
  p_producto_id BIGINT
)
RETURNS INTEGER AS $$
DECLARE
  v_stock INTEGER;
BEGIN
  SELECT COALESCE(SUM(cantidad),0)
  INTO v_stock
  FROM accesoriosdm.inventario
  WHERE producto_id = p_producto_id;

  RETURN v_stock;
END;
$$ LANGUAGE plpgsql;

-- FUNCIÓN PARA CALCULAR PRECIO FINAL CON DESCUENTO
CREATE OR REPLACE FUNCTION accesoriosdm.fn_precio_con_descuento(
  p_producto_id BIGINT,
  p_porcentaje NUMERIC
)
RETURNS NUMERIC AS $$
DECLARE 
  v_precio NUMERIC(12,2);
BEGIN
  SELECT precio
  INTO v_precio
  FROM accesoriosdm.productos
  WHERE producto_id = p_producto_id;

  IF v_precio IS NULL THEN
    RETURN NULL;
  END IF;

  RETURN ROUND(v_precio * (1 - (p_porcentaje/100.0)), 2);
END;
$$ LANGUAGE plpgsql;

------------------------------------------------------------
-- CONSULTAS DE VERIFICACIÓN
------------------------------------------------------------

SELECT * FROM accesoriosdm.usuarios 
WHERE usuario IN ('admin','vendedor1','consulta1');

SELECT u.usuario, r.nombre AS rol
FROM accesoriosdm.usuario_roles ur
JOIN accesoriosdm.usuarios u ON u.usuario_id = ur.usuario_id
JOIN accesoriosdm.roles r ON r.rol_id = ur.rol_id
ORDER BY u.usuario, r.nombre;

SELECT s.*
FROM accesoriosdm.sesiones s
JOIN accesoriosdm.usuarios u ON u.usuario_id = s.usuario_id
WHERE u.usuario IN ('admin','consulta1','vendedor1')
ORDER BY s.creado_en DESC;

SELECT al.*
FROM accesoriosdm.auditoria_login al
JOIN accesoriosdm.usuarios u ON u.usuario_id = al.usuario_id
WHERE u.usuario IN ('admin','consulta1','vendedor1')
ORDER BY al.login_en DESC;

SELECT r.nombre AS rol, COUNT(*) AS cant_permisos
FROM accesoriosdm.rol_permisos rp
JOIN accesoriosdm.roles r ON r.rol_id = rp.rol_id
GROUP BY r.nombre
ORDER BY r.nombre;

SELECT u.usuario, COUNT(*) AS intentos_login
FROM accesoriosdm.auditoria_login al
JOIN accesoriosdm.usuarios u ON u.usuario_id = al.usuario_id
WHERE u.usuario IN ('admin','consulta1','vendedor1')
GROUP BY u.usuario
ORDER BY u.usuario;
--------------------------------------------------------------
--proceso de venta ----------------
---------------------------------------------------------------
select *
from accesoriosdm.ventas
order by venta_id DESC
LIMIT 1;

SELECT *
FROM accesoriosdm.pagos
WHERE venta_id = 86;

DELETE FROM accesoriosdm.pagos
WHERE venta_id = 86;

INSERT INTO accesoriosdm.pagos (venta_id, monto, metodo, pagado_en)
VALUES (86, 110.00, 'EFECTIVO', NOW());

------------------------------------------------------------
-- FUNCIÓN DEL TRIGGER: ACTUALIZAR ESTADO DE LA VENTA
------------------------------------------------------------

CREATE OR REPLACE FUNCTION accesoriosdm.trg_pagos_actualiza_estado()
RETURNS TRIGGER AS $$
DECLARE
  v_venta_id BIGINT;
  v_total NUMERIC(14,2);
  v_pagado NUMERIC(14,2);
BEGIN
  -- Detecta si es DELETE, INSERT o UPDATE
  v_venta_id := CASE 
                  WHEN TG_OP = 'DELETE' THEN OLD.venta_id
                  ELSE NEW.venta_id
                END;

  SELECT total INTO v_total 
  FROM accesoriosdm.ventas 
  WHERE venta_id = v_venta_id;

  SELECT COALESCE(SUM(monto),0)::NUMERIC 
  INTO v_pagado
  FROM accesoriosdm.pagos 
  WHERE venta_id = v_venta_id;

  UPDATE accesoriosdm.ventas
  SET estado = CASE 
                 WHEN v_total > 0 AND v_pagado >= v_total THEN 'PAGADA'
                 ELSE 'PENDIENTE'
               END
  WHERE venta_id = v_venta_id;

  RETURN NULL;
END $$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_pagos_estado ON accesoriosdm.pagos;

CREATE TRIGGER trg_pagos_estado
AFTER INSERT OR UPDATE OR DELETE ON accesoriosdm.pagos
FOR EACH ROW
EXECUTE FUNCTION accesoriosdm.trg_pagos_actualiza_estado();

------------------------------------------------------------
-- PROCEDIMIENTO: REGISTRAR VENTA SIMPLE
------------------------------------------------------------

CREATE OR REPLACE PROCEDURE accesoriosdm.registrar_venta_simple(
  IN p_cliente_id BIGINT,
  IN p_almacen_id BIGINT,
  IN p_producto_id BIGINT,
  IN p_cantidad INTEGER
)
LANGUAGE plpgsql AS $$
DECLARE
  v_venta_id BIGINT;
  v_precio NUMERIC(12,2);
BEGIN
  INSERT INTO accesoriosdm.ventas (cliente_id,almacen_id,fecha_venta,estado,total)
  VALUES (p_cliente_id,p_almacen_id,NOW(),'PENDIENTE',0)
  RETURNING venta_id INTO v_venta_id;

  SELECT precio INTO v_precio 
  FROM accesoriosdm.productos 
  WHERE producto_id = p_producto_id;

  INSERT INTO accesoriosdm.detalle_ventas (venta_id,producto_id,cantidad,precio_unitario)
  VALUES (v_venta_id,p_producto_id,p_cantidad,v_precio);

  UPDATE accesoriosdm.ventas v
  SET total = x.suma
  FROM (
    SELECT venta_id, SUM(cantidad*precio_unitario)::NUMERIC AS suma
    FROM accesoriosdm.detalle_ventas 
    WHERE venta_id = v_venta_id
    GROUP BY venta_id
  ) x
  WHERE v.venta_id = x.venta_id;
END $$;

------------------------------------------------------------
-- PROCEDIMIENTO: eliminar venta completa
------------------------------------------------------------

CREATE OR REPLACE PROCEDURE accesoriosdm.eliminar_venta_completa(
  IN p_venta_id BIGINT
)
LANGUAGE plpgsql AS $$
DECLARE
  v_existe BIGINT;
BEGIN
  SELECT venta_id INTO v_existe
  FROM accesoriosdm.ventas
  WHERE venta_id = p_venta_id;

  IF v_existe IS NULL THEN
    RAISE NOTICE 'La venta con ID % no existe. No se eliminó nada.', p_venta_id;
    RETURN;
  END IF;

  DELETE FROM accesoriosdm.ventas
  WHERE venta_id = p_venta_id;

  RAISE NOTICE 'Venta % eliminada correctamente (incluye pagos y detalles).', p_venta_id;
END $$;

------------------------------------------------------------
-- PRUEBA DEL PROCEDIMIENTO registrar venta
------------------------------------------------------------

CALL accesoriosdm.registrar_venta_simple(3,2,10,5);

SELECT * FROM accesoriosdm.ventas ORDER BY venta_id DESC LIMIT 1;

SELECT * FROM accesoriosdm.detalle_ventas 
WHERE venta_id = (SELECT MAX(venta_id) FROM accesoriosdm.ventas);

INSERT INTO accesoriosdm.pagos (venta_id,monto,metodo,pagado_en)
SELECT venta_id,total,'EFECTIVO',NOW()
FROM accesoriosdm.ventas
ORDER BY venta_id DESC LIMIT 1;

------------------------------------------------------------
-- PRUEBA DEL PROCEDIMIENTO eliminar venta
------------------------------------------------------------

CALL accesoriosdm.eliminar_venta_completa(10);

SELECT * FROM accesoriosdm.ventas WHERE venta_id = 10;
SELECT * FROM accesoriosdm.detalle_ventas WHERE venta_id = 10;
SELECT * FROM accesoriosdm.pagos WHERE venta_id = 10;