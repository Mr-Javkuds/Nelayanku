-- Menyiapkan akun login server dengan hak terbatas (SEC-4). Aman dijalankan
-- berulang, termasuk pada basis data yang sudah berisi.
\set ON_ERROR_STOP on
\getenv sandi SERVER_DB_PASSWORD

-- Hak tabelnya diberikan oleh berkas migrasi.
SELECT 'CREATE ROLE nelayanku_aplikasi NOLOGIN'
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'nelayanku_aplikasi') \gexec

SELECT 'CREATE ROLE nelayanku_server'
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'nelayanku_server') \gexec

ALTER ROLE nelayanku_server
    LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS PASSWORD :'sandi';
GRANT nelayanku_aplikasi TO nelayanku_server;
