# 🪣 00-tf-backend

Bucket S3 donde se guarda el **state** de todos los módulos del repositorio, incluido el de este mismo módulo.

---

## 🏛️ Arquitectura

- **Privado**: Bloquea cualquier acceso público y rechaza las peticiones sin HTTPS. Los states pueden contener datos sensibles.
- **Recuperable**: Con el versionado se puede volver a una versión anterior del state si se corrompe o se borra.
- **Protegido**: `prevent_destroy` impide que Terraform borre el bucket.
- **Valores por defecto de AWS**: El cifrado (SSE-S3) y las ACL desactivadas ya vienen así, por eso no se declaran.

---

## 📂 Recursos

| Recurso                                 | Función                                                                                                                                   |
| :-------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------- |
| `aws_s3_bucket`                         | Bucket `agevegacom-terraform-state`                                                                                                       |
| `aws_s3_bucket_public_access_block`     | Bloquea cualquier acceso público                                                                                                          |
| `aws_s3_bucket_versioning`              | Conserva las versiones anteriores del state                                                                                               |
| `aws_s3_bucket_lifecycle_configuration` | Borra las versiones anteriores con más de 365 días, conservando siempre las 10 más recientes. Limpia las subidas incompletas a los 7 días |
| `aws_s3_bucket_policy`                  | Rechaza las peticiones que no usan HTTPS                                                                                                  |

---

## 🔧 Variables y outputs

Solo usa las [variables comunes](../../../README.md#variables-comunes).

| Output              | Valor             |
| :------------------ | :---------------- |
| `state_bucket_name` | Nombre del bucket |
| `state_bucket_arn`  | ARN del bucket    |

---

## 🚀 Despliegue

El bucket tiene que existir antes de que ningún módulo, incluido este, guarde su state en él. Por eso, en una cuenta nueva se crea con state local y después se migra a S3. **Si el bucket ya existe y el state de este módulo ya está en S3, omite estos pasos** y sigue el [flujo de trabajo](../../../README.md#flujo-de-trabajo) habitual. Si el bucket existe pero el state sigue en local, continúa desde el paso 3.

1. Comenta el bloque `terraform` de `backend.tf` para empezar con un state local.
2. Crea el bucket:

   ```bash
   terraform init
   terraform apply
   ```

3. Espera unos 15 minutos, como recomienda AWS tras activar el versionado por primera vez. Después descomenta el bloque y migra el state a S3, respondiendo `yes` cuando pida confirmar la copia:

   ```bash
   terraform init -migrate-state
   ```

4. Comprueba con `terraform state list`, que ya lee el state desde S3, que aparecen los recursos. Solo entonces borra las copias locales:

   ```bash
   rm terraform.tfstate terraform.tfstate.backup
   ```

---

## ⚡ Costes

**Céntimos al mes.** Solo se guardan unos KB de state y sus versiones.
