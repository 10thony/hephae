-- Stage: foundation
-- Run before all other inv schema scripts.
-- Creates an Oracle schema user used by subsequent inv.* scripts.
DECLARE
    v_count NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_count FROM all_users WHERE username = 'INV';
    IF v_count = 0 THEN
        EXECUTE IMMEDIATE 'CREATE USER inv IDENTIFIED BY inv QUOTA UNLIMITED ON USERS';
        EXECUTE IMMEDIATE 'GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE TRIGGER, CREATE PROCEDURE TO inv';
    END IF;
END;
/
