# 🚚 Somar Express 2025 - Guía de Instalación

## 📱 Características
- ✅ Funciona en PC y móvil
- ✅ Diseño responsive (se adapta a cualquier pantalla)
- ✅ Cálculos financieros en tiempo real
- ✅ Sistema de transferencias con upload de comprobantes
- ✅ Validación automática de límite de Guaca
- ✅ Actualización en tiempo real (Realtime)

---

## 🛠️ PASO 1: INSTALAR HERRAMIENTAS

### 1.1 Instalar Node.js
1. Ve a: https://nodejs.org/
2. Descarga la versión **LTS** (recomendada)
3. Instala haciendo doble clic
4. Para verificar, abre CMD/Terminal y escribe:
```bash
node --version
```

### 1.2 Instalar VS Code
1. Ve a: https://code.visualstudio.com/
2. Descarga e instala
3. Abre VS Code

---

## 📦 PASO 2: CREAR EL PROYECTO

### 2.1 Descargar los archivos
1. Descarga todos los archivos que te proporcioné
2. Crea una carpeta llamada: `somar-express-2025`
3. Coloca todos los archivos dentro siguiendo esta estructura:

```
somar-express-2025/
├── src/
│   ├── components/
│   │   └── DashboardDespacho.jsx
│   ├── lib/
│   │   └── supabase.js
│   ├── App.jsx
│   ├── main.jsx
│   └── index.css
├── public/
├── index.html
├── package.json
├── vite.config.js
├── tailwind.config.js
├── postcss.config.js
├── database.sql
├── .env.example
├── .gitignore
└── README.md
```

### 2.2 Abrir el proyecto en VS Code
1. Abre VS Code
2. Ve a **File → Open Folder**
3. Selecciona la carpeta `somar-express-2025`

---

## 🗄️ PASO 3: CONFIGURAR SUPABASE

### 3.1 Crear cuenta
1. Ve a: https://supabase.com/
2. Haz clic en **Start your project**
3. Inicia sesión con GitHub o Email
4. Crea una organización (puede ser tu nombre)

### 3.2 Crear proyecto
1. Clic en **New Project**
2. Nombre: `somar-express`
3. Crea una contraseña de base de datos (**¡GUÁRDALA!**)
4. Región: **South America (São Paulo)**
5. Plan: **Free** (gratis)
6. Clic en **Create new project**
7. Espera 1-2 minutos

### 3.3 Ejecutar el SQL
1. En Supabase, ve al menú **SQL Editor**
2. Clic en **New query**
3. Abre el archivo `database.sql` que descargaste
4. Copia TODO el contenido
5. Pégalo en el editor de Supabase
6. Clic en **Run** (esquina inferior derecha)
7. Debe decir: "Success. No rows returned"

### 3.4 Crear bucket de Storage
1. Ve a **Storage** en el menú lateral
2. Clic en **Create bucket**
3. Nombre: `comprobantes`
4. **Public bucket**: ✅ ACTIVADO
5. Clic en **Create bucket**

### 3.5 Obtener credenciales
1. Ve a **Settings** (⚙️) → **API**
2. Copia estos valores:
   - **Project URL**: `https://xxxxxx.supabase.co`
   - **anon public key**: (una clave larga)

### 3.6 Configurar .env
1. En VS Code, renombra `.env.example` a `.env`
2. Abre el archivo `.env`
3. Reemplaza con tus valores:
```env
VITE_SUPABASE_URL=https://tu-proyecto.supabase.co
VITE_SUPABASE_ANON_KEY=tu-clave-anon-publica-aqui
```
4. Guarda el archivo

---

## 🚀 PASO 4: EJECUTAR EL PROYECTO

### 4.1 Instalar dependencias
1. En VS Code, abre la **Terminal** (View → Terminal)
2. Escribe:
```bash
npm install
```
3. Espera 2-3 minutos

### 4.2 Ejecutar en desarrollo
En la terminal, escribe:
```bash
npm run dev
```

Verás algo como:
```
➜  Local:   http://localhost:5173/
```

### 4.3 Abrir en el navegador
1. Abre tu navegador
2. Ve a: `http://localhost:5173/`
3. ¡Tu dashboard está funcionando! 🎉

---

## 📱 PASO 5: PROBAR EN MÓVIL (MISMA RED WIFI)

### 5.1 Obtener tu IP local

**En Windows:**
```bash
ipconfig
```
Busca: `IPv4 Address` (ejemplo: 192.168.1.100)

