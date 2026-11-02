# 📋 Registro de Contexto y Seguimiento Técnico

**Última Actualización:** 2 de Noviembre de 2026  
**Proyecto:** Portafolio Web Personal (Ruby on Rails 8.0)  
**Autor:** Nicolas Mahecha  
**Servidor GCP:** `35.255.35.187` (`nicolasmelectronic`)  
**Dominio Principal:** `https://nicolasmahecha.com`  
**Perfil Profesional (2026):** Electronic Engineer | Low-Voltage Systems, BAS/SCADA & IoT Integration Specialist (Florida)

---

## 🎯 1. Resumen de Sesiones y Objetivos

### Sesión 2 (2 de Noviembre de 2026) - Posicionamiento Profesional y Sincronización Bilingüe (EN/ES)
- **Objetivo:** Actualizar el sitio web para sincronizarlo al 100% con la Hoja de Vida 2026 y el perfil técnico en Florida (Baja Tensión, BAS, SCADA Ignition e IoT).
- **Alineación Académica:** Retirar completamente la mención de la maestría inconclusa en la UBA y estandarizar en todo el sitio el **Posgrado en Gerencia de Proyectos y BI (Politécnico Grancolombiano)** con equivalencia oficial verificada en EE. UU. ante **WES (World Education Services)**.
- **Redacción Profesional:** Eliminar la voz de agencia en primera persona plural (*"We optimize...", "We develop..."*) y adoptar un tono de Senior Engineer en tercera persona.
- **Sincronización Total Bilingüe:** Traducir textos hardcoded que persistían en las vistas en español (`/es`, `/es/services`, `/es/projects`, `/es/about`) y agregar el Caso de Estudio 03 de Baja Tensión tanto en el catálogo de proyectos como en el Home.
- **Regla Crítica de Seguridad / Anti-Bot:** Mantener estrictamente inalterado el número telefónico público `+1 (904) 385-0725` y el enlace directo de WhatsApp en `/contact`.

### Sesión 1 (1 de Noviembre de 2026) - Integración de Microservicios en Vivo
- **Objetivo:** Integrar microservicios reales desplegados en Google Cloud Platform (GCP) con enlaces Nginx, capturas auténticas de pantalla y modelo `Project` dinámico con I18n.

---

## 🔍 2. Auditoría del Servidor y Mapeo de Servicios en Producción

| Puerto | Contenedor / Servicio | Ruta Nginx / Dominio | Descripción del Proyecto | Estado en Vivo |
| :---: | :--- | :--- | :--- | :---: |
| **3000** | `ordenapp_web_container` | `https://nicolasmahecha.com/ordenapp/` | **OrdenApp**: SaaS empresarial de gestión de activos y despacho de órdenes en campo. | 🟢 En línea |
| **3001** | `backyard_rails_web` (API) + `/var/www/backyard` (Expo) | `https://nicolasmahecha.com/backyard/` *(API en `/backyardAIAPI/`)* | **Backyard AI**: Transformación paisajística con Google Gemini Vision y Nano Banana. | 🟢 En línea |
| **3002** | `portfolio_web_1` | `https://nicolasmahecha.com/` | **Portfolio**: Aplicación Rails 8 con Hotwire, Tailwind CSS y Puma. | 🟢 En línea |
| **5000** | `drumplay-app` | `https://nicolasmahecha.com/drumplay/` | **DrumPlay**: Plataforma interactiva de batería electrónica (Web MIDI API + Demucs DSP). | 🟢 En línea |
| **8000** | `alarmtronics-receptionist` | `https://voz.nicolasmahecha.com` | **Alarmtronics Voice Dispatch**: Agente de voz IA para despacho de alarmas (Telnyx + Gemini Live). | 🟢 En línea |
| **N/A** | Hardware / Field Study | N/A | **Caso de Estudio 01**: Red autónoma solar off-grid para RV (ESP32, Modbus RTU, MQTT). | 🟢 Caso de Estudio |
| **N/A** | Hardware / Field Study | N/A | **Caso de Estudio 03**: Despliegue comercial de baja tensión, seguridad FASA/BASA y racks MDF/IDF. | 🟢 Caso de Estudio |
| **5432** | `portfolio-postgres-1` | `localhost:5432` | **PostgreSQL 15**: Motor relacional de base de datos. | 🟢 Activo |

---

## 📄 3. Hoja de Vida y Credenciales Verificadas

- **Nuevo Documento CV 2026:**
  - Archivo fuente: `public/nicolas_mahecha_lv_resume_2026.pdf`.
  - Enlaces de descarga configurados en `/about` y en el Hero del Home (`cta_resume`).
- **Verificación WES (World Education Services):**
  - **Título Oficial:** *Postgraduate in Project Management & BI - Politécnico Grancolombiano (WES Verified)* / *Especialización en Gerencia de Proyectos y BI - Politécnico Grancolombiano (Verificado por WES)*.
  - Credenciales reflejadas en: Home Hero Badge, sección "About Me" y sección "Certifications & Credentials" de `/en`, `/es`, `/about`.
- **Licencia FASA/BASA de Florida:**
  - Fire Alarm System Agent (FASA) / Burglar Alarm System Agent (BASA), Estado de Florida.
  - Badges agregados en `/about` (*"FASA/BASA Active License"* / *"Licencia FASA/BASA Activa"*) y en el Home.
