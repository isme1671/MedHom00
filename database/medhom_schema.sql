-- =====================================================================
-- MedHom - Script de creación de la base de datos (MySQL 8.x)
-- Seminario de Proyecto II · ISW-411 · Semana 4
-- Ejecutar completo en MySQL Workbench (File > Open SQL Script > Ejecutar)
-- Es re-ejecutable: elimina y vuelve a crear la base de datos.
-- =====================================================================

DROP DATABASE IF EXISTS medhom;
CREATE DATABASE medhom CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE medhom;

-- ---------------------------------------------------------------------
-- 1. ROLES
-- ---------------------------------------------------------------------
CREATE TABLE roles (
    id_rol        INT          NOT NULL AUTO_INCREMENT,
    nombre        VARCHAR(30)  NOT NULL,
    descripcion   VARCHAR(150) NULL,
    PRIMARY KEY (id_rol),
    UNIQUE KEY uq_roles_nombre (nombre)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. USUARIOS
-- ---------------------------------------------------------------------
CREATE TABLE usuarios (
    id_usuario      INT          NOT NULL AUTO_INCREMENT,
    id_rol          INT          NOT NULL,
    correo          VARCHAR(120) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    activo          TINYINT(1)   NOT NULL DEFAULT 1,
    fecha_creacion  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_usuario),
    UNIQUE KEY uq_usuarios_correo (correo),
    CONSTRAINT fk_usuarios_roles FOREIGN KEY (id_rol) REFERENCES roles (id_rol)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. PACIENTES
-- ---------------------------------------------------------------------
CREATE TABLE pacientes (
    id_paciente       INT          NOT NULL AUTO_INCREMENT,
    cedula            VARCHAR(13)  NOT NULL,
    nombres           VARCHAR(80)  NOT NULL,
    apellidos         VARCHAR(80)  NOT NULL,
    fecha_nacimiento  DATE         NOT NULL,
    sexo              CHAR(1)      NULL,
    telefono          VARCHAR(20)  NOT NULL,
    correo            VARCHAR(120) NULL,
    direccion         VARCHAR(200) NULL,
    activo            TINYINT(1)   NOT NULL DEFAULT 1,
    fecha_registro    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_paciente),
    UNIQUE KEY uq_pacientes_cedula (cedula),
    CONSTRAINT ck_pacientes_sexo CHECK (sexo IN ('M','F') OR sexo IS NULL)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. ESPECIALIDADES
-- ---------------------------------------------------------------------
CREATE TABLE especialidades (
    id_especialidad  INT          NOT NULL AUTO_INCREMENT,
    nombre           VARCHAR(80)  NOT NULL,
    descripcion      VARCHAR(200) NULL,
    PRIMARY KEY (id_especialidad),
    UNIQUE KEY uq_especialidades_nombre (nombre)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. MEDICOS (1:1 con usuarios, N:1 con especialidades)
-- ---------------------------------------------------------------------
CREATE TABLE medicos (
    id_medico        INT          NOT NULL AUTO_INCREMENT,
    id_usuario       INT          NOT NULL,
    id_especialidad  INT          NOT NULL,
    nombres          VARCHAR(80)  NOT NULL,
    apellidos        VARCHAR(80)  NOT NULL,
    exequatur        VARCHAR(20)  NOT NULL,
    telefono         VARCHAR(20)  NULL,
    activo           TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id_medico),
    UNIQUE KEY uq_medicos_usuario (id_usuario),
    UNIQUE KEY uq_medicos_exequatur (exequatur),
    CONSTRAINT fk_medicos_usuarios        FOREIGN KEY (id_usuario)      REFERENCES usuarios (id_usuario),
    CONSTRAINT fk_medicos_especialidades  FOREIGN KEY (id_especialidad) REFERENCES especialidades (id_especialidad)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. EMPLEADOS (vínculo opcional con un usuario del sistema)
-- ---------------------------------------------------------------------
CREATE TABLE empleados (
    id_empleado    INT          NOT NULL AUTO_INCREMENT,
    id_usuario     INT          NULL,
    cedula         VARCHAR(13)  NOT NULL,
    nombres        VARCHAR(80)  NOT NULL,
    apellidos      VARCHAR(80)  NOT NULL,
    cargo          VARCHAR(60)  NOT NULL,
    telefono       VARCHAR(20)  NULL,
    fecha_ingreso  DATE         NOT NULL,
    activo         TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id_empleado),
    UNIQUE KEY uq_empleados_cedula (cedula),
    UNIQUE KEY uq_empleados_usuario (id_usuario),
    CONSTRAINT fk_empleados_usuarios FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. CITAS
-- Un médico no puede tener dos citas a la misma fecha y hora (HU-14).
-- ---------------------------------------------------------------------
CREATE TABLE citas (
    id_cita              INT          NOT NULL AUTO_INCREMENT,
    id_paciente          INT          NOT NULL,
    id_medico            INT          NOT NULL,
    id_usuario_registra  INT          NOT NULL,
    fecha_hora           DATETIME     NOT NULL,
    motivo               VARCHAR(200) NULL,
    estado               ENUM('Programada','Atendida','Cancelada') NOT NULL DEFAULT 'Programada',
    fecha_creacion       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_cita),
    UNIQUE KEY uq_citas_medico_fecha (id_medico, fecha_hora),
    KEY ix_citas_paciente (id_paciente),
    CONSTRAINT fk_citas_pacientes FOREIGN KEY (id_paciente)         REFERENCES pacientes (id_paciente),
    CONSTRAINT fk_citas_medicos   FOREIGN KEY (id_medico)           REFERENCES medicos (id_medico),
    CONSTRAINT fk_citas_usuarios  FOREIGN KEY (id_usuario_registra) REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. HISTORIAS_CLINICAS (una consulta registrada por cita atendida)
-- El paciente y el médico se obtienen a través de la cita (3FN).
-- ---------------------------------------------------------------------
CREATE TABLE historias_clinicas (
    id_historia      INT           NOT NULL AUTO_INCREMENT,
    id_cita          INT           NOT NULL,
    motivo_consulta  VARCHAR(200)  NOT NULL,
    diagnostico      VARCHAR(500)  NOT NULL,
    tratamiento      VARCHAR(500)  NULL,
    notas            TEXT          NULL,
    fecha_registro   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion DATETIME    NULL,
    PRIMARY KEY (id_historia),
    UNIQUE KEY uq_historias_cita (id_cita),
    CONSTRAINT fk_historias_citas FOREIGN KEY (id_cita) REFERENCES citas (id_cita)
) ENGINE=InnoDB;

-- =====================================================================
-- DATOS DE PRUEBA (mínimo 3 registros por tabla)
-- Las contraseñas son marcadores de demostración, NO hashes reales.
-- Los hashes reales los genera ASP.NET Core Identity (historia T-02).
-- =====================================================================

INSERT INTO roles (nombre, descripcion) VALUES
 ('Administrador', 'Gestiona usuarios, médicos, empleados y catálogos'),
 ('Recepcion',     'Registra pacientes y agenda citas'),
 ('Medico',        'Atiende citas y registra historias clínicas');

INSERT INTO usuarios (id_rol, correo, password_hash) VALUES
 (1, 'admin@medhom.test',        'HASH_DEMO_ADMIN'),
 (2, 'recepcion@medhom.test',    'HASH_DEMO_RECEPCION'),
 (3, 'laura.perez@medhom.test',  'HASH_DEMO_MEDICO1'),
 (3, 'carlos.diaz@medhom.test',  'HASH_DEMO_MEDICO2'),
 (3, 'ana.santos@medhom.test',   'HASH_DEMO_MEDICO3');

INSERT INTO pacientes (cedula, nombres, apellidos, fecha_nacimiento, sexo, telefono, correo, direccion) VALUES
 ('001-0000001-1', 'María',  'Rodríguez Gómez', '1990-04-12', 'F', '809-555-0101', 'maria.rodriguez@correo.test', 'Calle 5 #12, Santiago'),
 ('001-0000002-2', 'Juan',   'Martínez Peña',   '1985-09-30', 'M', '809-555-0102', 'juan.martinez@correo.test',   'Av. Circunvalación #45, Santiago'),
 ('001-0000003-3', 'Rosa',   'Núñez Taveras',   '2001-01-22', 'F', '829-555-0103', NULL,                          'Los Jardines #8, Santiago'),
 ('001-0000004-4', 'Pedro',  'Almonte Reyes',   '1972-11-05', 'M', '849-555-0104', 'pedro.almonte@correo.test',   'Reparto Universitario #3, Santiago');

INSERT INTO especialidades (nombre, descripcion) VALUES
 ('Medicina General', 'Atención primaria y consulta general'),
 ('Pediatría',        'Atención médica de niños y adolescentes'),
 ('Cardiología',      'Diagnóstico y tratamiento del corazón');

INSERT INTO medicos (id_usuario, id_especialidad, nombres, apellidos, exequatur, telefono) VALUES
 (3, 1, 'Laura',  'Pérez Linares',  'EXQ-10001', '809-555-0201'),
 (4, 2, 'Carlos', 'Díaz Ramírez',   'EXQ-10002', '809-555-0202'),
 (5, 3, 'Ana',    'Santos Vargas',  'EXQ-10003', '809-555-0203');

INSERT INTO empleados (id_usuario, cedula, nombres, apellidos, cargo, telefono, fecha_ingreso) VALUES
 (1,    '001-0100001-1', 'Sofía',  'Alvarado Cruz',  'Administradora del sistema', '809-555-0301', '2025-01-10'),
 (2,    '001-0100002-2', 'Marta',  'Jiménez Polanco','Recepcionista',             '809-555-0302', '2025-03-01'),
 (NULL, '001-0100003-3', 'Luis',   'Cabrera Mena',   'Personal de limpieza',      NULL,           '2025-06-15');

INSERT INTO citas (id_paciente, id_medico, id_usuario_registra, fecha_hora, motivo, estado) VALUES
 (1, 1, 2, '2026-12-14 09:00:00', 'Chequeo general',               'Atendida'),
 (2, 3, 2, '2026-12-15 10:30:00', 'Dolor en el pecho',             'Atendida'),
 (3, 2, 2, '2026-12-16 08:00:00', 'Control pediátrico',            'Atendida'),
 (4, 1, 2, '2026-12-22 11:00:00', 'Seguimiento de hipertensión',   'Programada'),
 (1, 3, 2, '2026-12-23 15:00:00', 'Evaluación cardiológica',       'Cancelada');

INSERT INTO historias_clinicas (id_cita, motivo_consulta, diagnostico, tratamiento, notas) VALUES
 (1, 'Chequeo general',   'Paciente sana, sin hallazgos relevantes',              'Mantener hábitos saludables', 'Control en 12 meses'),
 (2, 'Dolor en el pecho', 'Dolor musculoesquelético, descartado origen cardíaco', 'Analgésico y reposo relativo',  'Electrocardiograma normal'),
 (3, 'Control pediátrico','Desarrollo acorde a la edad',                          'Esquema de vacunación al día','Próximo control en 6 meses');
