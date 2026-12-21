# 🏗️ InfraAWS

![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)

**Este repositorio** define como código (IaC) la infraestructura **AWS** de la plataforma `agevega.com`, gestionada al 100 % con **Terraform**. Es exclusivo de infraestructura: no contiene código de aplicación.

---

## 💡 Filosofía del Proyecto

- **Inmutabilidad**: Cero cambios manuales ("ClickOps"). Todos los recursos se crean y evolucionan mediante **Terraform**.
- **Paridad entre entornos**: El código se desarrolla en `sandbox` y se copia tal cual al resto de entornos. Solo cambia lo imprescindible: nombre, state y direccionamiento.
- **Granularidad**: Módulos pequeños, cada uno con su propio state, para desplegar o destruir cada pieza por separado.
- **Seguridad**: State privado, versionado y accesible solo por HTTPS. Security group por defecto vacío y capa de base de datos sin salida a internet.
- **FinOps**: Presupuestos con alertas por email. Los componentes caros, como el NAT Gateway, se despliegan solo bajo demanda.

---

## 🏛️ Arquitectura

Una única cuenta AWS con región principal `eu-south-2` (Madrid), organizada en entornos. Salvo `shared`, cada entorno tiene su propia **VPC de 3 capas** (pública, privada y base de datos) repartida en 3 zonas de disponibilidad.

| Entorno                                    | Nombre corto | Función                                                          | CIDR                               |
| :----------------------------------------- | :----------- | :--------------------------------------------------------------- | :--------------------------------- |
| **[shared](./shared/README.md)**           | `shared`     | Recursos comunes a toda la cuenta: state, presupuestos y dominio | `10.0.0.0/16` (reservado, sin VPC) |
| **[production](./production/README.md)**   | `pro`        | Producción                                                       | `10.10.0.0/16`                     |
| **[staging](./staging/README.md)**         | `pre`        | Preproducción: réplica de producción para validar los cambios    | `10.20.0.0/16`                     |
| **[development](./development/README.md)** | `dev`        | Desarrollo                                                       | `10.30.0.0/16`                     |
| **[sandbox](./sandbox/README.md)**         | `sand`       | Laboratorio donde se desarrolla el código, padre común del resto | `10.250.0.0/16`                    |

- **Nombre corto**: Se usa en los nombres de los recursos (`agevegacom-pro-vpc`).
- **Direccionamiento**: Cada VPC tiene su propio `/16` sin solaparse, para poder conectarlas entre sí si algún día hiciera falta. Cuanto más cerca de 0, más crítico es el entorno. Entre un entorno y el siguiente quedan al menos 9 bloques libres para crecer (de `10.11` a `10.19` tras `pro`).

---

## 📁 Estructura del Repositorio

```bash
InfraAWS/
├── shared/                  # Recursos comunes a toda la cuenta
│   ├── 00-setup/            # Backend del state y presupuestos
│   └── 01-domain/           # Dominio, zona DNS y certificado ACM
├── sandbox/                 # Laboratorio, padre común del resto de entornos
│   └── 00-networking/       # VPC 3 capas, NAT Gateway y VPC Endpoints
├── development/             # Copia de sandbox
│   └── 00-networking/
├── staging/                 # Copia de sandbox
│   └── 00-networking/
└── production/              # Copia de sandbox
    └── 00-networking/
```

Cada entorno organiza sus recursos en **grupos** numerados (`00-networking`) y cada grupo en **módulos** numerados (`00-vpc-core`). Cada módulo es una raíz de Terraform independiente, con su propio state y su propio `README.md`. El `README.md` de cada entorno recoge lo común a sus módulos y enlaza a ellos. Los grupos no tienen README.

---

## 📐 Convenciones

### Ficheros de un módulo

| Fichero               | Contenido                                                             |
| :-------------------- | :-------------------------------------------------------------------- |
| `backend.tf`          | Dónde se guarda el state del módulo                                   |
| `versions.tf`         | Versiones de Terraform (`~> 1.16`) y del proveedor AWS (`~> 6.70`)    |
| `provider.tf`         | Proveedor AWS, con las etiquetas comunes en `default_tags`            |
| `variables.tf`        | Variables de entrada                                                  |
| `locals.tf`           | Entorno, prefijo de nombres, etiquetas y claves de los states que lee |
| `data.tf`             | Lectura de outputs de otros módulos, si los necesita                  |
| `<función>.tf`        | Recursos, agrupados por función (`vpc.tf`, `nat.tf`…)                 |
| `outputs.tf`          | Valores que el módulo expone a otros                                  |
| `.terraform.lock.hcl` | Versiones exactas del proveedor. Se incluye en el commit              |
| `README.md`           | Recursos, variables, outputs, despliegue y costes del módulo          |

