-- =====================================================
-- SOMAR EXPRESS 2025 - ESTRUCTURA DE BASE DE DATOS
-- =====================================================
-- IMPORTANTE: Ejecutar este script en Supabase SQL Editor
-- Ir a: https://supabase.com > Tu Proyecto > SQL Editor > New Query
-- Copiar y pegar TODO este contenido y dar clic en "Run"
-- =====================================================

-- Habilitar extensiones necesarias
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- TABLA: configuracion_global
-- Almacena variables del sistema (porcentajes, límites)
-- =====================================================
CREATE TABLE configuracion_global (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    clave VARCHAR(100) UNIQUE NOT NULL,
    valor NUMERIC(10, 2) NOT NULL,
    descripcion TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insertar configuración inicial
INSERT INTO configuracion_global (clave, valor, descripcion) VALUES
('porcentaje_rider', 66.66, 'Porcentaje del costo de envío que gana el rider'),
('porcentaje_somar', 33.34, 'Porcentaje del costo de envío que gana Somar Express'),
('limite_guaca', 300.00, 'Límite de efectivo en mano del rider (Lempiras)'),
('propina_rider', 100.00, 'Porcentaje de propina que recibe el rider');

-- =====================================================
-- ENUM: Tipos de Roles
-- =====================================================
CREATE TYPE rol_tipo AS ENUM ('admin', 'despachador', 'rider', 'comercio');
CREATE TYPE estado_rider AS ENUM ('disponible', 'ocupado', 'bloqueado', 'inactivo');
CREATE TYPE tipo_pedido AS ENUM ('compra', 'recolecta');
CREATE TYPE estado_pedido AS ENUM ('pendiente', 'asignado', 'en_camino', 'entregado', 'cancelado');
CREATE TYPE metodo_pago AS ENUM ('efectivo', 'transferencia');
CREATE TYPE estado_transferencia AS ENUM ('pendiente', 'validada', 'rechazada');

-- =====================================================
-- TABLA: perfiles
-- Gestión de usuarios del sistema
-- =====================================================
CREATE TABLE perfiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    auth_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    nombre_completo VARCHAR(255) NOT NULL,
    telefono VARCHAR(20),
    rol rol_tipo NOT NULL DEFAULT 'rider',
    estado estado_rider DEFAULT 'disponible',
    saldo_efectivo NUMERIC(10, 2) DEFAULT 0.00,
    ubicacion_actual GEOMETRY(Point, 4326),
    foto_url TEXT,
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Constraints
    CONSTRAINT check_saldo_positivo CHECK (saldo_efectivo >= 0)
);

-- Índices para perfiles
CREATE INDEX idx_perfiles_rol ON perfiles(rol);
CREATE INDEX idx_perfiles_estado ON perfiles(estado);
CREATE INDEX idx_perfiles_auth_id ON perfiles(auth_id);
CREATE INDEX idx_perfiles_ubicacion ON perfiles USING GIST(ubicacion_actual);

-- =====================================================
-- TABLA: comercios
-- Información de comercios/clientes
-- =====================================================
CREATE TABLE comercios (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(255) NOT NULL,
    telefono VARCHAR(20),
    direccion TEXT NOT NULL,
    ubicacion GEOMETRY(Point, 4326),
    email VARCHAR(255),
    notas TEXT,
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para comercios
CREATE INDEX idx_comercios_ubicacion ON comercios USING GIST(ubicacion);
CREATE INDEX idx_comercios_activo ON comercios(activo);

-- =====================================================
-- TABLA: pedidos
-- Pedidos con cálculo automático de ganancias
-- =====================================================
CREATE TABLE pedidos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    numero_pedido VARCHAR(50) UNIQUE NOT NULL,
    
    -- Tipo y estado
    tipo tipo_pedido NOT NULL DEFAULT 'compra',
    estado estado_pedido NOT NULL DEFAULT 'pendiente',
    
    -- Relaciones
    rider_id UUID REFERENCES perfiles(id) ON DELETE SET NULL,
    comercio_id UUID REFERENCES comercios(id) ON DELETE SET NULL,
    despachador_id UUID REFERENCES perfiles(id) ON DELETE SET NULL,
    
    -- Información del cliente final
    cliente_nombre VARCHAR(255),
    cliente_telefono VARCHAR(20),
    direccion_entrega TEXT NOT NULL,
    ubicacion_entrega GEOMETRY(Point, 4326),
    
    -- Financiero
    costo_envio NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    total_compra NUMERIC(10, 2) DEFAULT 0.00,
    propina NUMERIC(10, 2) DEFAULT 0.00,
    metodo_pago metodo_pago NOT NULL DEFAULT 'efectivo',
    
    -- Campos calculados (se actualizan automáticamente)
    ganancia_rider NUMERIC(10, 2) GENERATED ALWAYS AS (
        (costo_envio * 66.66 / 100) + propina
    ) STORED,
    utilidad_somar NUMERIC(10, 2) GENERATED ALWAYS AS (
        costo_envio * 33.34 / 100
    ) STORED,
    monto_cobrar_rider NUMERIC(10, 2) GENERATED ALWAYS AS (
        CASE 
            WHEN metodo_pago = 'efectivo' THEN total_compra + costo_envio + propina
            ELSE 0.00
        END
    ) STORED,
    
    -- Transferencia
    transfer_status estado_transferencia DEFAULT 'pendiente',
    transfer_url TEXT,
    transfer_validado_por UUID REFERENCES perfiles(id),
    transfer_validado_at TIMESTAMP WITH TIME ZONE,
    
    -- Notas y seguimiento
    notas TEXT,
    foto_pedido_url TEXT,
    
    -- Timestamps
    asignado_at TIMESTAMP WITH TIME ZONE,
    iniciado_at TIMESTAMP WITH TIME ZONE,
    entregado_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Constraints
    CONSTRAINT check_costos_positivos CHECK (
        costo_envio >= 0 AND 
        total_compra >= 0 AND 
        propina >= 0
    )
);

