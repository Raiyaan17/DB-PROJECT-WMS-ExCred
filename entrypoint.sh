#!/bin/bash
set -e

# Start SQL Server in background
/opt/mssql/bin/sqlservr &

# Wait for SQL Server to start
echo "Waiting for SQL Server to start..."
sleep 30s

# Check if database files exist and attach if they do
if [ -f "/var/opt/mssql/data/WheresMyScheduleDB.mdf" ]; then
    echo "Found existing database files. Attaching WheresMyScheduleDB..."
    /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "${MSSQL_SA_PASSWORD}" -C -Q "
        IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'WheresMyScheduleDB')
        BEGIN
            CREATE DATABASE WheresMyScheduleDB
            ON (FILENAME = '/var/opt/mssql/data/WheresMyScheduleDB.mdf'),
               (FILENAME = '/var/opt/mssql/data/WheresMyScheduleDB_log.ldf')
            FOR ATTACH;
            PRINT 'Database attached successfully';
        END
        ELSE
            PRINT 'Database already attached';
    "
    echo "Database attach complete."
else
    echo "No existing database files found. Skipping attach."
fi

# Wait for SQL Server process
wait
