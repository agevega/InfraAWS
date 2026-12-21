# 🔐 01-acm-certificate

Certificado TLS público de `agevega.com` y `*.agevega.com`, emitido por ACM para usarlo en CloudFront.

---

## 🏛️ Arquitectura

- **En `us-east-1`**: CloudFront solo admite certificados de esa región. Los recursos de ACM lo indican con su argumento `region`, y el proveedor sigue en `eu-south-2`.
- **Comodín**: `*.agevega.com` cubre los subdominios de un nivel, como `www` o `dev`, pero no los de dos niveles, como `www.academy.agevega.com`. Esos necesitan su propio comodín (`*.academy.agevega.com`).
- **Validación DNS como código**: Terraform crea en la zona los CNAME que pide ACM y espera a que el certificado quede emitido. Un dominio y su comodín comparten CNAME, así que se agrupan para que cada registro tenga un único recurso.
- **Reemplazo sin corte**: `create_before_destroy` crea el certificado nuevo antes de borrar el anterior.

---

## 📂 Recursos

| Recurso                               | Función                                                                   |
| :------------------------------------ | :------------------------------------------------------------------------ |
| `aws_acm_certificate.this`            | Certificado RSA 2048 de `agevega.com` y `*.agevega.com`, validado por DNS |
| `aws_route53_record.validation`       | CNAME de validación en la zona de [`00-dns-zone`](../00-dns-zone/)        |
| `aws_acm_certificate_validation.this` | Espera a que ACM emita el certificado                                     |

---

## 🔧 Variables y outputs

Solo usa las variables comunes. El dominio y la zona los lee del state de `00-dns-zone`.

| Output                            | Valor                                                                 |
| :-------------------------------- | :-------------------------------------------------------------------- |
| `certificate_arn`                 | ARN del certificado. Solo está disponible cuando ACM ya lo ha emitido |
| `validation_route53_record_fqdns` | Nombres de los registros de validación                                |

---

## 🚀 Despliegue

- **Requisito**: `00-dns-zone` desplegado.
- **Espera**: El primer `apply` tarda unos minutos, hasta que ACM comprueba los registros DNS y emite el certificado.
- **Renovación**: ACM solo renueva los certificados en uso, por ejemplo asociados a CloudFront. Mientras no lo esté, caduca al terminar su validez de 198 días. Para sustituirlo por uno nuevo:

  ```bash
  terraform apply -replace=aws_acm_certificate.this
  ```

- **Cambiar los dominios**: Añadir o quitar dominios del certificado lo reemplaza por uno nuevo.

---

## ⚡ Costes

**Gratis.** Los certificados públicos de ACM no tienen coste.