**En Mac/Linux:**
```bash
ifconfig
```
Busca: `inet` (ejemplo: 192.168.1.100)

### 5.2 Acceder desde móvil
1. Asegúrate de que tu móvil esté en la MISMA red WiFi
2. En el móvil, abre el navegador
3. Ve a: `http://TU-IP-LOCAL:5173`
4. Ejemplo: `http://192.168.1.100:5173`

---

## 🌐 PASO 6: DESPLEGAR EN INTERNET (OPCIONAL)

### Opción 1: Vercel (Recomendado - Gratis)

#### 6.1 Preparar el proyecto
```bash
npm run build
```

#### 6.2 Desplegar en Vercel
1. Ve a: https://vercel.com/
2. Inicia sesión con GitHub
3. Clic en **Add New Project**
4. Si usas GitHub Desktop:
   - Primero sube tu código a GitHub:
     - Abre GitHub Desktop
     - File → Add Local Repository → Selecciona tu carpeta
     - Publish Repository
   - Luego en Vercel, selecciona ese repositorio
5. Si NO usas GitHub:
   - Usa Vercel CLI:
   ```bash
   npm install -g vercel
   vercel login
   vercel
   ```

#### 6.3 Configurar variables de entorno en Vercel
1. En Vercel, ve a tu proyecto → Settings → Environment Variables
2. Agrega:
   - `VITE_SUPABASE_URL` = tu URL de Supabase
   - `VITE_SUPABASE_ANON_KEY` = tu anon key
3. Clic en **Save**
4. Redeploy el proyecto

---

## 🔧 SOLUCIÓN DE PROBLEMAS

### ❌ "npm no se reconoce como comando"
- Reinstala Node.js
- Reinicia VS Code
- Reinicia tu computadora

### ❌ "Error al conectar con Supabase"
- Verifica que el archivo `.env` esté en la raíz del proyecto
- Verifica que las credenciales sean correctas
- Asegúrate de que el archivo se llame exactamente `.env` (con el punto)

### ❌ "Puerto 5173 ya está en uso"
1. Cierra otras terminales
2. O cambia el puerto en `vite.config.js`:
```javascript
server: {
  port: 3000, // Cambiar a otro puerto
  host: true
}
```

### ❌ "No se ven los estilos"
```bash
npm install
npm run dev
```

### ❌ "Error al subir comprobante"
- Verifica que el bucket `comprobantes` exista en Supabase Storage
- Verifica que esté marcado como **público**

---

## 📊 DATOS DE PRUEBA

El script SQL ya incluye datos de prueba:

**Riders:**
- Carlos Rider - Saldo: L 150.00
- María Rider - Saldo: L 50.00

**Comercios:**
- Pizza Express
- Farmacia del Ahorro

Puedes crear pedidos de prueba con estos datos.

---

## 🎨 PERSONALIZACIÓN

### Cambiar colores
Edita `tailwind.config.js`:
```javascript
theme: {
  extend: {
    colors: {
      'primary': '#tu-color-aqui'
    }
  }
}
```

### Cambiar porcentajes
1. Ve a Supabase → Table Editor → `configuracion_global`
2. Edita los valores de `porcentaje_rider` y `porcentaje_somar`

---

## 📞 PRÓXIMOS PASOS

1. **Agregar más riders y comercios**
   - Ve a Supabase → Table Editor
   - Tabla `perfiles` para riders
   - Tabla `comercios` para comercios

2. **Crear sistema de autenticación**
   - Para que cada usuario tenga su cuenta

3. **App móvil nativa**
   - Convertir a React Native en el futuro

---

## 🆘 SOPORTE

Si tienes problemas:
1. Revisa los mensajes de error en la consola del navegador (F12)
2. Revisa la terminal de VS Code
3. Verifica que todos los archivos estén en su lugar
4. Verifica las credenciales de Supabase

---

## ✅ CHECKLIST DE INSTALACIÓN

- [ ] Node.js instalado
- [ ] VS Code instalado
- [ ] Archivos descargados y organizados
- [ ] Proyecto de Supabase creado
- [ ] Script SQL ejecutado
- [ ] Bucket `comprobantes` creado
- [ ] Archivo `.env` configurado
- [ ] `npm install` ejecutado
- [ ] `npm run dev` funcionando
- [ ] Dashboard visible en navegador
- [ ] Probado en móvil (opcional)

---

**¡Listo! Tu sistema Somar Express 2025 está funcionando** 🚚✨
