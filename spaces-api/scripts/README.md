# Scripts manuales (`parking_spaces`)

## `npm run seed:parking-manual`

1. **Ejecútalo desde la carpeta `spaces-api`** (donde está `package.json` y `.env`).
2. El script imprime **host, puerto, nombre de BD y usuario**. Debe coincidir con lo que abres en **DBeaver / pgAdmin / TablePlus**.
3. Si solo ves **1 fila** en la tabla pero el script dice **“Total en parking_spaces: 11”**, estás mirando **otra base de datos** (otro host, otro nombre de BD o otro puerto).

### Comprobar en SQL (misma conexión que el cliente gráfico)

```sql
SELECT current_database(), inet_server_addr(), inet_server_port();
SELECT count(*) FROM parking_spaces;
SELECT id, title, owner_id FROM parking_spaces ORDER BY created_at DESC LIMIT 15;
```

### Variables útiles

- `SEED_OWNER_ID` — UUID del usuario propietario (debe existir en `users`).

### Vaciar solo espacios de prueba (cuidado)

```sql
-- Opcional: borrar todos los espacios de UN owner concreto
DELETE FROM parking_spaces WHERE owner_id = 'TU-UUID-AQUI';
```
