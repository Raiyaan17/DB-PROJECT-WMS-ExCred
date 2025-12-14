# Kind Cluster Setup with ExtraMounts

## Prerequisites
- Docker Desktop running with at least **6GB RAM** allocated
- Kind installed (`brew install kind`)
- `kubectl` installed
- SQL Server image: `mcr.microsoft.com/mssql/server:latest`

## Steps to Setup/Recreate Cluster

### 1. Load SQL Server Image
```bash
kind load docker-image mcr.microsoft.com/mssql/server:latest
```

### 2. Create Secret
```bash
kubectl create secret generic mssql --from-literal=MSSQL_SA_PASSWORD='Your_Password_Here'
```

### 3. Create ConfigMap for Auto-Attach Script
```bash
kubectl create configmap mssql-entrypoint --from-file=entrypoint.sh=entrypoint.sh
```

### 4. Deploy Resources
```bash
kubectl apply -f pvc.yaml
kubectl apply -f sqldeployment.yaml
```

### 5. Wait for Pod to be Running
```bash
kubectl get pods -l app=mssql -w
```
Press `Ctrl+C` once you see `1/1 Running`.

### 6. Setup Port Forward (In Separate Terminal)
Open a **new terminal window** and run:
```bash
kubectl port-forward svc/mssql-deployment 1433:1433
```
Keep this terminal open! This allows you to connect from your Mac.

### 7. Test Connection with sqlcmd (In Another Separate Terminal)
Open another **new terminal window** and connect:
```bash
sqlcmd -S localhost -U sa -P 'Your_Password_Here'
```

You should see the `1>` prompt. Try a test query:
```sql
SELECT @@VERSION
GO
```

To exit: type `QUIT` and press Enter.

### 8. Run Database Initialization
In another terminal:
```bash
sqlcmd -S localhost -U sa -P 'Your_Password_Here' -i 00_RUN_ALL.sql
```

## Testing Graceful Restarts

After database initialization, test that auto-attach works:

```bash
# Graceful restart (safe - uses Recreate strategy)
kubectl rollout restart deployment mssql-deployment

# Watch the pod restart
kubectl get pods -l app=mssql -w

# Once Running, reconnect with sqlcmd and verify database exists
sqlcmd -S localhost -U sa -P 'Your_Password_Here' -Q "SELECT name FROM sys.databases WHERE name='WheresMyScheduleDB'"
```

```bash
# Test With Kill 
kubectl delete pod -l app=mssql

# Watch the pod restart
kubectl get pods -l app=mssql -w

# Once Running, reconnect with sqlcmd and verify database exists
sqlcmd -S localhost -U sa -P 'Your_Password_Here' -Q "SELECT name FROM sys.databases WHERE name='WheresMyScheduleDB'"

# You should see the database listed, proving persistence works!
```

## Key Files

- `kind-config.yaml`: Kind cluster configuration with extraMounts - *** (edit file-paths here) ****
- `entrypoint.sh`: Startup script that auto-attaches databases
- `pvc.yaml`: PersistentVolume and PersistentVolumeClaim
- `sqldeployment.yaml`: Deployment with Recreate strategy and custom entrypoint
