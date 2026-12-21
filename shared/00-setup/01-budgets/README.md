# 💰 01-budgets

Presupuestos de coste de la cuenta, con alertas por email cuando el gasto supera ciertos umbrales.

---

## 🏛️ Arquitectura

- **Dos presupuestos**: El mensual controla el gasto acumulado. El diario detecta los picos aunque el mensual ya haya avisado.
- **Toda la cuenta**: Cubren el gasto de todos los servicios y entornos, sin filtros.
- **Solo avisan**: No tienen acciones asociadas, así que nunca detienen ni modifican recursos.
- **Con retraso**: AWS actualiza los costes de los presupuestos hasta tres veces al día, así que una alerta puede llegar horas después del gasto que la provoca.

---

## 📂 Recursos

| Recurso                      | Nombre                      | Límite        | Alertas (% del límite)                                        |
| :--------------------------- | :-------------------------- | :------------ | :------------------------------------------------------------ |
| `aws_budgets_budget.monthly` | `agevegacom-monthly-budget` | 10 USD al mes | Gasto real al 10 %, 50 % y 100 %. Previsión de gasto al 200 % |
| `aws_budgets_budget.daily`   | `agevegacom-daily-budget`   | 1 USD al día  | Gasto real al 50 %, 100 %, 200 %, 500 % y 1000 %              |

---

## 🔧 Variables y outputs

| Variable                | Descripción                  | Valor por defecto   |
| :---------------------- | :--------------------------- | :------------------ |
| `monthly_budget_amount` | Límite mensual en USD        | `10.00`             |
| `daily_budget_amount`   | Límite diario en USD         | `1.00`              |
| `notification_email`    | Email que recibe las alertas | `agevega@gmail.com` |

| Output                                    | Valor                            |
| :---------------------------------------- | :------------------------------- |
| `monthly_budget_id`, `monthly_budget_arn` | ID y ARN del presupuesto mensual |
| `daily_budget_id`, `daily_budget_arn`     | ID y ARN del presupuesto diario  |

---

## 🚀 Despliegue

Sigue el [flujo de trabajo](../../../README.md#flujo-de-trabajo) habitual. Antes del primer `apply`, comprueba que `notification_email` es el destinatario correcto: es el único que recibe las alertas.

---

## ⚡ Costes

**Gratis.** Los presupuestos sin acciones no tienen coste.