-- Índices para pedidos
CREATE INDEX idx_pedidos_estado ON pedidos(estado);
CREATE INDEX idx_pedidos_rider ON pedidos(rider_id);
CREATE INDEX idx_pedidos_comercio ON pedidos(comercio_id);
CREATE INDEX idx_pedidos_numero ON pedidos(numero_pedido);
CREATE INDEX idx_pedidos_fecha ON pedidos(created_at DESC);
CREATE INDEX idx_pedidos_ubicacion ON pedidos USING GIST(ubicacion_entrega);

-- =====================================================
-- FUNCIÓN: Generar número de pedido automático
-- =====================================================
CREATE OR REPLACE FUNCTION generar_numero_pedido()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.numero_pedido IS NULL OR NEW.numero_pedido = '' THEN
        NEW.numero_pedido := 'SE' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' || LPAD(NEXTVAL('pedidos_seq')::TEXT, 4, '0');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE SEQUENCE IF NOT EXISTS pedidos_seq START 1;

CREATE TRIGGER trigger_generar_numero_pedido
    BEFORE INSERT ON pedidos
    FOR EACH ROW
    EXECUTE FUNCTION generar_numero_pedido();

-- =====================================================
-- FUNCIÓN: Validar límite de guaca del rider
-- =====================================================
CREATE OR REPLACE FUNCTION validar_limite_guaca()
RETURNS TRIGGER AS $$
DECLARE
    limite_guaca NUMERIC(10, 2);
    saldo_actual NUMERIC(10, 2);
BEGIN
    -- Obtener límite configurado
    SELECT valor INTO limite_guaca 
    FROM configuracion_global 
    WHERE clave = 'limite_guaca';
    
    -- Si el pedido es asignado y es en efectivo
    IF NEW.estado = 'asignado' AND NEW.metodo_pago = 'efectivo' THEN
        -- Obtener saldo actual del rider
        SELECT saldo_efectivo INTO saldo_actual 
        FROM perfiles 
        WHERE id = NEW.rider_id;
        
        -- Calcular nuevo saldo proyectado
        IF (saldo_actual + NEW.monto_cobrar_rider) > limite_guaca THEN
            -- Bloquear al rider
            UPDATE perfiles 
            SET estado = 'bloqueado' 
            WHERE id = NEW.rider_id;
            
            RAISE NOTICE 'Rider % bloqueado por exceder límite de guaca', NEW.rider_id;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validar_guaca
    AFTER INSERT OR UPDATE ON pedidos
    FOR EACH ROW
    EXECUTE FUNCTION validar_limite_guaca();

-- =====================================================
-- FUNCIÓN: Actualizar saldo de rider al entregar
-- =====================================================
CREATE OR REPLACE FUNCTION actualizar_saldo_rider()
RETURNS TRIGGER AS $$
BEGIN
    -- Si el pedido se marca como entregado
    IF NEW.estado = 'entregado' AND OLD.estado != 'entregado' THEN
        -- Si fue en efectivo, incrementar saldo
        IF NEW.metodo_pago = 'efectivo' THEN
            UPDATE perfiles 
            SET saldo_efectivo = saldo_efectivo + NEW.monto_cobrar_rider
            WHERE id = NEW.rider_id;
        END IF;
        
        -- Registrar timestamp de entrega
        NEW.entregado_at := NOW();
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_actualizar_saldo
    BEFORE UPDATE ON pedidos
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_saldo_rider();

