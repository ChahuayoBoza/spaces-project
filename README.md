# Spaces - Motorcycle Parking Platform

Monorepo que contiene tanto el frontend como el backend de la plataforma de estacionamiento de motocicletas.

## 📁 Estructura del Proyecto

```
spaces/
├── moto-parking-app/    # Frontend (React Native con Expo)
└── spaces-api/          # Backend (Node.js + Express + TypeScript)
```

## 🚀 Frontend - Moto Parking App

Aplicación móvil desarrollada con React Native y Expo.

### Instalación

```bash
cd moto-parking-app
npm install
```

### Ejecutar

```bash
npm start
```

## 🔧 Backend - Spaces API

API REST desarrollada con Node.js, Express y TypeScript.

### Instalación

```bash
cd spaces-api
npm install
```

### Configuración

1. Copia el archivo `env.example` a `.env`:
```bash
cp env.example .env
```

2. Configura las variables de entorno en el archivo `.env`

### Ejecutar en desarrollo

```bash
npm run dev
```

### Compilar

```bash
npm run build
```

### Ejecutar en producción

```bash
npm start
```

### Migraciones de base de datos

```bash
npm run migrate
```

## 📝 Notas

- Cada proyecto tiene sus propias dependencias y configuración
- Los archivos `.env` no se suben al repositorio por seguridad
- El directorio `dist/` contiene los archivos compilados y no debe versionarse

