# **ADR 002: Motor de CMS Headless, Publicación de Proyectos y Modelo de Costos de Mantenimiento**

* **Estado:** Propuesto  
* **Fecha:** Octubre 2026  
* **Autor / Decisor:** Mario Eduardo Estrada Sanchez (Lead Software Engineer)  
* **Proyecto:** Kass Architecture Studio & Magazine Portfolio

# **1\. Contexto y Planteamiento del Problema**

Kass requiere autonomía total para publicar nuevos proyectos arquitectónicos en formato de "pliegos editoriales de revista" sin depender de soporte de ingeniería para cada actualización.

Desafíos técnicos y operativos clave:

* **Estructura Asimétrica de Datos:** Cada proyecto requiere pares estrictos de campos: la página Verso (renders conceptuales 3D, avances de obra en crudo, planos vectoriales 2D) y la página Recto (fotografía arquitectónica terminada a sangre, viñetas de detalle, paleta de materiales y memoria descriptiva).  
* **Gestión y Peso de Archivos:** Carga de fotografías de alta resolución y archivos técnicos (SVG/PDF) sin degradar las métricas de rendimiento web ni alterar la cuadrícula de diseño.  
* **Límite Presupuestal y Costos Recurrentes:** El proyecto se ejecuta con un presupuesto cerrado de **\$7,000 MXN**. La arquitectura debe operar de forma óptima a **\$0 MXN/mes**, pero se deben documentar con total transparencia las alternativas de pago y los costos operativos en caso de que el estudio decida escalar.

# **2\. Requerimientos**

## **Requerimientos Funcionales (FR)**

* **FR-01 (Esquema Obligatorio por Pliegos):** Validar que no se pueda publicar un proyecto sin vincular activos en pares simétricos (activo de proceso en Verso frente a resultado final en Recto).  
* **FR-02 (Vista Previa de Edición):** Permitir a la clienta previsualizar cómo se ordenará el pliego tanto en escritorio como en su adaptación vertical para dispositivos móviles antes de publicar.  
* **FR-03 (Formatos Vectoriales y Texto Enriquecido):** Compatibilidad con subida de planos vectoriales y campos de texto enriquecido o Markdown para memorias descriptivas.

## **Requerimientos No Funcionales (NFR)**

* **NFR-01 (Mantenimiento Cero de Servidores):** Solución tipo SaaS (Software-as-a-Service) donde la infraestructura de base de datos, parches de seguridad y balanceo de carga sean gestionados por el proveedor.  
* **NFR-02 (Costo Base \$0/mes):** El plan gratuito de la plataforma seleccionada debe cubrir holgadamente el tráfico inicial y el volumen de un estudio emergente sin forzar suscripciones.  
* **NFR-03 (Consumo Headless vía API):** Conexión nativa con el frontend en Next.js (ADR 001\) para aprovechar Static Site Generation (SSG) y procesamiento de imágenes sin recargar el navegador.

# **3\. Decisión: Sanity.io (Content Lake Headless)**

Se selecciona **Sanity.io** como el gestor de contenido desacoplado (Headless CMS).

## **Justificación Técnica**

1. **Sanity Content Lake (Alojamiento Gestionado):** Base de datos documental en la nube con un nivel gratuito permanente (20 proyectos/usuarios, cuotas generosas de ancho de banda y llamadas a la API), eliminando costos fijos para la clienta.  
2. **Estudio Incrustable (`/studio`):** La interfaz administrativa de Sanity se integra dentro del mismo repositorio de Next.js. Se despliega en la misma URL de Vercel, manteniendo un único flujo de código y despliegue unificado.  
3. **Esquemas Tipados y Validación Fuerte:** Permite definir validadores estrictos en TypeScript que guían visualmente a Kass (bloqueando la publicación si faltan planos o textos clave) para evitar roturas del diseño visual.  
4. **CDN de Medios y Transformación al Vuelo:** Procesa y recorta imágenes automáticamente desde el CDN de Sanity, acoplándose al componente `next/image` de Next.js sin consumir recursos adicionales del servidor.

# **4\. Opciones Evaluadas y Costos de Mantenimiento**

| Plataforma | Arquitectura | Costo Mensual | Estado / Razón de Rechazo |
| :---- | :---- | :---- | :---- |
| **Sanity.io** | Headless CMS SaaS | **\$0 MXN/mes** | **Elegida.** Cumple costo base \$0. Escala a \~\$15 USD/mes solo si supera cuotas extremas. |
| **Webflow CMS** | No-Code Platform | \~\$29 USD/mes | **Rechazada.** El costo anual (\~\$348 USD) consumiría casi la totalidad del presupuesto de desarrollo. |
| **Framer CMS** | Visual Designer \+ CMS | \~\$20 USD/mes | **Rechazada.** Genera un costo recurrente permanente facturado en dólares. |
| **Strapi** | Self-hosted Open Source | \$0 (Licencia) | **Rechazada.** Requiere servidores (\$7–12 USD/mes) y mantenimiento técnico continuo. |

# **5\. Matriz de Tareas: Desarrollo, Pruebas y Despliegue**

## **Fase A: Desarrollo**

* Configuración de Sanity Studio.  
* Modelado del Esquema `projectSpread` (Campos Verso y Recto).  
* Mapeo de Datos en Componentes.

## **Fase B: Pruebas y Control de Calidad (Perspectiva SDET)**

* Pruebas de Validación de Campos.  
* Pruebas de Integración y Rendimiento.  
* Prueba de Autonomía de Usuario.  
* Garantía Post-Lanzamiento (60 días).

## **Fase C: Despliegue, Transferencia y Traspaso**

* Traspaso de Propiedad de la Cuenta a Kass.  
* Documentación Técnica para Futuros Desarrolladores.  
* Guía Rápida para la Clienta (Video Loom).