- **Especialización SCADA:**
  - *SCADA & IIoT Systems Specialist (Ignition)* con *Inductive Automation Platform*.

---

## 🛠️ 4. Arquitectura y Cambios Técnicos en el Código

### 4.1. Modelo `Project` (`app/models/project.rb`)
- **Método `localized_tags_list`:** Permite traducir dinámicamente las etiquetas de tecnologías según el idioma activo (`I18n.t("project_items.#{key}.tags")`), evitando mostrar etiquetas en inglés cuando el usuario navega en español.
- **Métodos I18n de Highlighting:** `localized_highlight_title` y `localized_highlight_subtitle` para renderizar el bloque métrico del Caso de Estudio 03 en la vista previa del proyecto.
- **Caso de Estudio 03 en Base de Datos y Fallback:**
  - Título: *Commercial Low-Voltage, Life Safety & Smart Security Integration*
  - Tags EN: `FASA/BASA Certified, Cat6 & MDF/IDF Racks, DSC Neo & Alarm.com, Fire Alarm (SLC/NAC), Access Control & Relays, NEC Compliance`
  - Tags ES: `Certificado FASA/BASA, Cat6 y Racks MDF/IDF, DSC Neo y Alarm.com, Incendio (SLC/NAC), Control de Acceso y Relés, Normativa NEC`

### 4.2. Localización y Diccionarios (`config/locales/en.yml` y `config/locales/es.yml`)
- **Sección `services_page`:**
  - `capabilities_heading`: "Technical Capabilities" / "Capacidades Técnicas".
  - Capacidades específicas para cada pilar: PLCs, SCADA Ignition, Protocolos Industriales, Rails 8, Stimulus/Turbo, PostgreSQL/Redis, AWS, Sistemas Embebidos, LoRaWAN/MQTT, Monitoreo Solar y Automatización BAS.
  - Botones de acción traducidos:
    - *Industrial:* "Inquire for Industrial SCADA Contracts" / "Consultar por Proyectos SCADA".
    - *Software:* "Inquire for Software Solutions" / "Consultar por Soluciones de Software".
    - *IoT:* "Inquire for Smart Home & IoT Solutions" / "Consultar por Soluciones IoT y Baja Tensión".
- **Sección `cta_banner` (Home y Projects):**
  - Títulos, descripciones y botones localizados al 100% (*"¿Listo para Optimizar tus Sistemas?"*, *"¿Tienes un Desafío Complejo de Ingeniería?"*, *"Agendar Consulta Técnica"*, *"Enviar Mensaje Directo"*, *"Contáctame"*).
- **Core Technical Expertise en `/about`:**
  - Actualizada la Caja 3 de *Sustainable Tech* a:
    - **EN:** `Low-Voltage, Security & Life Safety` (Florida FASA/BASA Certified & NEC Compliance, Structured Cabling Cat6 & MDF/IDF Server Racks, DSC Neo, Alarm.com Z-Wave, Fire SLC/NAC & Access Control).
    - **ES:** `Baja Tensión, Seguridad y Protección contra Incendios` (Certificación FASA/BASA de Florida y Normativa NEC, Cableado Estructurado Cat6 y Racks MDF/IDF, DSC Neo, Alarm.com Z-Wave, Incendio SLC/NAC y Control de Acceso).

### 4.3. Vistas (`app/views/pages/`)
- **`home.html.erb`:**
  - Reemplazado `"Learn Scope & Specs"` hardcoded por `<%= t('home.services.learn_scope') %>`.
  - Integrado `project.localized_tags_list` para todas las tarjetas de proyectos.
  - Tarjeta de credencial UBA reemplazada por la de Politécnico Grancolombiano / WES.
  - Banner inferior conectado a `<%= t('home.cta_banner.*') %>`.
- **`services.html.erb`:**
  - Párrafos conectados a `home.services.*.description` (redacción en 3ra persona profesional sin "We").
  - Bullets y botones de llamado a la acción completamente dinámicos con `services_page.*`.
- **`projects.html.erb`:**
  - Etiquetas reemplazadas por `project.localized_tags_list`.
  - Banner CTA inferior conectado a `<%= t('projects.cta_banner.*') %>`.
- **`about.html.erb`:**
  - Badge superior conectado a `<%= t('about.fasa_basa_badge') %>`.
  - Encabezado de credenciales conectado a `<%= t('about.verified_credentials') %>`.
  - Icono de la Caja 3 actualizado a `mdi-shield-lock-outline`.

---

## 🔒 5. Políticas y Restricciones Permanentes

1. **Número de Contacto y WhatsApp:**
   - Teléfono público: `+1 (904) 385-0725` (filtro público contra bots).
   - Este número y su enlace de WhatsApp en `app/views/pages/contact.html.erb` **no deben ser alterados**.
2. **Entorno Docker Local:**
   - Contenedor web: `portfolio_web_1` en puerto local `3002`.
   - Cuando se editen vistas o traducciones en modo producción, se debe reiniciar el contenedor (`docker restart portfolio_web_1`) para recargar los diccionarios I18n y las plantillas compiladas de ERB.

---

## 📦 6. Historial de Commits Clave

- `832d0f5`: *Synchronize EN and ES views: localize services, about credentials, projects CTA and tags*
- `663e1d5`: *add information about services and update resume*
- `18d0484`: *Add live running microservices to portfolio with Nginx links and authentic screenshots*
