# 🏥 Sistema de Gestión para Consultorios de Estética

**Template open-source para gestión integral de consultorios de medicina estética en Latinoamérica.**

Sistema completo probado en producción diaria — cubre finanzas, stock, pacientes, turnos y automatización con IA por WhatsApp. Actualmente operativo en un consultorio de Buenos Aires.

---

## ✨ Qué incluye

### 💰 Motor financiero
- Precios de tratamientos con ajuste por inflación
- Soporte multi-moneda (ARS + USD)
- Calculadora de comisiones de medios de pago (Mercado Pago, tarjetas, efectivo)
- Costo por tratamiento con desglose de insumos
- Alertas de margen: señala automáticamente tratamientos por debajo del margen objetivo
- Dashboard mensual de P&L

### 📦 Gestión de stock
- Catálogo de insumos con costo por aplicación
- Alertas de stock bajo y punto de reposición
- Trazabilidad de lotes para cumplimiento ANMAT
- Seguimiento de consumo por tratamiento/mes

### 👥 Gestión de pacientes
- Base de datos con historial de tratamientos
- Seguimiento de turnos
- Gestión de señas pendientes
- Tracking de recaptación de pacientes inactivos

### 📊 Dashboard operativo
- Flujo de caja diario por cuenta (banco + billeteras digitales + efectivo)
- Ranking de tratamientos por facturación
- Ticket promedio
- Comparativas mensuales

### 🤖 Asistente WhatsApp con IA
- Consultas automatizadas 24/7 con Claude API
- Recordatorios de turnos
- Consultas sobre tratamientos y precios
- Derivación a humano cuando es necesario

### ⚙️ Workflows de n8n
- Recordatorio de turno (24hs antes por WhatsApp)
- Flujo de confirmación de turno
- Alertas de stock bajo
- Campañas de recaptación (pacientes con +90 días sin turno)
- Sincronización bidireccional con Google Calendar

---

## 🚀 Inicio rápido

### Opción A — Solo Google Sheets (Más simple, gratis)

1. Copiá la [planilla Consultorio](#) *(link al template de Google Sheets)*
2. Copiá la [planilla Lista de Precios](#)
3. En la planilla Consultorio: abrí la pestaña `CALCULADORA`, autorizá el popup de IMPORTRANGE para conectar ambas planillas
4. Actualizá la pestaña `CONFIGURACIÓN` con los costos y tasas de tu consultorio
5. Leé la [guía de planillas](docs/sheets-guide.md)

### Opción B — Stack completo (Sheets + Supabase + n8n)

Ver [docs/setup.md](docs/setup.md) para instrucciones completas.

---

## 📋 Módulos de Google Sheets

El sistema de planillas (`consultorio_estetica`) tiene 11 hojas interconectadas:

| Hoja | Descripción |
|------|-------------|
| DASHBOARD | KPIs, ranking de tratamientos, alertas |
| INGRESOS | Registro de cobros por medio de pago |
| EGRESOS | Gastos por categoría y cuenta |
| FLUJO DE CAJA | Saldo por cuenta (banco, billetera, efectivo) |
| STOCK | Inventario con alertas de reposición |
| PACIENTES | Base de datos de pacientes |
| LISTA DE PRECIOS | Precios de tratamientos (vía IMPORTRANGE) |
| SEÑAS PENDIENTES | Control de anticipos |
| SEGUIMIENTO | Tracking de pendientes |
| CONSUMO POR MES | Informe mensual de consumo |
| LISTA DE COMPRAS | Lista de compras generada automáticamente |

**Calculadora de precios** (`lista_precios`) — el motor financiero:

| Hoja | Descripción |
|------|-------------|
| CONFIGURACIÓN | Inflación, TC, tasas MP, costos fijos, márgenes objetivo |
| INSUMOS | Catálogo con costo por aplicación |
| TRATAMIENTOS | Precios con cálculo automático de margen |
| DASHBOARD | Punto de equilibrio, margen promedio, proyección |
| HISTÓRICO | Evolución de precios mes a mes |

---

## ⚖️ Cumplimiento legal (Argentina)

- **Ley 27.706** (Historia Clínica Electrónica): registros append-only, hashes SHA-256, retención 10 años
- **ANMAT**: trazabilidad de lote + vencimiento + proveedor por insumo
- **Consentimiento informado**: firma biométrica, generación de PDF con firma embebida
- **Privacidad de datos**: RLS de Supabase por rol (admin, médico, recepción, finanzas)

---

## 🤝 Contribuciones

¡Bienvenidas! Especialmente:
- Adaptaciones para otros países de LATAM (México, Colombia, Chile)
- Nuevos workflows de n8n
- Modelos financieros para otras especialidades (odontología, kinesiología, dermatología)
- Corrección de bugs y mejoras de documentación

---

## 📄 Licencia

MIT — libre de usar, modificar y distribuir.
