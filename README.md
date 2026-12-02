# EcoRuta — Laboratorio N.º 9

## Descripción

Integración de datos entre PostgreSQL y MongoDB Atlas mediante un proceso ETL (extracción, transformación y carga) desarrollado en Python. El proyecto utiliza datos ficticios de puntos limpios y retiros de materiales reciclables.

Se utiliza PostgreSQL local como alternativa a Amazon RDS y Visual Studio Code como entorno de desarrollo.

## Objetivos

- Extraer datos relacionales mediante psycopg.
- Transformar y validar los registros antes de cargarlos en MongoDB.
- Garantizar la idempotencia mediante upsert e índices únicos.
- Comparar resultados SQL y NoSQL y comprobar la integridad de los datos.
- Registrar errores y verificar la recuperación del ETL.

## Arquitectura

```mermaid
flowchart TD
    A[Archivos CSV] --> B[PostgreSQL local: ecoruta_origen]
    B --> C[Python: extracción con psycopg]
    C --> D[Transformación y validación]
    D --> E[Carga con PyMongo y upsert]
    E --> F[MongoDB Atlas: ecoruta_lab]
    F --> G[Conciliación y logs]
```

## Tecnologías

- Python 3
- PostgreSQL
- MongoDB Atlas
- psycopg
- PyMongo
- python-dotenv
- Visual Studio Code
- Git y GitHub

## Estructura del proyecto

```text
EnvioDeDatosDB/
├── Data/                          # Datos CSV
├── Scripts/
│   └── etl.py                     # Proceso ETL
├── logs/
│   └── etl.log                    # Registro de ejecuciones
├── 01_modelo_y_sql.sql             # Modelo relacional y carga
├── 02_consultas.sql                # Consultas SQL
├── 03_pruebas_idempotencia.sql      # Pruebas de sincronización
├── 04_consultas_mongodb.mongodb    # Consultas MongoDB
├── 05_comparacion_sql_nosql.sql    # Comparación de resultados
├── .env.example                   # Plantilla de configuración
├── .gitignore
├── requirements.txt
└── README.md
```

## Instalación y configuración

### 1. Clonar el repositorio

```powershell
git clone https://github.com/conemora/EnvioDeDatosDB.git
cd EnvioDeDatosDB
```

### 2. Crear un entorno virtual e instalar dependencias

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

### 3. Preparar PostgreSQL

Crear la base de datos `ecoruta_origen` en PostgreSQL local. Conectarse a ella desde Visual Studio Code y ejecutar `01_modelo_y_sql.sql` siguiendo las instrucciones de carga de los CSV del directorio `Data/`.

El modelo contiene las tablas `puntos_limpios` y `retiros`, relacionadas mediante `punto_id`. Se utilizan claves primarias, claves foráneas y restricciones CHECK para proteger la integridad de los registros.

### 4. Preparar MongoDB Atlas

Crear un clúster, autorizar la dirección IP del cliente y configurar un usuario con permisos de lectura y escritura sobre `ecoruta_lab`. Obtener la cadena de conexión desde Atlas.

El ETL utiliza las colecciones `puntos_limpios` y `retiros` y crea índices únicos sobre `punto_id` y `retiro_id`, respectivamente.

### 5. Configurar las variables de entorno

```powershell
Copy-Item .env.example .env
```

Completar el archivo `.env` con los datos reales de conexión. Ejemplo sin credenciales reales:

```dotenv
PG_HOST=localhost
PG_PORT=5432
PG_DATABASE=ecoruta_origen
PG_USER=ecoruta_g01
PG_PASSWORD=REEMPLAZAR
MONGO_URI=mongodb+srv://USUARIO:CONTRASENA@HOST/
MONGO_DATABASE=ecoruta_lab
```

No publicar el archivo `.env` ni credenciales en GitHub. Mantenerlo excluido mediante `.gitignore`.

## Ejecución del ETL

Desde la raíz del proyecto:

```powershell
python Scripts/etl.py
```

El proceso realiza las siguientes etapas:

1. **Extracción:** consultas SELECT a PostgreSQL en una transacción de solo lectura con aislamiento REPEATABLE READ.
2. **Transformación:** validación de identificadores, estados, pesos positivos y referencias; conversión de materiales a arrays, pesos a Decimal128 y fechas a UTC.
3. **Carga:** creación de índices únicos y operaciones `bulk_write` con `UpdateOne` y `upsert=True`.
4. **Conciliación:** comparación de conteos, identificadores, retiros huérfanos y kilogramos entre ambos motores.
5. **Trazabilidad:** registro de resultados, errores y duración en `logs/etl.log`.

## Idempotencia

El ETL busca cada documento por su identificador de negocio. Si existe, actualiza sus campos; si no existe, lo inserta.

```python
UpdateOne(
    {campo_id: documento[campo_id]},
    {"$set": documento},
    upsert=True
)
```

Los índices únicos impiden duplicar identificadores. Una nueva ejecución con datos sin cambios no debe insertar ni modificar documentos.

Las pruebas del proyecto incluyen la modificación del retiro `RET-0001` a 99.50 kg y la incorporación de `RET-1001` con 48.50 kg. El archivo `03_pruebas_idempotencia.sql` contiene las consultas asociadas; revisar las sentencias antes de ejecutarlas, pues la inserción de prueba no debe repetirse sobre un registro ya existente.

## Consultas y resultados

Las consultas permiten analizar los kilogramos por material validado, los kilogramos por comuna, los retiros observados y los últimos cinco retiros.

| Indicador | Resultado final |
|---|---:|
| Puntos limpios | 30 |
| Retiros | 1001 |
| Kilogramos totales | 99700.42 |
| Identificadores duplicados | 0 |
| Retiros huérfanos | 0 |
| Diferencia de kilogramos entre motores | 0 |

Los resultados corresponden al conjunto de datos utilizado durante el laboratorio, después de las pruebas de actualización e inserción.

## Calidad y recuperación

Se comprobaron restricciones SQL, índices únicos y ausencia de duplicados y retiros huérfanos. También se realizó una prueba controlada de conexión fallida a MongoDB y una nueva ejecución después de restaurar la conexión.

- Código de salida ante error: `1`.
- Código de salida esperado ante éxito: `0`.
- Aislamiento de lectura: `repeatable read`.
- Transacción de origen: solo lectura.

Para consultar los registros en PowerShell:

```powershell
Get-Content logs/etl.log -Tail 50
```

## Limitaciones

- El ETL realiza inserciones y actualizaciones, pero no replica automáticamente eliminaciones del origen.
- La lectura consistente en PostgreSQL no implica una transacción atómica entre ambos motores.
- La prueba de falla realizada corresponde a una interrupción inicial de conexión, no a una escritura parcial de lote.
- Para volúmenes mayores se recomienda extracción incremental, procesamiento por lotes y monitoreo.

## Seguridad

Las credenciales se administran mediante variables de entorno. No se deben incluir contraseñas, cadenas de conexión reales ni información sensible en el repositorio, los logs o las evidencias. Se recomienda limitar los permisos del usuario y las direcciones IP autorizadas en Atlas.

## Conclusión

El proyecto demuestra la integración entre un modelo relacional y uno documental mediante un ETL repetible, con validaciones, índices únicos y conciliación de datos. Las pruebas permiten comprobar la sincronización de registros y la recuperación ante fallas de conexión.
