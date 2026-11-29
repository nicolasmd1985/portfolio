# 📋 Registro de Contexto y Seguimiento Técnico

**Última Actualización:** 29 de Noviembre de 2026  
**Proyecto:** Portafolio Web Personal (Ruby on Rails 8.0)  
**Autor:** Nicolas Mahecha  
**Servidor GCP:** `35.255.35.187` (`nicolasmelectronic`)  
**Dominio Principal:** `https://nicolasmahecha.com`  
**Perfil Profesional (2026):** Electronic Engineer | Low-Voltage Systems, BAS/SCADA (Ignition 8.3) & IoT Integration Specialist (Florida)

---

## 🎯 1. Resumen de Sesiones y Objetivos

### Sesión 3 (28–29 de Noviembre de 2026) — Ignition 8.3, Diagrama SVG, Optimización Web, Cal.com, WhatsApp Cloud API e Inbox Privado en Tiempo Real
- **Credencial Ignition 8.3 (100% Completada):** Actualización de la tarjeta de credencial en Home y About (EN/ES) a *Inductive University Credential (100% Completed)* y unificación de todas las menciones de `(Ignition)` a `(Ignition 8.3)` en Services y About.
- **Caso de Estudio 03 (Diagrama SVG Inline + Copy Llave en Mano):** Nuevo diagrama de arquitectura de sistemas en SVG inline (`_case_study_03_diagram.html.erb`, topología horizontal de 4 nodos: *MDF/IDF Rack → Field Buses → Edge Subsystems → 24/7 Central Station & Alarm.com*), 100% bilingüe y responsivo, junto con la descripción llave en mano (corredor Orlando / Lake Mary).
- **Optimización de Rendimiento, SEO y Localización:**
  - Eliminación de hoja CSS duplicada (`application.css` redundante con `tailwind.css`).
  - Reducción del **87.5%** en peso de imágenes (~3.3 MB ahorrados): conversión de `smart_house.jpg` (1.75 MB → 195 KB JPEG progresivo), `profile.jpg` (433 KB → 117 KB) y capturas de proyectos a **WebP** (`34–52 KB` c/u), más `loading="lazy" decoding="async"`.
  - SEO bilingüe completo: `<link rel="canonical">`, etiquetas `hreflang` (`en`/`es`/`x-default`), metadatos dedicados en `/services` y `public/sitemap.xml` actualizado con rutas `/en` y `/es`.
  - Filtros de `/projects` compatibles con Hotwire Turbo (`turbo:load`), estados de proyecto traducidos (`Project#localized_status`), barra `system://...` en casos de hardware, y traducción total de badges del Hero, especificaciones cloud y footer.
- **Agenda Cal.com en Modo Oscuro:** Modal accesible (`<dialog>` nativo + `booking_modal_controller.js`) con carga diferida del calendario oscuro de Cal.com (`https://cal.com/nicolas-mahecha-zu76mw/15min`) sin salir de `/contact`.
- **WhatsApp Business Cloud API (Telnyx `+1 407-305-0475` + Meta Graph API `v25.0`):**
  - Webhook seguro `GET/POST /webhooks/whatsapp` con validación `hub.verify_token` y firma HMAC-SHA256 (`X-Hub-Signature-256`), auto-respuesta bilingüe con enlace Cal.com, registro de estados de entrega (`sent`/`delivered`/`read`/`failed`) y notificación por correo con botón de respuesta rápida.
  - App de Meta (`portfolio`) en modo **Activo (Live)** y suscrita al WABA (`subscribed_apps`), respaldada por nueva Política de Privacidad bilingüe (`/privacy`, `/en/privacy`, `/es/privacy`).
- **Private WhatsApp Inbox en Tiempo Real (`/admin/whatsapp`):**
  - Autenticación propia con correo y contraseña en PostgreSQL (`AdminUser` con PBKDF2-HMAC-SHA256, registro único bloqueado en `/admin/setup`, login `/admin/login` con rate-limit anti fuerza bruta, sin secrets adicionales en GitHub).
  - Chat bidireccional en vivo con sincronización cada 3 s (`GET /admin/whatsapp/poll`), envío instantáneo AJAX sin recarga (`POST /admin/whatsapp/reply`), aviso sonoro, indicador de ventana gratuita de 24 h y botón rápido para insertar link de Cal.com.
- **Auditoría de Seguridad:** Confirmadas 0 fugas de secrets en git, Docker Hub, HTML o JS públicos; archivos `.env*`/`.git` bloqueados (`403`/`404`); añadido `chmod 600 .env.production` en el despliegue al VPS.

