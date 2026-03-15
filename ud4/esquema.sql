--------------------------------------------------
-- LIMPIEZA PREVIA (por si existen)
--------------------------------------------------
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE employees CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE positions CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE work_centers CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

--------------------------------------------------
-- TABLA: WORK_CENTERS
--------------------------------------------------

CREATE TABLE work_centers (
    center_id      NUMBER PRIMARY KEY,
    center_name    VARCHAR2(100) NOT NULL,
    city           VARCHAR2(50),
    phone          VARCHAR2(20)
);

--------------------------------------------------
-- TABLA: POSITIONS
--------------------------------------------------

CREATE TABLE positions (
    position_id    NUMBER PRIMARY KEY,
    position_name  VARCHAR2(50) NOT NULL,
    base_salary    NUMBER(8,2)
);

--------------------------------------------------
-- TABLA: EMPLOYEES
--------------------------------------------------

CREATE TABLE employees (
    employee_id    NUMBER PRIMARY KEY,
    first_name     VARCHAR2(50),
    last_name      VARCHAR2(50),
    hire_date      DATE,
    salary         NUMBER(8,2),
    center_id      NUMBER,
    position_id    NUMBER,
    email      VARCHAR2(50),
    CONSTRAINT fk_employee_center
        FOREIGN KEY (center_id)
        REFERENCES work_centers(center_id),
    CONSTRAINT fk_employee_position
        FOREIGN KEY (position_id)
        REFERENCES positions(position_id)
);

--------------------------------------------------
-- DATOS DE EJEMPLO: WORK_CENTERS
--------------------------------------------------

INSERT INTO work_centers VALUES (1, 'Centro Madrid Norte', 'Madrid', '910000001');
INSERT INTO work_centers VALUES (2, 'Centro Barcelona Este', 'Barcelona', '930000002');
INSERT INTO work_centers VALUES (3, 'Centro Sevilla Sur', 'Sevilla', '950000003');

--------------------------------------------------
-- DATOS DE EJEMPLO: POSITIONS
--------------------------------------------------

INSERT INTO positions VALUES (1, 'Desarrollador Junior', 18000);
INSERT INTO positions VALUES (2, 'Desarrollador Senior', 32000);
INSERT INTO positions VALUES (3, 'Administrador de Sistemas', 30000);
INSERT INTO positions VALUES (4, 'Jefe de Proyecto', 38000);

--------------------------------------------------
-- DATOS DE EJEMPLO: EMPLOYEES
--------------------------------------------------

INSERT INTO employees VALUES
(100, 'Juan', 'Pérez', DATE '2020-02-15', 18500, 1, 1,'juan@work.es');

INSERT INTO employees VALUES
(101, 'Ana', 'García', DATE '2019-06-10', 33000, 1, 2,'ana@work.es');

INSERT INTO employees VALUES
(102, 'Luis', 'Martín', DATE '2021-01-20', 30000, 2, 3,'luis@work.es');

INSERT INTO employees VALUES
(103, 'María', 'López', DATE '2018-09-05', 39000, 2, 4,'maria@work.es');

INSERT INTO employees VALUES
(104, 'Carlos', 'Sánchez', DATE '2022-03-12', 18000, 3, 1,'carlos@work.es');

INSERT INTO employees VALUES
(105, 'Elena', 'Ruiz', DATE '2020-11-30', 32000, 3, 2,'elena@work.es');

COMMIT;