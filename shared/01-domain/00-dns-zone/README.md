# 🌍 00-dns-zone

Zona DNS pública de `agevega.com` y configuración del dominio, registrado en Route 53.

---

## 🏛️ Arquitectura

- **Zona autoritativa**: Route 53 resuelve todos los registros del dominio. Otros módulos crean sus registros en ella a partir de `zone_id`.
- **Delegación como código**: Terraform apunta los servidores DNS del dominio a los de la zona. Si la zona se recrea, el mismo `apply` actualiza la delegación.
- **Sin correo**: El dominio no envía ni recibe email, y lo declara con tres registros (MX nulo, SPF y DMARC) para que los servidores rechacen el correo falsificado en su nombre.
- **Protegido**: La zona lleva `prevent_destroy`. El dominio tiene activados la renovación automática, el bloqueo de transferencia y, por defecto, la privacidad de los contactos.
- **Contactos fuera del código**: Los datos de contacto del dominio son personales y no se guardan en el repositorio. Se editan en la consola de Route 53, y Terraform no los modifica.

---

## 📂 Recursos

| Recurso                                     | Función                                                                                                 |
| :------------------------------------------ | :------------------------------------------------------------------------------------------------------ |
| `aws_route53_zone.this`                     | Zona pública `agevega.com`                                                                              |
| `aws_route53domains_registered_domain.this` | Dominio registrado: delegación a la zona, renovación automática y bloqueo de transferencia              |
| `aws_route53_record.mx`                     | MX nulo (`0 .`): el dominio no recibe correo                                                            |
| `aws_route53_record.spf`                    | TXT `v=spf1 -all`: ningún servidor puede enviar correo en su nombre                                     |
| `aws_route53_record.dmarc`                  | TXT `v=DMARC1; p=reject` en `_dmarc`: los receptores deben rechazar el correo que no cumpla lo anterior |

---

## 🔧 Variables y outputs

| Variable      | Descripción                    | Valor por defecto |
| :------------ | :----------------------------- | :---------------- |
| `domain_name` | Dominio registrado en Route 53 | `agevega.com`     |

| Output                   | Valor                                                   |
| :----------------------- | :------------------------------------------------------ |
| `zone_id`                | ID de la zona, para crear registros desde otros módulos |
| `domain_name`            | Nombre del dominio                                      |
| `name_servers`           | Servidores DNS de la zona                               |
| `domain_expiration_date` | Fecha de caducidad del registro del dominio             |

---

## 🚀 Despliegue

- **El dominio no se compra aquí**: `aws_route53domains_registered_domain` toma el control de un dominio ya registrado en la cuenta. Al destruirlo, Terraform solo lo quita del state y el dominio sigue registrado.
- **Cuenta nueva**: Al registrar un dominio, Route 53 crea una zona automáticamente. Este módulo crea la suya y apunta el dominio a ella, así que la automática sobra: bórrala para no pagarla.

---

## ⚡ Costes

- **Zona**: 0,50 USD al mes.
- **Dominio**: 16 USD al año por la renovación del `.com`.
- **Registros**: No tienen coste propio. Las consultas DNS cuestan 0,40 USD por millón.