### Nombres y etiquetas

- **Nombres**: `<project_name>-<nombre corto>-<recurso>`, por ejemplo `agevegacom-pro-vpc`. El bucket del state y los presupuestos son la excepción: usan `<project_name>-<recurso>`, como `agevegacom-terraform-state`.
- **Etiquetas**: El proveedor aplica a todos los recursos que admiten etiquetas `Project`, `Owner`, `ManagedBy` (`terraform`), `Environment` (entorno) y `Module` (ruta del módulo dentro del entorno, por ejemplo `00-networking/00-vpc-core`).

### Variables comunes

Todos los módulos declaran estas variables:

| Variable        | Descripción                                       | Valor por Defecto     |
| :-------------- | :------------------------------------------------ | :-------------------- |
| `project_name`  | Prefijo de los nombres y etiqueta `Project`       | `agevegacom`          |
| `project_owner` | Etiqueta `Owner`                                  | `Alejandro Vega`      |
| `aws_profile`   | Perfil de AWS CLI con el que se ejecuta Terraform | `terraform`           |
| `aws_region`    | Región de despliegue                              | `eu-south-2` (España) |

---

## 🔒 Gestión del Estado

El estado de Terraform se almacena de forma remota en S3:

- **Bucket**: `agevegacom-terraform-state` en `eu-south-2` (privado, versionado y solo HTTPS). Lo crea [`shared/00-setup/00-tf-backend`](./shared/00-setup/00-tf-backend/README.md).
- **Un state por módulo**: La `key` es la ruta del módulo seguida de `/terraform.tfstate`.
- **Locking**: Lock nativo de S3 (`use_lockfile`), sin DynamoDB.
- **Dependencias**: Un módulo lee los outputs de otro mediante `terraform_remote_state`.

Cada módulo incluye este `backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket       = "agevegacom-terraform-state"
    key          = "<entorno>/<NN-grupo>/<NN-módulo>/terraform.tfstate"
    profile      = "terraform"
    region       = "eu-south-2"
    use_lockfile = true
  }
}
```

> [!NOTE]
> Los bloques `backend` no admiten variables. Para usar otra cuenta o proyecto hay que cambiar `bucket`, `profile` y `region` en cada `backend.tf`, además de las variables comunes y las que dependen de la cuenta o la región: `notification_email` (`01-budgets`), `domain_name` (`00-dns-zone`) y `availability_zones` (`00-vpc-core`).

---

## 🚀 Uso y Despliegue

### Prerrequisitos

- **Terraform** `~> 1.16`
- **AWS CLI** `>= 2.32`, con sesión iniciada en el perfil `terraform`:
  ```bash
  aws login --profile terraform
  ```
- Región `eu-south-2` activada en la cuenta (viene desactivada por defecto).

### Orden de despliegue

1. **`shared`**: Primero el backend del state (`00-setup/00-tf-backend`), que en una cuenta nueva requiere una [creación inicial](./shared/00-setup/00-tf-backend/README.md#-despliegue), y después el resto en orden numérico.
2. **Entornos**: Cada uno es independiente de los demás y solo depende de `shared`. Dentro de un entorno, grupos y módulos se despliegan en orden numérico, salvo los opcionales que indique su README.

### Flujo de trabajo

Cada módulo se despliega desde su propio directorio, por ejemplo:

```bash
cd sandbox/00-networking/00-vpc-core
terraform init
terraform plan
terraform apply
```

Incluye `.terraform.lock.hcl` en el commit tras el primer `terraform init`.

### Promoción entre entornos

Los cambios se desarrollan y prueban en `sandbox` y después se copian a `development`, `staging` y `production`. El procedimiento está en el [README de sandbox](./sandbox/README.md).

---

## 📄 Licencia

© Alejandro Vega. Este proyecto es open source bajo la licencia [MIT](./LICENSE).

---

## 📬 Autor y Contacto

**Alejandro Vega** · 🌐 [agevega.com](https://agevega.com) · 💼 [LinkedIn](https://www.linkedin.com/in/alejandro-vega94/) · ✉️ [agevega@gmail.com](mailto:agevega@gmail.com)

---
