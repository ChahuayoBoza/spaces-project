# Moto Rental API

Una API robusta para una plataforma de alquiler de motos construida con Node.js, TypeScript y PostgreSQL, siguiendo principios de Clean Architecture.

## 🏗️ Arquitectura

Este proyecto implementa **Clean Architecture** con las siguientes capas:

- **Domain**: Entidades, Value Objects y Interfaces de Repositorios
- **Application**: Servicios de negocio y DTOs
- **Infrastructure**: Implementaciones de repositorios y base de datos
- **Presentation**: Controladores, middleware y rutas

## 🚀 Características

- ✅ **Autenticación JWT** con refresh tokens
- ✅ **Autorización basada en roles** (user, owner, admin)
- ✅ **Validación robusta** con Joi
- ✅ **Manejo de errores centralizado**
- ✅ **Logging estructurado** con Winston
- ✅ **Rate limiting** para seguridad
- ✅ **Middleware de seguridad** (Helmet, CORS)
- ✅ **Base de datos PostgreSQL** con migraciones
- ✅ **Patrón Repository** para abstracción de datos
- ✅ **Value Objects** para encapsular lógica de dominio
- ✅ **Testing** configurado con Jest

## 📋 Prerrequisitos

- Node.js 18+ 
- PostgreSQL 12+
- npm o yarn

## 🛠️ Instalación

1. **Clonar el repositorio**
```bash
git clone <repository-url>
cd moto-rental-api
```

2. **Instalar dependencias**
```bash
npm install
```

3. **Configurar variables de entorno**
```bash
cp env.example .env
```

Editar `.env` con tus configuraciones:
```env
# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=moto_rental
DB_USER=postgres
DB_PASSWORD=tu_password

# JWT
JWT_SECRET=tu-super-secret-jwt-key
JWT_EXPIRES_IN=1h

# Server
PORT=3000
NODE_ENV=development
```

4. **Configurar base de datos**
```bash
# Crear base de datos
createdb moto_rental

# Ejecutar migraciones
npm run migrate
```

5. **Iniciar el servidor**
```bash
# Desarrollo
npm run dev

# Producción
npm run build
npm start
```

## 📚 API Endpoints

### Autenticación
- `POST /api/v1/auth/register` - Registrar usuario
- `POST /api/v1/auth/login` - Iniciar sesión
- `POST /api/v1/auth/refresh-token` - Renovar token
- `POST /api/v1/auth/logout` - Cerrar sesión
- `POST /api/v1/auth/change-password` - Cambiar contraseña
- `POST /api/v1/auth/reset-password` - Resetear contraseña
- `GET /api/v1/auth/profile` - Obtener perfil

### Motocicletas
- `GET /api/v1/motorcycles` - Listar motocicletas
- `POST /api/v1/motorcycles` - Crear motocicleta (Owner/Admin)
- `GET /api/v1/motorcycles/:id` - Obtener motocicleta
- `PUT /api/v1/motorcycles/:id` - Actualizar motocicleta (Owner/Admin)
- `DELETE /api/v1/motorcycles/:id` - Eliminar motocicleta (Owner/Admin)
- `GET /api/v1/motorcycles/search` - Buscar motocicletas
- `GET /api/v1/motorcycles/available` - Motocicletas disponibles
- `GET /api/v1/motorcycles/my/list` - Mis motocicletas
- `GET /api/v1/motorcycles/types` - Tipos de motocicletas
- `GET /api/v1/motorcycles/statuses` - Estados de motocicletas

## 🧪 Testing

```bash
# Ejecutar tests
npm test

# Tests en modo watch
npm run test:watch

# Coverage
npm run test:coverage
```

## 📊 Scripts Disponibles

```bash
npm run dev          # Desarrollo con nodemon
npm run build        # Compilar TypeScript
npm start           # Iniciar en producción
npm test            # Ejecutar tests
npm run migrate     # Ejecutar migraciones
npm run migrate:rollback # Rollback migraciones
npm run seed        # Ejecutar seeds
```

## 🏛️ Estructura del Proyecto

```
src/
├── domain/                 # Capa de dominio
│   ├── entities/          # Entidades de negocio
│   ├── repositories/      # Interfaces de repositorios
│   └── value-objects/     # Objetos de valor
├── application/           # Capa de aplicación
│   ├── services/         # Servicios de negocio
│   ├── dtos/            # Data Transfer Objects
│   └── interfaces/      # Interfaces de aplicación
├── infrastructure/       # Capa de infraestructura
│   ├── database/        # Configuración de BD
│   ├── repositories/    # Implementaciones de repositorios
│   └── external/        # Servicios externos
├── presentation/        # Capa de presentación
│   ├── controllers/     # Controladores
│   ├── middleware/      # Middleware
│   └── routes/         # Rutas
└── shared/             # Utilidades compartidas
    ├── utils/          # Utilidades
    ├── types/          # Tipos TypeScript
    ├── constants/      # Constantes
    └── errors/         # Errores personalizados
```

## 🔒 Seguridad

- **JWT Authentication** con refresh tokens
- **Rate Limiting** para prevenir abuso
- **Helmet** para headers de seguridad
- **CORS** configurado
- **Validación de entrada** con Joi
- **Sanitización** de datos
- **Logging** de seguridad

## 🚀 Despliegue

### Docker (Recomendado)
```bash
# Construir imagen
docker build -t moto-rental-api .

# Ejecutar contenedor
docker run -p 3000:3000 --env-file .env moto-rental-api
```

### Variables de entorno de producción
```env
NODE_ENV=production
DB_HOST=your-db-host
DB_PASSWORD=secure-password
JWT_SECRET=very-secure-secret
```

## 📝 Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.

## 👥 Autores

- **Senior Developer** - *Desarrollo inicial* - [GitHub](https://github.com/senior-dev)

## 🙏 Agradecimientos

- Clean Architecture por Uncle Bob
- Comunidad de Node.js y TypeScript
- Todos los contribuidores de las librerías utilizadas