### Sesión 2 (2 de Noviembre de 2026) — Posicionamiento Profesional y Sincronización Bilingüe (EN/ES)
- **Objetivo:** Alinear el sitio web al 100% con la Hoja de Vida 2026 y el perfil técnico en Florida (Baja Tensión, BAS, SCADA Ignition e IoT).
- **Alineación Académica:** Retiro de menciones a la UBA y estandarización del **Posgrado en Gerencia de Proyectos y BI (Politécnico Grancolombiano — WES Verified)**.
- **Sincronización Bilingüe:** Traducción de vistas en `/es`, adición del Caso de Estudio 03 y actualización de la Caja 3 de `/about` a *Low-Voltage, Security & Life Safety*.

### Sesión 1 (1 de Noviembre de 2026) — Integración de Microservicios en Vivo
- **Objetivo:** Integrar microservicios reales desplegados en Google Cloud Platform (GCP) con enlaces Nginx, capturas auténticas de pantalla y modelo `Project` dinámico con I18n.

---

## 🔍 2. Auditoría del Servidor y Mapeo de Servicios en Producción

| Puerto | Contenedor / Servicio | Ruta Nginx / Dominio | Descripción del Proyecto | Estado en Vivo |
| :---: | :--- | :--- | :--- | :---: |
| **3000** | `ordenapp_web_container` | `https://nicolasmahecha.com/ordenapp/` | **OrdenApp**: SaaS empresarial de gestión de activos y despacho de órdenes en campo. | 🟢 En línea |
| **3001** | `backyard_rails_web` (API) + `/var/www/backyard` (Expo) | `https://nicolasmahecha.com/backyard/` *(API en `/backyardAIAPI/`)* | **Backyard AI**: Transformación paisajística con Google Gemini Vision y Nano Banana. | 🟢 En línea |
| **3002** | `portfolio_web_1` | `https://nicolasmahecha.com/` | **Portfolio**: Rails 8 + Hotwire + Tailwind + Webhook WhatsApp Cloud API + Inbox `/admin/whatsapp`. | 🟢 En línea |
| **5000** | `drumplay-app` | `https://nicolasmahecha.com/drumplay/` | **DrumPlay**: Plataforma interactiva de batería electrónica (Web MIDI API + Demucs DSP). | 🟢 En línea |
| **8000** | `alarmtronics-receptionist` | `https://voz.nicolasmahecha.com` | **Alarmtronics Voice Dispatch**: Agente de voz IA para despacho de alarmas (Telnyx + Gemini Live). | 🟢 En línea |
| **N/A** | Hardware / Field Study | N/A | **Caso de Estudio 01**: Red autónoma solar off-grid para RV (ESP32, Modbus RTU, MQTT). | 🟢 Caso de Estudio |
| **N/A** | Hardware / Field Study | N/A | **Caso de Estudio 03**: Despliegue comercial llave en mano (Orlando / Lake Mary), baja tensión, FASA/BASA y diagrama SVG. | 🟢 Caso de Estudio |
| **5432** | `portfolio-postgres-1` | `localhost:5432` | **PostgreSQL 15**: Tablas `contacts`, `projects`, `whatsapp_messages`, `admin_users`. | 🟢 Activo |

---

## 📄 3. Hoja de Vida y Credenciales Verificadas

- **Documento CV 2026:** `public/nicolas_mahecha_lv_resume_2026.pdf` (3 páginas, 180 KB), enlazado en Home (`cta_resume`) y `/about`.
- **Verificación WES (World Education Services):** *Postgraduate in Project Management & BI — Politécnico Grancolombiano (WES Verified)*.
- **Licencia FASA/BASA de Florida:** Fire Alarm System Agent (FASA) / Burglar Alarm System Agent (BASA), Estado de Florida (*FASA/BASA Active License* / *Licencia FASA/BASA Activa*).
- **Credencial SCADA Ignition 8.3 (100% Completada):**
  - **EN:** *SCADA & IIoT Systems Specialist (Ignition 8.3)* — *Inductive Automation — Inductive University Credential (100% Completed)* (`Ignition 8.3 Credential`).
  - **ES:** *Especialista en Sistemas SCADA e IIoT (Ignition 8.3)* — *Inductive Automation — Credencial Inductive University (100% Completada)* (`Credencial Ignition 8.3`).

---

## 🛠️ 4. Arquitectura y Componentes Técnicos

### 4.1. Modelos y Base de Datos (`app/models/`, `db/migrate/`)
- **`Project` (`app/models/project.rb`):** Helpers I18n `localized_title`, `localized_description`, `localized_category`, `localized_status`, `localized_tags_list`, `localized_highlight_title`, `localized_highlight_subtitle`. Capturas de proyectos servidas en formato **WebP** (`projects/*.webp`).
- **`WhatsappMessage` (`app/models/whatsapp_message.rb`):** Persistencia de mensajes `inbound`/`outbound`, índice único parcial en `meta_message_id`, actualización de estados de entrega (`received`, `sent`, `delivered`, `read`, `failed` + `error_detail`) y resumen por conversación (`conversations_summary` con indicador de ventana gratuita de 24 h).
- **`AdminUser` (`app/models/admin_user.rb`):** Autenticación propia sin gemas externas usando `OpenSSL::PKCS5.pbkdf2_hmac` (SHA-256, 210,000 iteraciones, salt aleatorio de 16 bytes) y comparación en tiempo constante (`ActiveSupport::SecurityUtils.secure_compare`).

