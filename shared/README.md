# 🌐 shared

Recursos comunes a toda la cuenta, que no pertenecen a ningún entorno: el backend del state, los presupuestos y el dominio.

```mermaid
flowchart LR
    subgraph madrid["eu-south-2"]
        S3[("🪣 00-tf-backend")]
    end
    subgraph global["Global"]
        BUD["💰 01-budgets"]
        DNS["🌍 00-dns-zone"]
    end
    subgraph virginia["us-east-1"]
        ACM["🔐 01-acm-certificate"]
    end
    S3 -.->|backend| BUD
    S3 -.->|backend| DNS
    S3 -.->|backend| ACM
    DNS -->|domain_name, zone_id| ACM
```

---

## 🏛️ Arquitectura

- **Qué va aquí**: Solo lo que la cuenta necesita una vez y comparten todos los entornos. Lo que se repite en cada entorno va en el entorno.
- **Sin promoción**: No tiene copia en `sandbox`. Los cambios se aplican directamente sobre recursos de los que depende todo lo demás, así que revisa el `plan` con especial cuidado.
- **Permanente**: No se destruye con los entornos. Los recursos críticos, como el bucket del state o la zona DNS, llevan `prevent_destroy`.
- **Regiones**: Algunos servicios son globales, como Route 53 o Budgets, y otros AWS los exige en `us-east-1`, como los certificados para CloudFront. El proveedor apunta a `eu-south-2`, igual que en el resto del repositorio, y el recurso que deba crearse en otra región lo indica con su argumento `region`.

---

## 📂 Componentes

| Grupo       | Módulo                                                    | Función                                                        |
| :---------- | :-------------------------------------------------------- | :------------------------------------------------------------- |
| `00-setup`  | **[00-tf-backend](./00-setup/00-tf-backend/)**            | Bucket S3 con el state de todos los módulos                    |
| `00-setup`  | **[01-budgets](./00-setup/01-budgets/)**                  | Presupuestos mensual y diario con alertas por email            |
| `01-domain` | **[00-dns-zone](./01-domain/00-dns-zone/)**               | Zona DNS y dominio `agevega.com`                               |
| `01-domain` | **[01-acm-certificate](./01-domain/01-acm-certificate/)** | Certificado de `agevega.com` y `*.agevega.com` para CloudFront |

Los grupos no tienen README: cada módulo documenta en el suyo sus recursos, variables, despliegue y costes.

---

## 🔗 Dependencias

- **State**: El bucket de `00-setup/00-tf-backend` guarda el state de todos los módulos del repositorio, incluido el suyo. En una cuenta nueva se crea con state local y después se migra a S3, como explica su [README](./00-setup/00-tf-backend/README.md).
- **Entre módulos**: `01-domain/01-acm-certificate` lee de `00-dns-zone` el dominio y la zona donde crea sus registros de validación.