-- =====================================================
-- FUNCIÓN: Actualizar timestamp updated_at
-- =====================================================
CREATE OR REPLACE FUNCTION actualizar_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Aplicar trigger a todas las tablas
CREATE TRIGGER trigger_perfiles_updated_at
    BEFORE UPDATE ON perfiles
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_updated_at();

CREATE TRIGGER trigger_pedidos_updated_at
    BEFORE UPDATE ON pedidos
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_updated_at();

CREATE TRIGGER trigger_comercios_updated_at
    BEFORE UPDATE ON comercios
    FOR EACH ROW
    EXECUTE FUNCTION actualizar_updated_at();

-- =====================================================
-- TABLA: historial_transferencias
-- Registro de validaciones de transferencias
-- =====================================================
CREATE TABLE historial_transferencias (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    pedido_id UUID REFERENCES pedidos(id) ON DELETE CASCADE,
    estado_anterior estado_transferencia,
    estado_nuevo estado_transferencia NOT NULL,
    validado_por UUID REFERENCES perfiles(id),
    comprobante_url TEXT,
    notas TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_historial_pedido ON historial_transferencias(pedido_id);

-- =====================================================
-- HABILITAR REALTIME EN SUPABASE
-- =====================================================
ALTER PUBLICATION supabase_realtime ADD TABLE pedidos;
ALTER PUBLICATION supabase_realtime ADD TABLE perfiles;
ALTER PUBLICATION supabase_realtime ADD TABLE configuracion_global;

-- =====================================================
-- ROW LEVEL SECURITY (RLS)
-- =====================================================

-- Habilitar RLS
ALTER TABLE perfiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedidos ENABLE ROW LEVEL SECURITY;
ALTER TABLE comercios ENABLE ROW LEVEL SECURITY;
ALTER TABLE configuracion_global ENABLE ROW LEVEL SECURITY;

-- Políticas para perfiles (ejemplo básico - ajustar según necesidad)
CREATE POLICY "Usuarios pueden ver su propio perfil"
    ON perfiles FOR SELECT
    USING (auth.uid() = auth_id);

CREATE POLICY "Despachadores pueden ver todos los perfiles"
    ON perfiles FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM perfiles 
            WHERE auth_id = auth.uid() 
            AND rol IN ('admin', 'despachador')
        )
    );

-- Políticas para pedidos
CREATE POLICY "Despachadores pueden hacer todo en pedidos"
    ON pedidos FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM perfiles 
            WHERE auth_id = auth.uid() 
            AND rol IN ('admin', 'despachador')
        )
    );

CREATE POLICY "Riders pueden ver sus pedidos"
    ON pedidos FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM perfiles 
            WHERE auth_id = auth.uid() 
            AND id = pedidos.rider_id
        )
    );

-- =====================================================
-- VISTA: Resumen de pedidos para dashboard
-- =====================================================
CREATE VIEW vista_pedidos_dashboard AS
SELECT 
    p.id,
    p.numero_pedido,
    p.tipo,
    p.estado,
    p.metodo_pago,
    p.costo_envio,
    p.total_compra,
    p.propina,
    p.ganancia_rider,
    p.utilidad_somar,
    p.monto_cobrar_rider,
    p.transfer_status,
    p.transfer_url,
    p.direccion_entrega,
    p.cliente_nombre,
    p.cliente_telefono,
    p.created_at,
    r.nombre_completo AS rider_nombre,
    r.telefono AS rider_telefono,
    r.saldo_efectivo AS rider_saldo,
    c.nombre AS comercio_nombre,
    d.nombre_completo AS despachador_nombre
FROM pedidos p
LEFT JOIN perfiles r ON p.rider_id = r.id
LEFT JOIN comercios c ON p.comercio_id = c.id
LEFT JOIN perfiles d ON p.despachador_id = d.id;

-- =====================================================
-- DATOS DE PRUEBA (OPCIONAL)
-- =====================================================

-- Insertar usuarios de prueba
INSERT INTO perfiles (nombre_completo, telefono, rol, estado, saldo_efectivo) VALUES
('Juan Pérez - Despachador', '9999-9999', 'despachador', 'disponible', 0),
('Carlos Rider', '8888-8888', 'rider', 'disponible', 150.00),
('María Rider', '7777-7777', 'rider', 'disponible', 50.00);

-- Insertar comercios de prueba
INSERT INTO comercios (nombre, telefono, direccion) VALUES
('Pizza Express', '3333-3333', 'Col. Palmira, Ave. República de Chile'),
('Farmacia del Ahorro', '4444-4444', 'Blvd. Morazán, frente a Mall Multiplaza');

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================
-- 
-- ✅ SIGUIENTE PASO:
-- 1. Ve a Storage en Supabase
-- 2. Crea un bucket llamado "comprobantes"
-- 3. Márcalo como público
-- 
-- =====================================================