### 4.2. Canales de Conversión, Webhooks e Inbox Privado
- **Booking Modal (Cal.com / Calendly):** `ApplicationHelper#booking_embed_url` + `app/javascript/controllers/booking_modal_controller.js` (`<dialog>` nativo con carga diferida del iframe oscuro).
- **WhatsApp Cloud API Client (`app/services/whatsapp_cloud_client.rb`):** Cliente `Net::HTTP` contra Meta Graph API `v25.0` (`send_text`, `mark_as_read`).
- **Webhook Meta (`app/controllers/webhooks/whatsapp_controller.rb`):** Hereda de `ActionController::API` (evita bloqueo `406` de `allow_browser` y CSRF). Rutas fuera de scope de idioma: `GET/POST /webhooks/whatsapp`.
- **Inbox Privado (`app/controllers/admin/` + `app/javascript/controllers/whatsapp_inbox_controller.js`):**
  - `/admin/setup` (creación única de cuenta admin, bloqueada permanentemente al existir el primer usuario).
  - `/admin/login` y `/admin/logout` (sesión cifrada + rate limit 5 intentos / 15 min por IP).
  - `/admin/whatsapp`, `GET /admin/whatsapp/poll` (sync cada 3 s) y `POST /admin/whatsapp/reply` (envío AJAX sin recarga).
- **Política de Privacidad (`app/views/pages/privacy.html.erb`):** Rutas `/privacy`, `/en/privacy`, `/es/privacy`, exenta de `allow_browser` en `ApplicationController` para compatibilidad con crawlers de Meta (`facebookexternalhit`).

### 4.3. Localización (`config/locales/en.yml` y `config/locales/es.yml`)
- **260 claves** con paridad exacta EN/ES cubriendo Home, Services (incl. `meta`), Projects (incl. `infra_specs`, `project_statuses` y diagrama SVG del Caso de Estudio 03), About, Contact (`b2b_channels` + modal + `whatsapp_prefill`), Privacy Policy y Footer.

---

## 🔒 5. Políticas de Seguridad, Secrets y Restricciones

1. **Canales de Contacto:**
   - **Teléfono público (Google Voice):** `+1 (904) 385-0725` — se mantiene visible en `/contact` como filtro público contra bots.
   - **WhatsApp Business Cloud API (Telnyx + Meta):** `+1 (407) 305-0475` (`Phone Number ID: 1412650795274449`, `WABA ID: 1153947910346252`, App ID `1847366593168672` suscrita vía `subscribed_apps`).
   - **Agenda técnica (Cal.com):** `https://cal.com/nicolas-mahecha-zu76mw/15min`.
2. **Gestión de Secrets (GitHub Actions → `.env.production`):**
   - Nunca almacenar valores secretos en archivos trackeados por Git; `.gitignore` y `.dockerignore` excluyen `/.env*` y `master.key`.
   - Secrets activos en GitHub Actions para canales de conversión: `BOOKING_URL`, `WHATSAPP_BUSINESS_NUMBER`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_ACCESS_TOKEN`, `WHATSAPP_VERIFY_TOKEN`, `WHATSAPP_APP_SECRET`.
   - El despliegue aplica `chmod 600 .env.production` en el VPS y ejecuta `rails db:migrate` + `rails db:seed` automáticamente (`.github/workflows/deploy.yml`).
3. **Acceso Privado `/admin/whatsapp`:**
   - Protegido por sesión cifrada + `X-Robots-Tag: noindex, nofollow`, sin enlaces en la navegación pública ni en `sitemap.xml`.

---

## 📦 6. Historial de Commits Clave

- `426b5e3`: *feat: add email/password admin login with one-time setup and real-time WhatsApp inbox sync*
- `5eed61b`: *feat: add private admin WhatsApp inbox (/admin/whatsapp) with message persistence*
- `68c796b`: *feat: add bilingual privacy policy for Meta app publishing and harden .env.production perms*
- `1ca3278`: *feat: add dark-mode Cal.com booking modal and WhatsApp Business Cloud API webhook*
- `99bc532`: *perf: optimize images/WebP, remove duplicate CSS, fix Turbo filters, add bilingual SEO & Ignition 8.3 parity*
- `5dd5247`: *feat: upgrade Ignition 8.3 credential, localize remaining ES strings, and add Case Study 03 SVG diagram*
- `dd3b22b`: *docs: update CONTEXT.md with 2026 resume alignment and bilingue audit*
- `832d0f5`: *Synchronize EN and ES views: localize services, about credentials, projects CTA and tags*
- `663e1d5`: *add information about services and update resume*
- `18d0484`: *Add live running microservices to portfolio with Nginx links and authentic screenshots*
